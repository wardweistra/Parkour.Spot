import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../config/app_config.dart';
import '../../l10n/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/system_back_handler.dart';
import '../../widgets/legal_notice.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _displayNameController = TextEditingController();

  static const _minPasswordLength = 8;

  bool _isLogin = true;

  /// Password shown as plain text, until the eye button is tapped again.
  bool _passwordVisible = false;
  bool _isLoading = false;
  bool _isGoogleSignInLoading = false;
  bool _isAppleSignInLoading = false;

  bool get _isBusy =>
      _isLoading || _isGoogleSignInLoading || _isAppleSignInLoading;

  /// Sign-up only: newsletter email such as the yearly review. On by default.
  bool _emailNewsletter = true;
  String? _intendedDestination;
  bool _hasCapturedDestination = false;
  bool _hasRedirected = false;
  bool _hasSetMode = false;

  /// Set while waiting for the user to click the link in the verification
  /// email. The page then shows login with this address filled in.
  String? _pendingVerificationEmail;

  /// Whether the pending verification came from signing up (so "use a
  /// different email" returns to sign-up) rather than logging in.
  bool _pendingFromSignUp = false;

  /// Sign-up found an existing account: say so in place of the greeting.
  bool _showAccountExistsNotice = false;

  Timer? _verificationPoll;
  bool _isCheckingVerification = false;
  AppLifecycleListener? _lifecycleListener;

  Timer? _resendCooldownTimer;
  int _resendCooldown = 0;
  bool _isResending = false;

  Future<void> _showForgotPasswordDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    final emailController = TextEditingController(
      text: _emailController.text.trim(),
    );
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        Future<void> send() async {
          if (!formKey.currentState!.validate()) return;
          final navigator = Navigator.of(dialogContext);
          try {
            await authService.resetPassword(emailController.text.trim());
            if (!mounted) return;
            navigator.pop();
            scaffoldMessenger.showSnackBar(
              SnackBar(
                content: Text(l10n.loginResetPasswordSent),
                backgroundColor: Colors.green,
              ),
            );
          } catch (_) {
            if (!mounted) return;
            scaffoldMessenger.showSnackBar(
              SnackBar(
                content: Text(l10n.loginResetPasswordFailed),
                backgroundColor: Colors.red,
              ),
            );
          }
        }

        return AlertDialog(
          title: Text(l10n.loginResetPasswordTitle),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => send(),
              decoration: InputDecoration(
                labelText: l10n.loginEmailLabel,
                prefixIcon: const Icon(Icons.email),
              ),
              validator: (value) => _validateEmail(l10n, value),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.loginCancel),
            ),
            ElevatedButton(onPressed: send, child: Text(l10n.loginSend)),
          ],
        );
      },
    );
  }

  static final _emailPattern = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  String? _validateEmail(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) return l10n.loginEmailRequired;
    if (!_emailPattern.hasMatch(value.trim())) return l10n.loginEmailInvalid;
    return null;
  }

  void _captureIntendedDestination() {
    // Try to get the intended destination from the router state
    try {
      final routerState = GoRouterState.of(context);

      // Check if there's a redirectTo query parameter or if we came from a protected route
      final redirectTo = routerState.uri.queryParameters['redirectTo'];
      if (redirectTo != null && redirectTo.isNotEmpty) {
        // Decode the URL to handle special characters and query parameters properly
        _intendedDestination = Uri.decodeComponent(redirectTo);
      } else {
        // Check if we came from a protected route by looking at the referrer
        // For now, we'll default to explore, but this could be enhanced
        _intendedDestination = '/explore';
      }
    } catch (e) {
      // If we can't get the router state, default to explore
      _intendedDestination = '/explore';
    }
  }

  /// Language last passed to [AuthService.setEmailLanguage].
  String? _emailLanguageCode;

  /// Set once the auth listener is attached; used to detach it in [dispose].
  AuthService? _authService;

  @override
  void initState() {
    super.initState();

    // Listen to auth state changes to handle navigation. Keep the reference:
    // dispose() cannot look up providers through `context`.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _authService = Provider.of<AuthService>(context, listen: false)
        ..addListener(_onAuthStateChanged);
      // Pick up an unverified session from an earlier visit.
      _onAuthStateChanged();
    });

    // Coming back from the mail app or tab: check right away.
    _lifecycleListener = AppLifecycleListener(onResume: _checkVerification);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Verification and password reset emails in the language of this page.
    final languageCode = Localizations.localeOf(context).languageCode;
    if (languageCode != _emailLanguageCode) {
      _emailLanguageCode = languageCode;
      Provider.of<AuthService>(
        context,
        listen: false,
      ).setEmailLanguage(languageCode);
    }
    // Capture intended destination after dependencies are available
    if (!_hasCapturedDestination) {
      _captureIntendedDestination();
      _hasCapturedDestination = true;
    }

    // Check for mode query parameter to set sign up mode (only once)
    if (!_hasSetMode) {
      try {
        final routerState = GoRouterState.of(context);
        final mode = routerState.uri.queryParameters['mode'];
        if (mode == 'signup' && _isLogin) {
          setState(() {
            _isLogin = false;
          });
        }
        _hasSetMode = true;
      } catch (e) {
        // Ignore errors
        _hasSetMode = true;
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _displayNameController.dispose();

    _authService?.removeListener(_onAuthStateChanged);
    _authService = null;

    _verificationPoll?.cancel();
    _resendCooldownTimer?.cancel();
    _lifecycleListener?.dispose();

    super.dispose();
  }

  void _onAuthStateChanged() {
    final authService = _authService;
    if (!mounted || authService == null) return;
    if (authService.isAuthenticated) {
      // User is now authenticated, redirect them
      _redirectAfterAuth();
      return;
    }
    // A submit in progress decides for itself what to show.
    if (_isLoading || _pendingVerificationEmail != null) return;
    final unverifiedEmail = authService.unverifiedEmail;
    if (unverifiedEmail != null) {
      _enterPendingVerification(unverifiedEmail, fromSignUp: false);
    }
  }

  void _enterPendingVerification(String email, {required bool fromSignUp}) {
    setState(() {
      _pendingVerificationEmail = email;
      _pendingFromSignUp = fromSignUp;
      _showAccountExistsNotice = false;
      _isLogin = true;
      _emailController.text = email;
    });
    // The email was just sent: give it time to arrive before offering more.
    if (fromSignUp) _startResendCooldown(30);
    _verificationPoll?.cancel();
    _verificationPoll = Timer.periodic(const Duration(seconds: 4), (_) {
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
      _checkVerification();
    });
  }

  void _stopPendingVerification() {
    _verificationPoll?.cancel();
    _verificationPoll = null;
    _resendCooldownTimer?.cancel();
    _resendCooldownTimer = null;
    _pendingVerificationEmail = null;
    _pendingFromSignUp = false;
    _resendCooldown = 0;
  }

  /// Continues automatically once the link in the email has been clicked:
  /// the user is still signed in, just unverified until then.
  Future<void> _checkVerification() async {
    final authService = _authService;
    if (!mounted ||
        authService == null ||
        _pendingVerificationEmail == null ||
        _isCheckingVerification ||
        _hasRedirected) {
      return;
    }
    if (authService.currentUser == null) {
      // Session gone (e.g. signed out elsewhere): logging in below still works.
      _verificationPoll?.cancel();
      return;
    }
    _isCheckingVerification = true;
    try {
      final verified = await authService.refreshEmailVerification();
      if (verified && mounted) {
        _verificationPoll?.cancel();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.loginVerifySuccess),
            backgroundColor: Colors.green,
          ),
        );
        // The auth listener redirects.
      }
    } finally {
      _isCheckingVerification = false;
    }
  }

  void _startResendCooldown(int seconds) {
    _resendCooldownTimer?.cancel();
    setState(() => _resendCooldown = seconds);
    _resendCooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _resendCooldown--;
        if (_resendCooldown <= 0) {
          _resendCooldown = 0;
          timer.cancel();
        }
      });
    });
  }

  Future<void> _resendVerificationEmail() async {
    final email = _pendingVerificationEmail;
    if (email == null) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.unverifiedEmail == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.loginVerifyResendNeedsLogin)),
      );
      return;
    }
    setState(() => _isResending = true);
    try {
      await authService.sendEmailVerification();
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.loginVerifyResent(email))),
      );
      _startResendCooldown(60);
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.loginVerifyResendFailed),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  /// Leaves the pending account: signs it out and returns to the form the
  /// user came from. The address stays filled in, so a typo is a quick fix.
  Future<void> _useDifferentEmail() async {
    final fromSignUp = _pendingFromSignUp;
    final authService = Provider.of<AuthService>(context, listen: false);
    setState(_stopPendingVerification);
    if (authService.unverifiedEmail != null) {
      await authService.signOut();
    }
    if (!mounted) return;
    setState(() => _isLogin = !fromSignUp);
  }

  /// Plain-language message for a failed email/password sign-in or sign-up.
  String _emailAuthErrorMessage(AppLocalizations l10n, String? code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'INVALID_LOGIN_CREDENTIALS':
        return l10n.loginErrorWrongCredentials;
      case 'invalid-email':
        return l10n.loginErrorInvalidEmail;
      case 'weak-password':
        return l10n.loginErrorWeakPassword;
      case 'user-disabled':
        return l10n.loginErrorUserDisabled;
      case 'too-many-requests':
        return l10n.loginErrorTooManyRequests;
      case 'network-request-failed':
        return l10n.loginErrorNetwork;
      default:
        return l10n.loginErrorGeneric;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      bool success = false;

      if (_isLogin) {
        success = await authService.signInWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        success = await authService.createUserWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text,
          _displayNameController.text.trim(),
          emailNewsletter: _emailNewsletter,
        );
      }

      final email = _emailController.text.trim();

      if (success && mounted) {
        final isVerifiedAndAuthed = Provider.of<AuthService>(
          context,
          listen: false,
        ).isAuthenticated;

        if (_isLogin) {
          if (isVerifiedAndAuthed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.loginSuccess),
                backgroundColor: Colors.green,
              ),
            );
            _redirectAfterAuth();
          } else if (_pendingVerificationEmail == email) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.loginNotVerifiedYet)));
          } else {
            _enterPendingVerification(email, fromSignUp: false);
          }
        } else {
          // Signed up: the account exists, so the sign-up form is done.
          _enterPendingVerification(email, fromSignUp: true);
        }
      } else if (mounted) {
        final code = Provider.of<AuthService>(
          context,
          listen: false,
        ).lastEmailAuthErrorCode;
        if (!_isLogin && code == 'email-already-in-use') {
          // Not an error to the user: they already have an account.
          setState(() {
            _isLogin = true;
            _showAccountExistsNotice = true;
          });
        } else {
          _showError(_emailAuthErrorMessage(l10n, code));
        }
      }
    } catch (e) {
      debugPrint('Sign-in error: $e');
      if (mounted) {
        _showError(AppLocalizations.of(context)!.loginErrorGeneric);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _redirectAfterAuth() {
    // Prevent multiple redirects
    if (_hasRedirected) {
      return;
    }

    // Navigate to the intended destination or explore
    final destination = _intendedDestination ?? '/explore';

    _hasRedirected = true;

    // Use a small delay to ensure the auth state change has propagated
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        try {
          context.go(destination);
        } catch (e) {
          // If navigation fails, fall back to explore
          if (mounted) {
            context.go('/explore');
          }
        }
      }
    });
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _showAccountExistsNotice = false;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isGoogleSignInLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final success = await authService.signInWithGoogle(
        signUpEmailNewsletter: _isLogin ? null : _emailNewsletter,
      );

      if (success && mounted) {
        final isAuthenticated = Provider.of<AuthService>(
          context,
          listen: false,
        ).isAuthenticated;

        if (isAuthenticated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.loginGoogleSuccess),
              backgroundColor: Colors.green,
            ),
          );
          _redirectAfterAuth();
        } else {
          _showError(AppLocalizations.of(context)!.loginErrorGeneric);
        }
      } else if (mounted) {
        _showError(AppLocalizations.of(context)!.loginGoogleFailed);
      }
    } catch (e) {
      debugPrint('Sign-in error: $e');
      if (mounted) {
        _showError(AppLocalizations.of(context)!.loginErrorGeneric);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGoogleSignInLoading = false;
        });
      }
    }
  }

  /// Closing the Apple sheet (iOS), popup (web) or browser tab (Android) is
  /// not an error worth a snackbar.
  static const _appleSignInCancelCodes = {
    'canceled',
    'popup-closed-by-user',
    'cancelled-popup-request',
    'web-context-canceled',
  };

  Future<void> _signInWithApple() async {
    setState(() {
      _isAppleSignInLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final success = await authService.signInWithApple(
        signUpEmailNewsletter: _isLogin ? null : _emailNewsletter,
      );
      if (!mounted) return;

      if (success && authService.isAuthenticated) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.loginAppleSuccess),
            backgroundColor: Colors.green,
          ),
        );
        _redirectAfterAuth();
      } else if (authService.lastAppleSignInErrorCode ==
          'account-exists-with-different-credential') {
        _showError(AppLocalizations.of(context)!.loginAppleAccountExists);
      } else if (!_appleSignInCancelCodes.contains(
        authService.lastAppleSignInErrorCode,
      )) {
        _showError(AppLocalizations.of(context)!.loginAppleFailed);
      }
    } catch (e) {
      debugPrint('Sign-in error: $e');
      if (mounted) {
        _showError(AppLocalizations.of(context)!.loginErrorGeneric);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAppleSignInLoading = false;
        });
      }
    }
  }

  void _goBack() {
    // Check if we can pop back to a previous page
    if (Navigator.canPop(context)) {
      // If there's a previous page, go back to it
      Navigator.pop(context);
    } else {
      // If no previous page (direct link), use intended destination or default to explore
      final destination = _intendedDestination ?? '/explore';
      context.go(destination);
    }
  }

  /// Persistent "check your inbox" state after signing up, or after logging
  /// in to an account that is not verified yet.
  Widget _buildVerificationPanel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final email = _pendingVerificationEmail!;
    // One translated sentence; bold the address wherever it lands in it.
    final body = l10n.loginVerifyBody(email);
    final emailStart = body.indexOf(email);
    final mutedColor = colorScheme.onSurfaceVariant;

    return Container(
      key: const ValueKey('verification-panel'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.mark_email_unread_outlined,
                size: 28,
                color: colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  header: true,
                  child: Text(
                    l10n.loginVerifyTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: emailStart < 0
                  ? [TextSpan(text: body)]
                  : [
                      TextSpan(text: body.substring(0, emailStart)),
                      TextSpan(
                        text: email,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: body.substring(emailStart + email.length)),
                    ],
            ),
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: mutedColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.loginVerifyWaiting,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: mutedColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            children: [
              TextButton(
                onPressed: _isResending || _resendCooldown > 0
                    ? null
                    : _resendVerificationEmail,
                child: Text(
                  _resendCooldown > 0
                      ? l10n.loginVerifyResendCountdown(_resendCooldown)
                      : l10n.loginVerifyResend,
                ),
              ),
              TextButton(
                onPressed: _isBusy ? null : _useDifferentEmail,
                child: Text(l10n.loginVerifyUseDifferentEmail),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SystemBackHandler(onBack: _goBack, child: _buildPage(context));
  }

  Widget _buildPage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final greeting = _showAccountExistsNotice
        ? l10n.loginAccountExistsNotice
        : (_isLogin ? l10n.loginWelcomeBack : l10n.loginCreateAccountHeading);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: _goBack,
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // App Logo
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: SizedBox(
                            width: double.infinity,
                            child: AspectRatio(
                              aspectRatio: 2773 / 646, // From SVG viewBox
                              child: SvgPicture.asset(
                                Theme.of(context).brightness == Brightness.dark
                                    ? 'assets/images/logo-with-text-dark.svg'
                                    : 'assets/images/logo-with-text.svg',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: _pendingVerificationEmail != null
                              ? _buildVerificationPanel(context)
                              : Text(
                                  greeting,
                                  key: ValueKey(greeting),
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(
                                              alpha: _showAccountExistsNotice
                                                  ? 1
                                                  : 0.7,
                                            ),
                                      ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Applies to both ways of signing up below.
                      if (!_isLogin) ...[
                        CheckboxListTile(
                          value: _emailNewsletter,
                          onChanged: _isBusy
                              ? null
                              : (value) => setState(
                                  () => _emailNewsletter = value ?? false,
                                ),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.loginNewsletterTitle),
                          subtitle: Text(l10n.loginNewsletterSubtitle),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Sign in with Apple: black button with the Apple
                      // logo, per Apple's guidelines; listed before Google.
                      if (AppConfig.appleSignInEnabled) ...[
                        ElevatedButton.icon(
                          onPressed: _isBusy ? null : _signInWithApple,
                          icon: _isAppleSignInLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const FaIcon(
                                  FontAwesomeIcons.apple,
                                  size: 20,
                                  color: Colors.white,
                                ),
                          label: Text(
                            _isAppleSignInLoading
                                ? l10n.loginSigningIn
                                : l10n.loginContinueWithApple,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 2,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Google Sign-In Button
                      ElevatedButton.icon(
                        onPressed: _isBusy ? null : _signInWithGoogle,
                        icon: _isGoogleSignInLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.g_mobiledata,
                                size: 24,
                                color: Colors.white,
                              ),
                        label: Text(
                          _isGoogleSignInLoading
                              ? l10n.loginSigningIn
                              : l10n.loginContinueWithGoogle,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(
                            0xFFEA4335,
                          ), // Google red
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Divider with "OR" text
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: Theme.of(context).colorScheme.outline
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              l10n.loginOr,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.6),
                                  ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: Theme.of(context).colorScheme.outline
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Display Name Field (only for sign up)
                      if (!_isLogin) ...[
                        CustomTextField(
                          controller: _displayNameController,
                          labelText: l10n.loginDisplayNameLabel,
                          prefixIcon: Icons.person,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.loginDisplayNameRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Email Field
                      CustomTextField(
                        controller: _emailController,
                        labelText: l10n.loginEmailLabel,
                        prefixIcon: Icons.email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        validator: (value) => _validateEmail(l10n, value),
                      ),

                      const SizedBox(height: 16),

                      // Password Field
                      CustomTextField(
                        controller: _passwordController,
                        labelText: l10n.loginPasswordLabel,
                        prefixIcon: Icons.lock,
                        obscureText: !_passwordVisible,
                        suffixIconWidget: IconButton(
                          icon: Icon(
                            _passwordVisible
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          tooltip: _passwordVisible
                              ? l10n.loginHidePassword
                              : l10n.loginShowPassword,
                          onPressed: () => setState(
                            () => _passwordVisible = !_passwordVisible,
                          ),
                        ),
                        autofillHints: _isLogin
                            ? const [AutofillHints.password]
                            : const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) {
                          if (!_isBusy) {
                            _submitForm();
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.loginPasswordRequired;
                          }
                          if (!_isLogin && value.length < _minPasswordLength) {
                            return l10n.loginPasswordTooShort(
                              _minPasswordLength,
                            );
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),

                      // Submit Button
                      CustomButton(
                        onPressed: _isBusy ? null : _submitForm,
                        text: _isLoading
                            ? l10n.loginPleaseWait
                            : (_isLogin
                                  ? l10n.loginLogInButton
                                  : l10n.loginSignUpButton),
                        isLoading: _isLoading,
                      ),

                      const SizedBox(height: 16),

                      // Toggle Mode Button. While verifying, the panel's
                      // "Use a different email" takes its place.
                      if (_pendingVerificationEmail == null)
                        TextButton(
                          onPressed: _isBusy ? null : _toggleMode,
                          child: Text(
                            _isLogin
                                ? l10n.loginSwitchToSignUp
                                : l10n.loginSwitchToLogIn,
                          ),
                        ),

                      // Forgot Password (only for login)
                      if (_isLogin) ...[
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: _isBusy
                              ? null
                              : () {
                                  _showForgotPasswordDialog();
                                },
                          child: Text(l10n.loginForgotPassword),
                        ),
                      ],

                      const SizedBox(height: 16),
                      const LegalNotice(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
