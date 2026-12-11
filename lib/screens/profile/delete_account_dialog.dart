import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../services/snackbar_service.dart';
import '../../services/url_service.dart';
import '../../utils/external_launch.dart';

/// Account settings → Delete account. Explains what is deleted and what
/// stays, confirms the user's identity (Apple, password or Google sign-in),
/// deletes the account on the server and returns to Explore signed out.
Future<void> showDeleteAccountDialog(BuildContext context) async {
  // Read before the dialog: signing out may take this page off the screen.
  final message = AppLocalizations.of(context)!.deleteAccountDone;
  final router = GoRouter.of(context);
  final deleted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _DeleteAccountDialog(),
  );
  if (deleted != true) return;
  router.go('/');
  SnackbarService.showSuccess(message);
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _passwordController = TextEditingController();
  bool _busy = false;
  String? _error;

  /// Password shown as plain text, until the eye button is tapped again.
  bool _passwordVisible = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final auth = Provider.of<AuthService>(context, listen: false);
    setState(() {
      _busy = true;
      _error = null;
    });

    // 1. Confirm it's them: the server only accepts a fresh sign-in. Apple
    // comes first: it also returns what's needed to revoke the Apple tokens.
    try {
      if (auth.canReauthenticateWithApple) {
        await auth.reauthenticateWithApple();
      } else if (auth.canReauthenticateWithPassword) {
        await auth.reauthenticateWithPassword(_passwordController.text);
      } else if (auth.canReauthenticateWithGoogle) {
        await auth.reauthenticateWithGoogle();
      }
    } on FirebaseAuthException catch (e) {
      _fail(switch (e.code) {
        'wrong-password' ||
        'invalid-credential' ||
        'invalid-login-credentials' => l10n.deleteAccountWrongPassword,
        // Closed the sign-in sheet or popup.
        'popup-closed-by-user' ||
        'cancelled-popup-request' ||
        'canceled' ||
        'web-context-canceled' => null,
        _ => l10n.deleteAccountReauthFailed,
      });
      return;
    } on GoogleSignInException catch (e) {
      _fail(
        e.code == GoogleSignInExceptionCode.canceled
            ? null
            : l10n.deleteAccountReauthFailed,
      );
      return;
    } catch (_) {
      _fail(l10n.deleteAccountReauthFailed);
      return;
    }

    // 2. Delete.
    try {
      await auth.deleteAccount();
      if (mounted) Navigator.of(context).pop(true);
    } on AccountDeletionException catch (e) {
      _fail(switch (e.error) {
        AccountDeletionError.adminAccount => l10n.deleteAccountAdminError,
        AccountDeletionError.requiresRecentLogin =>
          l10n.deleteAccountRecentLoginError,
        AccountDeletionError.failed => l10n.deleteAccountFailed,
      });
    }
  }

  /// [message] null: the user closed the sign-in sheet; no error to show.
  void _fail(String? message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = Provider.of<AuthService>(context, listen: false);
    final theme = Theme.of(context);
    final usesApple = auth.canReauthenticateWithApple;
    final usesPassword = !usesApple && auth.canReauthenticateWithPassword;
    final usesGoogle =
        !usesApple && !usesPassword && auth.canReauthenticateWithGoogle;
    final canSubmit =
        !_busy && (!usesPassword || _passwordController.text.isNotEmpty);

    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text(l10n.deleteAccountDialogTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.deleteAccountDialogDeleted),
              const SizedBox(height: 12),
              Text(l10n.deleteAccountDialogKept),
              const SizedBox(height: 12),
              Text(
                l10n.deleteAccountDialogIrreversible,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: _busy
                      ? null
                      : () => launchExternalUri(
                          context,
                          Uri.parse(UrlService.aboutDeleteAccountUrl),
                        ),
                  child: Text(l10n.deleteAccountMoreInfo),
                ),
              ),
              if (usesPassword) ...[
                const SizedBox(height: 8),
                Text(l10n.deleteAccountPasswordPrompt),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  enabled: !_busy,
                  obscureText: !_passwordVisible,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: l10n.deleteAccountPasswordLabel,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _passwordVisible
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      tooltip: _passwordVisible
                          ? l10n.deleteAccountHidePassword
                          : l10n.deleteAccountShowPassword,
                      onPressed: _busy
                          ? null
                          : () => setState(
                              () => _passwordVisible = !_passwordVisible,
                            ),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => canSubmit ? _delete() : null,
                ),
              ],
              if (usesGoogle) ...[
                const SizedBox(height: 8),
                Text(l10n.deleteAccountGooglePrompt),
              ],
              if (usesApple) ...[
                const SizedBox(height: 8),
                Text(l10n.deleteAccountApplePrompt),
              ],
              if (_busy) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l10n.deleteAccountDeleting)),
                  ],
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: Text(l10n.deleteAccountCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: canSubmit ? _delete : null,
            child: Text(l10n.deleteAccountConfirmButton),
          ),
        ],
      ),
    );
  }
}
