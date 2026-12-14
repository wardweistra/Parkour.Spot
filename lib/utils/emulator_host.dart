import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Host the app uses to reach the local Firebase emulators.
///
/// `--dart-define=EMULATOR_HOST=<ip>` wins: a physical phone has to use the
/// dev machine's network address. Otherwise web, desktop and the iOS
/// simulator use the loopback address, and the Android emulator uses
/// `10.0.2.2`, its alias for the host's loopback.
String emulatorHost() {
  const override = String.fromEnvironment('EMULATOR_HOST');
  if (override.isNotEmpty) return override;
  return (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
      ? '10.0.2.2'
      : '127.0.0.1';
}
