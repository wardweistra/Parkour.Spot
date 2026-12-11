import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../utils/apple_token_revocation_stub.dart'
    if (dart.library.js_interop) '../utils/apple_token_revocation_web.dart'
    as web;

/// What Apple returned when the user confirmed with Sign in with Apple:
/// enough to revoke the app's Apple tokens when the account is deleted, as
/// App Review guideline 5.1.1(v) asks.
///
/// Apple platforms return an authorization code, Android and the web an
/// access token.
@immutable
class AppleRevocationToken {
  const AppleRevocationToken({this.authorizationCode, this.accessToken});

  factory AppleRevocationToken.fromUserCredential(UserCredential credential) {
    return AppleRevocationToken(
      authorizationCode: _nonEmpty(
        credential.additionalUserInfo?.authorizationCode,
      ),
      accessToken: _nonEmpty(credential.credential?.accessToken),
    );
  }

  final String? authorizationCode;
  final String? accessToken;

  static String? _nonEmpty(String? value) =>
      (value == null || value.isEmpty) ? null : value;
}

/// Revokes [token] the way the platform supports. Returns false when the
/// platform didn't return what it needs (nothing was sent); throws when the
/// revocation itself fails.
Future<bool> revokeAppleTokens(
  AppleRevocationToken token, {
  required FirebaseAuth auth,
}) {
  return revokeAppleTokensWith(
    token,
    isWeb: kIsWeb,
    platform: defaultTargetPlatform,
    revokeWithAuthorizationCode: auth.revokeTokenWithAuthorizationCode,
    revokeAccessToken: auth.revokeAccessToken,
    revokeOnWeb: web.revokeAppleAccessTokenOnWeb,
  );
}

/// [revokeAppleTokens] with every platform call passed in.
@visibleForTesting
Future<bool> revokeAppleTokensWith(
  AppleRevocationToken token, {
  required bool isWeb,
  required TargetPlatform platform,
  required Future<void> Function(String code) revokeWithAuthorizationCode,
  required Future<void> Function(String accessToken) revokeAccessToken,
  required Future<void> Function(String accessToken) revokeOnWeb,
}) async {
  final code = token.authorizationCode;
  final accessToken = token.accessToken;
  if (isWeb) {
    if (accessToken == null) return false;
    await revokeOnWeb(accessToken);
    return true;
  }
  switch (platform) {
    case TargetPlatform.iOS:
    case TargetPlatform.macOS:
      if (code == null) return false;
      await revokeWithAuthorizationCode(code);
      return true;
    case TargetPlatform.android:
      if (accessToken == null) return false;
      await revokeAccessToken(accessToken);
      return true;
    default:
      return false;
  }
}
