import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user.dart' as app_user;
import 'apple_token_revocation.dart';
import 'profile_picture_service.dart';
import 'snackbar_service.dart';
import 'user_profile_service.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ProfilePictureService _profilePictureService = ProfilePictureService();
  final UserProfileService _userProfileService = UserProfileService();

  User? get currentUser => _auth.currentUser;
  bool get isAdmin => _userProfile?.isAdmin == true;
  bool get isModerator => _userProfile?.isModerator == true;
  bool get isAuthenticated {
    final user = _auth.currentUser;
    if (user == null) return false;
    // Require email verification for password (email/password) accounts
    final hasPasswordProvider = user.providerData.any(
      (p) => p.providerId == 'password',
    );
    if (hasPasswordProvider) {
      return user.emailVerified;
    }
    // For other providers (e.g., Google, Apple), consider authenticated
    return true;
  }

  /// Email of a signed-in email/password user who has not verified it yet:
  /// signed in with Firebase, but not [isAuthenticated]. Null otherwise.
  String? get unverifiedEmail {
    final user = _auth.currentUser;
    if (user == null || user.emailVerified) return null;
    final hasPasswordProvider = user.providerData.any(
      (p) => p.providerId == 'password',
    );
    return hasPasswordProvider ? user.email : null;
  }

  /// Firebase error code of the last failed email/password sign-in or
  /// sign-up, so the UI can explain it (e.g. `email-already-in-use`).
  String? get lastEmailAuthErrorCode => _lastEmailAuthErrorCode;
  String? _lastEmailAuthErrorCode;

  /// Reloads the current user to pick up a verification done elsewhere (the
  /// link in the email opens another tab or app). Returns true and notifies
  /// listeners once the email is verified.
  Future<bool> refreshEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    if (!user.emailVerified) {
      try {
        await user.reload();
      } catch (e) {
        debugPrint('Error reloading user for email verification: $e');
        return false;
      }
    }
    final refreshed = _auth.currentUser;
    if (refreshed == null || !refreshed.emailVerified) return false;
    try {
      // New ID token, so its email_verified claim matches.
      await refreshed.getIdToken(true);
    } catch (e) {
      debugPrint('Error refreshing ID token after verification: $e');
    }
    notifyListeners();
    return true;
  }

  bool get isLoading => _isLoading;

  /// True when authenticated and user profile has loaded from Firestore.
  /// Use this to gate authenticated actions (add spot, rate, report) so we
  /// have displayName, isAdmin, etc. available instead of falling back to email.
  bool get isProfileReady => isAuthenticated && _userProfile != null;

  /// Error message when profile load failed (e.g. guard against overwrite).
  /// Cleared on sign out or successful load.
  String? get profileLoadError => _profileLoadError;
  String? _profileLoadError;

  /// Localized-friendly profile error: maps the generic token to [fallback].
  String? profileLoadErrorForDisplay(String fallback) {
    if (_profileLoadError == null) return null;
    if (_profileLoadError == genericProfileLoadFailure) return fallback;
    return _profileLoadError;
  }

  /// Marker for a transient Firestore failure. UI maps this to the localized
  /// [profileLoadErrorDefault] string.
  static const String genericProfileLoadFailure = '__profile_load_failed__';

  /// Retry loading the profile after a guard failure. Clears the error and
  /// triggers a fresh load. Use when user taps "Retry" or "Refresh".
  Future<void> retryProfileLoad() async {
    _profileLoadError = null;
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      notifyListeners();
      await _loadUserProfile(uid);
    }
  }

  bool _isLoading = true; // Start as loading while auth state is being restored
  app_user.User? _userProfile;
  bool _isCopyingGooglePicture =
      false; // Track if Google picture copy is in progress
  bool _isLoadingProfile = false; // Prevent concurrent profile loads

  /// Newsletter choice from the sign-up form, applied when Google sign-in
  /// creates a new profile. Null: no choice was shown (the default applies).
  bool? _pendingSignUpEmailNewsletter;
  String? _loadingProfileUid; // Track which UID is currently being loaded
  final Map<String, Completer<void>> _profileLoadCompleters =
      {}; // Track profile load completers by UID

  app_user.User? get userProfile => _userProfile;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? user) {
    if (user != null) {
      // Clear stale profile immediately when auth user changes so consumers
      // don't read preferences from a previous account during load.
      if (_userProfile?.id != user.uid) {
        _userProfile = null;
      }
      _isLoading = true; // Stay loading until profile is fetched (fixes refresh on admin routes)
      _loadUserProfile(user.uid);
    } else {
      _userProfile = null;
      _profileLoadError = null;
      _isLoadingProfile = false; // Reset flag on logout
      _loadingProfileUid = null; // Reset UID tracking on logout
      _isLoading = false; // Auth state restored, no user
      notifyListeners();
    }
  }

  Future<void> _loadUserProfile(String uid) async {
    // Prevent concurrent or duplicate profile loads for the same UID
    // Set flags synchronously BEFORE any async operations to prevent race conditions
    if (_isLoadingProfile) {
      if (_loadingProfileUid == uid) {
        // Profile is already being loaded for this UID, wait for it to complete
        final completer = _profileLoadCompleters[uid];
        if (completer != null) {
          return completer.future;
        }
      } else {
        // Another UID is loading. Wait for it to settle, then continue loading
        // this UID instead of silently dropping the request.
        final loadingUid = _loadingProfileUid;
        final inFlightCompleter = loadingUid == null
            ? null
            : _profileLoadCompleters[loadingUid];
        if (inFlightCompleter != null) {
          try {
            await inFlightCompleter.future;
          } catch (_) {
            // Ignore and continue; we still need to load the requested UID.
          }
        }
        if (_userProfile?.id == uid && !_isLoadingProfile) {
          return;
        }
      }
    }

    // Create a completer to track this profile load
    final completer = Completer<void>();
    _profileLoadCompleters[uid] = completer;

    // Set flags immediately (synchronously) to prevent race conditions
    _isLoadingProfile = true;
    _loadingProfileUid = uid;
    _profileLoadError = null;
    try {
      // Ensure auth token is ready before Firestore read (fixes "permission denied" on page refresh)
      final user = _auth.currentUser;
      if (user != null) {
        await user.getIdToken(true);
      }
      // Prefer Source.server so an unreachable emulator/cache miss cannot look
      // like "no profile" and overwrite an existing user. Retry, then cache.
      final doc = await _getUserProfileDoc(uid);
      if (doc.exists) {
        _profileLoadError = null;
        // An existing account keeps its own preference.
        _pendingSignUpEmailNewsletter = null;
        final data = doc.data() as Map<String, dynamic>;
        _userProfile = app_user.User.fromMap({'id': uid, ...data});
        await _seedPreferredLanguageIfMissing(uid, data);
      } else {
        // Guard against overwrite: if Auth user was created long ago, Firestore
        // get() may have returned stale "no doc" (e.g. cache bug). Retry before
        // creating, and refuse to overwrite if we still get no doc.
        final authUser = _auth.currentUser;
        final authCreatedAt = authUser?.metadata.creationTime;
        const guardThreshold = Duration(minutes: 5);

        if (authCreatedAt != null &&
            DateTime.now().difference(authCreatedAt) > guardThreshold) {
          // Auth user is old — doc likely exists; retry get to avoid cache bug
          for (var i = 0; i < 2; i++) {
            await Future.delayed(const Duration(milliseconds: 500));
            final retryDoc = await _firestore
                .collection('users')
                .doc(uid)
                .get(const GetOptions(source: Source.server));
            if (retryDoc.exists) {
              _profileLoadError = null;
              final data = retryDoc.data() as Map<String, dynamic>;
              _userProfile = app_user.User.fromMap({'id': uid, ...data});
              completer.complete();
              return;
            }
          }
          // Still no doc after retries — refuse to overwrite; user should refresh
          const message =
              'Profile not found for existing account. Please refresh the page.';
          _profileLoadError = message;
          SnackbarService.showError(message);
          completer.completeError(StateError(message));
          return;
        }

        // Create user profile if it doesn't exist (Auth user is new)
        _profileLoadError = null;
        final emailNewsletter = _pendingSignUpEmailNewsletter;
        _pendingSignUpEmailNewsletter = null;
        _userProfile = app_user.User(
          id: uid,
          email: _auth.currentUser?.email ?? '',
          displayName: _auth.currentUser?.displayName,
          photoURL: _auth.currentUser?.photoURL,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
          lastActiveAt: DateTime.now(),
          isAdmin: false,
          isModerator: false,
          featureAccess: null,
          preferredLanguageCode: _browserLanguageCode(),
          isLanguageExplicitlySet: false,
          emailNewsletter: emailNewsletter ?? true,
        );
        await _firestore.collection('users').doc(uid).set({
          ..._userProfile!.toMap(),
          ..._signUpEmailPrefs(emailNewsletter),
        });
      }

      // Note: lastActiveAt is updated by the router observer on page views/navigation
      // We don't update it here to avoid duplicate updates on initial page load
      // The router observer's retry mechanism handles the initial page load case

      // Note: Google profile picture copy is handled in sign-in methods, not here
      // This prevents copying on every page refresh

      // Complete the completer to signal that profile loading is done
      completer.complete();
    } catch (e) {
      debugPrint('Error loading user profile: $e');
      _profileLoadError = genericProfileLoadFailure;
      completer.completeError(e);
    } finally {
      _isLoadingProfile = false;
      _loadingProfileUid = null;
      _isLoading = false; // Auth state restored
      _profileLoadCompleters.remove(uid);
      notifyListeners();
    }
  }

  /// Reads `users/{uid}` with retries. Prefers the server, then cache, so an
  /// emulator blip does not hang the Add tab forever or overwrite a real user.
  Future<DocumentSnapshot<Map<String, dynamic>>> _getUserProfileDoc(
    String uid,
  ) async {
    Object? lastError;
    final ref = _firestore.collection('users').doc(uid);

    Future<DocumentSnapshot<Map<String, dynamic>>> get(Source source) {
      return ref.get(GetOptions(source: source));
    }

    for (var attempt = 0; attempt < 3; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(
          Duration(milliseconds: 400 * (1 << (attempt - 1))),
        );
      }
      try {
        return await get(Source.server);
      } catch (e) {
        lastError = e;
        debugPrint('Profile server get attempt ${attempt + 1} failed: $e');
      }
    }

    try {
      final cached = await get(Source.cache);
      if (cached.exists) {
        debugPrint('Using cached user profile after server failures');
        return cached;
      }
    } catch (e) {
      debugPrint('Profile cache get failed: $e');
      lastError ??= e;
    }

    try {
      return await ref.get();
    } catch (e) {
      lastError ??= e;
      throw lastError;
    }
  }

  /// Wait for the user profile to be loaded for the current user
  /// Returns true if profile is loaded, false if user is not authenticated
  Future<bool> _ensureProfileLoaded() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return false;
    }

    final uid = currentUser.uid;

    // If profile is already loaded for this UID, return immediately
    if (_userProfile != null && _userProfile!.id == uid && !_isLoadingProfile) {
      return true;
    }

    // If profile is currently being loaded, wait for it
    if (_isLoadingProfile && _loadingProfileUid == uid) {
      final completer = _profileLoadCompleters[uid];
      if (completer != null) {
        try {
          await completer.future;
          return _userProfile != null && _userProfile!.id == uid;
        } catch (e) {
          debugPrint('Error waiting for profile load: $e');
          return false;
        }
      }
    }

    // If profile is not loaded and not loading, trigger load and wait
    if (!_isLoadingProfile || _loadingProfileUid != uid) {
      try {
        await _loadUserProfile(uid);
        return _userProfile != null && _userProfile!.id == uid;
      } catch (e) {
        debugPrint('Error loading profile: $e');
        return false;
      }
    }

    return false;
  }

  /// Copy Google profile picture to Firebase Storage if:
  /// 1. User has a Google photoURL
  /// 2. User doesn't already have a Firebase Storage profile picture
  /// 3. Copy is not already in progress
  /// This runs asynchronously and doesn't block the login flow
  void _copyGoogleProfilePictureIfNeeded() {
    final currentUser = _auth.currentUser;
    if (currentUser == null || _userProfile == null) return;

    // Don't copy if already in progress
    if (_isCopyingGooglePicture) {
      debugPrint('Google picture copy already in progress, skipping');
      return;
    }

    final googlePhotoURL = currentUser.photoURL;
    final storedPhotoURL = _userProfile!.photoURL;

    // Check if user has a Google profile picture
    if (googlePhotoURL == null || googlePhotoURL.isEmpty) {
      return;
    }

    // Check if user already has a Firebase Storage profile picture
    if (_profilePictureService.isFirebaseStorageProfilePictureUrl(
      storedPhotoURL,
    )) {
      debugPrint(
        'User already has Firebase Storage profile picture, skipping copy',
      );
      return;
    }

    // Only copy if stored photoURL is also a Google URL (not already copied)
    // This prevents re-copying if the profile still has Google URL but copy is in progress
    if (!_profilePictureService.isGoogleProfilePictureUrl(storedPhotoURL)) {
      debugPrint('Stored photoURL is not a Google URL, skipping copy');
      return;
    }

    // Copy Google picture to Storage asynchronously (don't block)
    _copyGooglePictureToStorage(googlePhotoURL);
  }

  /// Copy Google profile picture to Storage (async helper)
  Future<void> _copyGooglePictureToStorage(String googlePhotoURL) async {
    // Set flag to prevent duplicate copies
    if (_isCopyingGooglePicture) {
      debugPrint('Copy already in progress, skipping');
      return;
    }

    _isCopyingGooglePicture = true;

    try {
      // Check if file already exists in Storage before copying
      final user = _auth.currentUser;
      if (user != null) {
        final fileName = 'users/${user.uid}/profile.jpg';
        final ref = _storage.ref().child(fileName);

        try {
          // Try to get metadata - if it exists, we already have the picture
          await ref.getMetadata();
          debugPrint(
            'Profile picture already exists in Storage, skipping copy',
          );

          // Get the download URL and update profile if it's not already set
          final existingURL = await ref.getDownloadURL();
          final storedPhotoURL = _userProfile?.photoURL;

          if (storedPhotoURL != existingURL) {
            debugPrint('Updating profile with existing Storage URL');
            await updateProfile(photoURL: existingURL, deleteOldPhoto: false);
          }

          return;
        } catch (e) {
          // File doesn't exist, proceed with copy
          debugPrint(
            'Profile picture not found in Storage, proceeding with copy',
          );
        }
      }

      debugPrint('Copying Google profile picture to Storage');
      final storageURL = await _profilePictureService.copyImageFromUrl(
        googlePhotoURL,
      );
      // Update profile with Storage URL
      await updateProfile(photoURL: storageURL, deleteOldPhoto: false);
      debugPrint('Successfully copied Google profile picture to Storage');
    } catch (e) {
      debugPrint('Error copying Google profile picture to Storage: $e');
      // Non-critical error - user can still use the app with Google URL
    } finally {
      _isCopyingGooglePicture = false;
    }
  }

  /// Check if the authentication state has been fully restored
  bool get isAuthStateRestored => !_isLoading;

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    try {
      _isLoading = true;
      _lastEmailAuthErrorCode = null;
      notifyListeners();

      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // Reload user to ensure latest emailVerified state
      await _auth.currentUser?.reload();

      if (_auth.currentUser != null) {
        await _updateLastLogin();
        // Check if user signed in with Google (might have linked accounts)
        // and copy Google profile picture if needed
        _copyGoogleProfilePictureIfNeeded();
      }

      return true;
    } on FirebaseAuthException catch (e) {
      _lastEmailAuthErrorCode = e.code;
      debugPrint('Sign in error: ${e.code} ${e.message}');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static bool _googleSignInInitialized = false;

  /// [signUpEmailNewsletter]: the sign-up form's newsletter checkbox. Used
  /// only if this sign-in creates a new account.
  Future<bool> signInWithGoogle({bool? signUpEmailNewsletter}) async {
    try {
      _isLoading = true;
      // Set before signing in: the auth listener may create the profile
      // before the sign-in call returns.
      _pendingSignUpEmailNewsletter = signUpEmailNewsletter;
      notifyListeners();

      final UserCredential userCredential;
      if (kIsWeb) {
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        userCredential = await _auth.signInWithPopup(googleProvider);
      } else {
        userCredential = await _signInWithGoogleNative();
      }

      if (userCredential.user != null) {
        await _updateLastLogin();
        // Copy Google profile picture to Storage on login (not on page refresh)
        _copyGoogleProfilePictureIfNeeded();
      }

      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Google Sign-In error: ${e.message}');
      return false;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        // Android Credential Manager also reports configuration failures as a
        // cancellation (e.g. Play services' UNREGISTERED_ON_API_CONSOLE when
        // the signing certificate's SHA-1 is not registered in Firebase), so
        // this is not necessarily the user closing the dialog.
        debugPrint(
          'Google Sign-In canceled (closed by the user, or a configuration '
          'error such as an unregistered signing SHA-1; check logcat for '
          'Auth.Api.Credentials): ${e.description} ${e.details ?? ''}',
        );
      } else {
        debugPrint('Google Sign-In error: $e');
      }
      return false;
    } catch (e) {
      debugPrint('Google Sign-In error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Firebase error code of the last failed [signInWithApple], so the UI can
  /// explain `account-exists-with-different-credential`.
  String? get lastAppleSignInErrorCode => _lastAppleSignInErrorCode;
  String? _lastAppleSignInErrorCode;

  /// Sign in with Apple. iOS uses the native Apple sheet; web opens Apple's
  /// page in a popup; Android goes through Apple's web flow in a browser tab.
  /// Needs the Apple provider in Firebase Authentication (web and Android also
  /// need its Services ID, key and team), see README.
  ///
  /// Apple sends the user's name only on the very first sign-in; on iOS
  /// Firebase stores it as the display name.
  Future<bool> signInWithApple({bool? signUpEmailNewsletter}) async {
    try {
      _isLoading = true;
      _lastAppleSignInErrorCode = null;
      // Set before signing in: the auth listener may create the profile
      // before the sign-in call returns.
      _pendingSignUpEmailNewsletter = signUpEmailNewsletter;
      notifyListeners();

      final provider = AppleAuthProvider()
        ..addScope('email')
        ..addScope('name');
      final userCredential = kIsWeb
          ? await _auth.signInWithPopup(provider)
          : await _auth.signInWithProvider(provider);

      if (userCredential.user != null) {
        await _updateLastLogin();
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _lastAppleSignInErrorCode = e.code;
      debugPrint('Apple Sign-In error: ${e.code} ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Apple Sign-In error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Native Google Sign-In → Firebase credential (Android / iOS).
  Future<UserCredential> _signInWithGoogleNative() async {
    final googleSignIn = GoogleSignIn.instance;
    if (!_googleSignInInitialized) {
      await googleSignIn.initialize();
      _googleSignInInitialized = true;
    }
    final GoogleSignInAccount googleUser = await googleSignIn.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(
        'Google Sign-In did not return an ID token. '
        'Ensure a web OAuth client exists in google-services.json and '
        'SHA-1/256 fingerprints are registered in Firebase.',
      );
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return _auth.signInWithCredential(credential);
  }

  Future<bool> createUserWithEmailAndPassword(
    String email,
    String password,
    String displayName, {
    bool emailNewsletter = true,
  }) async {
    try {
      _isLoading = true;
      _lastEmailAuthErrorCode = null;
      notifyListeners();

      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(displayName);
        // Send email verification to the newly created user
        try {
          await userCredential.user!.sendEmailVerification();
        } catch (e) {
          debugPrint('Failed to send verification email: $e');
        }

        // Create user profile in Firestore
        final user = app_user.User(
          id: userCredential.user!.uid,
          email: email,
          displayName: displayName,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
          lastActiveAt: DateTime.now(),
          isAdmin: false,
          featureAccess: null,
          preferredLanguageCode: _browserLanguageCode(),
          isLanguageExplicitlySet: false,
          emailNewsletter: emailNewsletter,
        );

        await _firestore.collection('users').doc(user.id).set({
          ...user.toMap(),
          ..._signUpEmailPrefs(emailNewsletter),
        });
        _userProfile = user;

        // Note: Email/password accounts don't have Google profile pictures
        // so no need to copy profile picture here
      }

      return true;
    } on FirebaseAuthException catch (e) {
      _lastEmailAuthErrorCode = e.code;
      debugPrint('Sign up error: ${e.code} ${e.message}');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// `emailPrefs` for a new profile, recording the sign-up choice and when it
  /// was made. Empty when no choice was shown, so the default applies.
  Map<String, dynamic> _signUpEmailPrefs(bool? emailNewsletter) {
    if (emailNewsletter == null) return const {};
    return {
      'emailPrefs': {
        'newsletter': emailNewsletter,
        'newsletterUpdatedAt': FieldValue.serverTimestamp(),
      },
    };
  }

  /// Language of the emails Firebase sends (verification, password reset),
  /// e.g. `nl`. Firebase's default templates are translated.
  Future<void> setEmailLanguage(String languageCode) async {
    try {
      await _auth.setLanguageCode(languageCode);
    } catch (e) {
      debugPrint('Error setting Firebase Auth language: $e');
    }
  }

  Future<void> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } catch (e) {
      debugPrint('Error sending email verification: $e');
      rethrow;
    }
  }

  /// Sign-in methods of the current user that can confirm a sensitive action
  /// such as deleting the account.
  bool get canReauthenticateWithPassword => _hasProvider('password');
  bool get canReauthenticateWithGoogle => _hasProvider('google.com');

  /// Accounts with Apple linked confirm deletion with Apple, whatever else
  /// they use: only that sign-in returns what's needed to revoke the app's
  /// Apple tokens.
  bool get canReauthenticateWithApple => _hasProvider('apple.com');

  /// From the last [reauthenticateWithApple]; used once by [deleteAccount].
  AppleRevocationToken? _appleRevocationToken;

  bool _hasProvider(String providerId) =>
      _auth.currentUser?.providerData.any((p) => p.providerId == providerId) ??
      false;

  /// Confirms the current user's identity with their password. Throws
  /// [FirebaseAuthException] (e.g. `wrong-password`, `invalid-credential`).
  Future<void> reauthenticateWithPassword(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  }

  /// Confirms the current user's identity by signing in with Google again.
  /// Throws [FirebaseAuthException] or [GoogleSignInException].
  Future<void> reauthenticateWithGoogle() async {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-current-user');
    if (kIsWeb) {
      await user.reauthenticateWithPopup(GoogleAuthProvider());
      return;
    }
    final googleSignIn = GoogleSignIn.instance;
    if (!_googleSignInInitialized) {
      await googleSignIn.initialize();
      _googleSignInInitialized = true;
    }
    final googleUser = await googleSignIn.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(code: 'missing-id-token');
    }
    await user.reauthenticateWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  /// Confirms the current user's identity by signing in with Apple again,
  /// and keeps what Apple returns so [deleteAccount] can revoke the app's
  /// Apple tokens. Throws [FirebaseAuthException].
  Future<void> reauthenticateWithApple() async {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-current-user');
    _appleRevocationToken = null;
    final provider = AppleAuthProvider()..addScope('email');
    final credential = kIsWeb
        ? await user.reauthenticateWithPopup(provider)
        : await user.reauthenticateWithProvider(provider);
    _appleRevocationToken = AppleRevocationToken.fromUserCredential(credential);
  }

  /// Deletes the current user's account and personal data
  /// (`deleteMyAccount`, see functions/lib/account-deletion.js), then signs
  /// out. Call right after one of the reauthenticate methods: the server
  /// requires a sign-in from the last few minutes.
  ///
  /// With Apple linked, first revokes the app's Apple tokens (this needs the
  /// signed-in user, so it can't wait until the account is gone). A failed
  /// revocation doesn't stop the deletion: the user can still remove the app
  /// under Sign in with Apple in their Apple ID settings.
  ///
  /// Throws [AccountDeletionException].
  Future<void> deleteAccount() async {
    await _revokeAppleTokensIfLinked();
    try {
      await FirebaseFunctions.instanceFor(region: 'europe-west1')
          .httpsCallable('deleteMyAccount')
          .call<void>();
    } on FirebaseFunctionsException catch (e) {
      throw AccountDeletionException(switch (e.message) {
        'requires-recent-login' => AccountDeletionError.requiresRecentLogin,
        'admin-account' => AccountDeletionError.adminAccount,
        _ => AccountDeletionError.failed,
      });
    } catch (e) {
      debugPrint('Account deletion error: $e');
      throw const AccountDeletionException(AccountDeletionError.failed);
    }
    // The server has deleted the sign-in account; drop the local session
    // right away so nothing writes to the deleted profile.
    await signOut();
    if (!kIsWeb && _googleSignInInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
  }

  Future<void> _revokeAppleTokensIfLinked() async {
    final token = _appleRevocationToken;
    _appleRevocationToken = null;
    if (!canReauthenticateWithApple) return;
    if (token == null) {
      debugPrint('Apple token revocation skipped: no Apple re-sign-in');
      return;
    }
    try {
      final revoked = await revokeAppleTokens(token, auth: _auth);
      if (!revoked) {
        debugPrint('Apple token revocation skipped: Apple returned no token');
      }
    } catch (e) {
      debugPrint('Apple token revocation failed: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
    }
  }

  Future<void> _updateLastLogin() async {
    if (_auth.currentUser == null) {
      return;
    }

    // CRITICAL: Wait for profile to be loaded before updating lastLoginAt
    // This prevents race conditions where createdAt might be overwritten
    final profileLoaded = await _ensureProfileLoaded();
    if (!profileLoaded) {
      debugPrint('Warning: Could not load profile before updating last login');
      return;
    }

    try {
      final now = DateTime.now();
      final uid = _auth.currentUser!.uid;

      // Use update() to only modify lastLoginAt and lastActiveAt
      // This ensures createdAt is never overwritten
      await _firestore.collection('users').doc(uid).update({
        'lastLoginAt': now,
        'lastActiveAt': now, // Also update lastActiveAt on login
      });

      // Update local profile if it exists
      if (_userProfile != null) {
        _userProfile = _userProfile!.copyWith(
          lastLoginAt: now,
          lastActiveAt: now,
        );
      }
    } catch (e) {
      debugPrint('Error updating last login: $e');
      // If update fails because document doesn't exist, that's okay
      // The profile loader will create it on next load
    }
  }

  /// Update lastActiveAt timestamp for the current user
  /// This is called on every page view for logged-in users
  Future<void> updateLastActiveAt() async {
    if (_auth.currentUser == null) {
      return;
    }

    try {
      final now = DateTime.now();
      final uid = _auth.currentUser!.uid;

      // Use update() to only modify lastActiveAt
      // This ensures createdAt and other fields are never overwritten
      await _firestore.collection('users').doc(uid).update({
        'lastActiveAt': now,
      });

      // Update local profile if it exists
      if (_userProfile != null) {
        _userProfile = _userProfile!.copyWith(lastActiveAt: now);
      }
    } catch (e) {
      debugPrint('Error updating last active: $e');
      // If update fails because document doesn't exist, that's okay
      // The profile loader will create it on next load
    }
  }

  /// Update user profile with optional display name and photo URL
  /// Returns true on success, false on failure
  /// If removePhoto is true, photoURL will be set to null (removing the profile picture)
  /// If removeDisplayName is true, displayName will be set to null
  Future<bool> updateProfile({
    String? displayName,
    String? photoURL,
    String? instagramUrl,
    String? bio,
    bool deleteOldPhoto = false,
    bool removePhoto = false,
    bool removeDisplayName = false,
    bool removeInstagramUrl = false,
    bool removeBio = false,
  }) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update profile: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      final oldPhotoURL = _userProfile!.photoURL;
      final updates = <String, dynamic>{};

      if (removeDisplayName) {
        updates['displayName'] = null;
      } else if (displayName != null) {
        updates['displayName'] = displayName;
      }

      // Handle photoURL update
      if (removePhoto) {
        // Explicitly removing profile picture
        updates['photoURL'] = null;
      } else if (photoURL != null) {
        // Setting new photo URL
        updates['photoURL'] = photoURL;
      }

      if (removeInstagramUrl) {
        updates['instagramUrl'] = null;
      } else if (instagramUrl != null) {
        updates['instagramUrl'] = instagramUrl;
      }

      if (removeBio) {
        updates['bio'] = null;
      } else if (bio != null) {
        updates['bio'] = bio;
      }

      // Delete old profile picture from Storage if requested and it exists
      if (deleteOldPhoto && oldPhotoURL != null && oldPhotoURL.isNotEmpty) {
        try {
          // Check if it's a Firebase Storage URL
          if (oldPhotoURL.contains('users/$userId/')) {
            final fileName = 'users/$userId/profile.jpg';
            final ref = _storage.ref().child(fileName);
            await ref.delete();
            debugPrint('Deleted old profile picture from Storage');
          }
        } catch (e) {
          // Non-critical error - log but continue
          debugPrint('Error deleting old profile picture: $e');
        }
      }

      // Update Firestore
      if (updates.isNotEmpty) {
        await _firestore.collection('users').doc(userId).update(updates);
      }

      // Sync Firebase Auth displayName so it stays consistent
      if (removeDisplayName || displayName != null) {
        await _auth.currentUser!.updateDisplayName(
          removeDisplayName ? '' : displayName!,
        );
      }

      // Update local profile
      _userProfile = _userProfile!.copyWith(
        displayName: removeDisplayName
            ? null
            : (displayName ?? _userProfile!.displayName),
        photoURL: removePhoto ? null : (photoURL ?? _userProfile!.photoURL),
        instagramUrl: removeInstagramUrl
            ? null
            : (instagramUrl ?? _userProfile!.instagramUrl),
        bio: removeBio ? null : (bio ?? _userProfile!.bio),
      );

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return false;
    }
  }

  /// Update username for the current user
  /// Returns true on success, false on failure
  Future<bool> updateUsername(String username) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update username: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      final success = await _userProfileService.updateUsername(
        userId,
        username,
      );

      if (success) {
        // Update local profile
        _userProfile = _userProfile!.copyWith(
          username: username.trim().toLowerCase(),
        );
        notifyListeners();
      }

      return success;
    } catch (e) {
      debugPrint('Error updating username: $e');
      return false;
    }
  }

  /// Update profile privacy setting for the current user
  /// Returns true on success, false on failure
  Future<bool> updateProfilePrivacy(bool isPublic) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update profile privacy: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      final success = await _userProfileService.updateProfilePrivacy(
        userId,
        isPublic,
      );

      if (success) {
        // Update local profile
        _userProfile = _userProfile!.copyWith(isPublicProfile: isPublic);
        notifyListeners();
      }

      return success;
    } catch (e) {
      debugPrint('Error updating profile privacy: $e');
      return false;
    }
  }

  /// Show or hide the built-in rated-spots list on the public profile.
  Future<bool> updateRatedSpotsListPublic(bool isPublic) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update rated-spots list visibility: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'isRatedSpotsListPublic': isPublic,
      });
      _userProfile = _userProfile!.copyWith(isRatedSpotsListPublic: isPublic);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating rated-spots list visibility: $e');
      return false;
    }
  }

  /// Show or hide the built-in added-spots list on the public profile.
  Future<bool> updateAddedSpotsListPublic(bool isPublic) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update added-spots list visibility: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'isAddedSpotsListPublic': isPublic,
      });
      _userProfile = _userProfile!.copyWith(isAddedSpotsListPublic: isPublic);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating added-spots list visibility: $e');
      return false;
    }
  }

  /// Update whether the user allows storing last-known location for alerts.
  Future<bool> updateShareLastKnownLocationForAlerts(bool enabled) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update location sharing preference: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'shareLastKnownLocationForAlerts': enabled,
      });

      _userProfile = _userProfile!.copyWith(
        shareLastKnownLocationForAlerts: enabled,
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating location sharing preference: $e');
      return false;
    }
  }

  /// Opt in or out of in-app notifications when a new spot is added near an
  /// enabled location of interest.
  Future<bool> updateNotifyNewSpotsNearby(bool enabled) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update new-spot notification preference: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'notifyNewSpotsNearby': enabled,
      });

      _userProfile = _userProfile!.copyWith(notifyNewSpotsNearby: enabled);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating new-spot notification preference: $e');
      return false;
    }
  }

  /// Opt in or out of in-app notifications when someone shares a public
  /// training plan near an enabled location of interest.
  Future<bool> updateNotifyTrainingPlansNearby(bool enabled) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update nearby training-plan notification preference: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'notifyTrainingPlansNearby': enabled,
      });

      _userProfile = _userProfile!.copyWith(notifyTrainingPlansNearby: enabled);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint(
        'Error updating nearby training-plan notification preference: $e',
      );
      return false;
    }
  }

  /// Opt in or out of in-app notifications when an event is added near an
  /// enabled location of interest.
  Future<bool> updateNotifyEventsNearby(bool enabled) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update nearby event notification preference: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'notifyEventsNearby': enabled,
      });

      _userProfile = _userProfile!.copyWith(notifyEventsNearby: enabled);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating nearby event notification preference: $e');
      return false;
    }
  }

  /// Opt in or out of reminders to check in when a planned training session
  /// has started.
  Future<bool> updateNotifyTrainingPlanCheckInReminders(bool enabled) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update training plan reminder preference: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'notifyTrainingPlanCheckInReminders': enabled,
      });

      _userProfile = _userProfile!.copyWith(
        notifyTrainingPlanCheckInReminders: enabled,
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating training plan reminder preference: $e');
      return false;
    }
  }

  /// Opt in or out of newsletter-style email, such as the yearly review.
  /// The email queue reads this right before each send.
  Future<bool> updateEmailNewsletter(bool enabled) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update newsletter email preference: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'emailPrefs.newsletter': enabled,
        'emailPrefs.newsletterUpdatedAt': FieldValue.serverTimestamp(),
      });

      _userProfile = _userProfile!.copyWith(emailNewsletter: enabled);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating newsletter email preference: $e');
      return false;
    }
  }

  /// Opt in or out of in-app notifications when someone checks in near an
  /// enabled location of interest.
  Future<bool> updateNotifyCheckInsNearby(bool enabled) async {
    if (_auth.currentUser == null || _userProfile == null) {
      debugPrint(
        'Cannot update nearby check-in notification preference: user not authenticated or profile not loaded',
      );
      return false;
    }

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'notifyCheckInsNearby': enabled,
      });

      _userProfile = _userProfile!.copyWith(notifyCheckInsNearby: enabled);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating nearby check-in notification preference: $e');
      return false;
    }
  }

  /// Update spot tracking lists in local profile (called by SpotTrackingService after Firestore update)
  void updateUserSpotTracking({
    required List<String> wantToVisit,
    required List<String> visited,
  }) {
    if (_userProfile == null) return;
    _userProfile = _userProfile!.copyWith(
      wantToVisit: wantToVisit,
      visited: visited,
    );
    notifyListeners();
  }

  Future<void> _seedPreferredLanguageIfMissing(
    String userId,
    Map<String, dynamic> data,
  ) async {
    if (data['preferredLanguageCode'] != null) {
      return;
    }
    final browserLanguage = _browserLanguageCode();
    await _firestore.collection('users').doc(userId).update({
      'preferredLanguageCode': browserLanguage,
      'isLanguageExplicitlySet': false,
    });
    _userProfile = _userProfile?.copyWith(
      preferredLanguageCode: browserLanguage,
      isLanguageExplicitlySet: false,
    );
  }

  String _browserLanguageCode() {
    final raw = ui.PlatformDispatcher.instance.locale.languageCode.trim();
    if (raw.isEmpty) return 'en';
    return raw.toLowerCase();
  }

  Future<bool> updatePreferredLanguageExplicit(String languageCode) async {
    if (_auth.currentUser == null || _userProfile == null) return false;
    final normalized = languageCode.trim().toLowerCase();
    if (normalized.isEmpty) return false;

    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'preferredLanguageCode': normalized,
        'isLanguageExplicitlySet': true,
      });
      _userProfile = _userProfile!.copyWith(
        preferredLanguageCode: normalized,
        isLanguageExplicitlySet: true,
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating explicit language preference: $e');
      return false;
    }
  }

  Future<bool> resetPreferredLanguageToBrowserDefault() async {
    if (_auth.currentUser == null || _userProfile == null) return false;
    final browserLanguage = _browserLanguageCode();
    try {
      final userId = _auth.currentUser!.uid;
      await _firestore.collection('users').doc(userId).update({
        'preferredLanguageCode': browserLanguage,
        'isLanguageExplicitlySet': false,
      });
      _userProfile = _userProfile!.copyWith(
        preferredLanguageCode: browserLanguage,
        isLanguageExplicitlySet: false,
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error resetting language preference to browser default: $e');
      return false;
    }
  }

  /// Check if a username is available
  /// Returns true if username is available, false if already taken
  Future<bool> checkUsernameAvailability(String username) async {
    return await _userProfileService.checkUsernameAvailability(username);
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      debugPrint('Password reset error: $e');
      rethrow;
    }
  }
}

enum AccountDeletionError {
  /// The server wants a fresh sign-in; ask the user to confirm again.
  requiresRecentLogin,

  /// Admin accounts can't delete themselves.
  adminAccount,
  failed,
}

class AccountDeletionException implements Exception {
  const AccountDeletionException(this.error);

  final AccountDeletionError error;

  @override
  String toString() => 'AccountDeletionException($error)';
}
