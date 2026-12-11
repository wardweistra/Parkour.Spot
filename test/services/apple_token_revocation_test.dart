import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/services/apple_token_revocation.dart';

void main() {
  late List<String> calls;

  Future<bool> revoke(
    AppleRevocationToken token, {
    bool isWeb = false,
    TargetPlatform platform = TargetPlatform.iOS,
  }) {
    return revokeAppleTokensWith(
      token,
      isWeb: isWeb,
      platform: platform,
      revokeWithAuthorizationCode: (code) async => calls.add('code:$code'),
      revokeAccessToken: (token) async => calls.add('android:$token'),
      revokeOnWeb: (token) async => calls.add('web:$token'),
    );
  }

  const both = AppleRevocationToken(authorizationCode: 'c1', accessToken: 'a1');

  setUp(() => calls = []);

  test('iOS revokes with the authorization code', () async {
    expect(await revoke(both), isTrue);
    expect(calls, ['code:c1']);
  });

  test('Android revokes the access token', () async {
    expect(await revoke(both, platform: TargetPlatform.android), isTrue);
    expect(calls, ['android:a1']);
  });

  test('the web revokes the access token through the JS SDK', () async {
    expect(await revoke(both, isWeb: true), isTrue);
    expect(calls, ['web:a1']);
  });

  test('nothing is sent when Apple returned no usable token', () async {
    expect(
      await revoke(const AppleRevocationToken(accessToken: 'a1')),
      isFalse,
    );
    expect(
      await revoke(
        const AppleRevocationToken(authorizationCode: 'c1'),
        platform: TargetPlatform.android,
      ),
      isFalse,
    );
    expect(await revoke(both, platform: TargetPlatform.windows), isFalse);
    expect(calls, isEmpty);
  });

  test('a failed revocation is reported to the caller', () async {
    await expectLater(
      revokeAppleTokensWith(
        both,
        isWeb: false,
        platform: TargetPlatform.iOS,
        revokeWithAuthorizationCode: (_) async => throw Exception('offline'),
        revokeAccessToken: (_) async {},
        revokeOnWeb: (_) async {},
      ),
      throwsException,
    );
  });
}
