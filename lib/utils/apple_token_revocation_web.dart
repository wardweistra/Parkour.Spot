import 'dart:js_interop';

// FlutterFire's web plugin doesn't expose the JS SDK's revokeAccessToken
// (firebase_auth 7.1: "Android only"), so call it directly. firebase_core_web
// loads the Auth module as `window.firebase_auth`.

@JS('firebase_auth.getAuth')
external JSObject _getAuth();

@JS('firebase_auth.revokeAccessToken')
external JSPromise<JSAny?> _revokeAccessToken(JSObject auth, JSString token);

/// Revokes an Apple access token from a Sign in with Apple popup result.
Future<void> revokeAppleAccessTokenOnWeb(String accessToken) async {
  await _revokeAccessToken(_getAuth(), accessToken.toJS).toDart;
}
