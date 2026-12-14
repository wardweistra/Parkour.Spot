import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/utils/image_url_utils.dart';

void main() {
  const saved =
      'http://127.0.0.1:9199/v0/b/bucket/o/spots%2Fa.jpg?alt=media&token=t';

  test('points a loopback Storage URL at the emulator host', () {
    expect(
      rewriteEmulatorLocalhostUrl(saved, host: '192.168.1.20'),
      'http://192.168.1.20:9199/v0/b/bucket/o/spots%2Fa.jpg?alt=media&token=t',
    );
    expect(
      rewriteEmulatorLocalhostUrl(
        'http://localhost:9199/v0/b/bucket/o/x',
        host: '10.0.2.2',
      ),
      'http://10.0.2.2:9199/v0/b/bucket/o/x',
    );
  });

  test('leaves URLs alone when the emulator host is the loopback', () {
    expect(rewriteEmulatorLocalhostUrl(saved, host: '127.0.0.1'), saved);
  });

  test('leaves non-loopback URLs alone', () {
    const remote = 'https://firebasestorage.googleapis.com/v0/b/bucket/o/x';
    expect(rewriteEmulatorLocalhostUrl(remote, host: '192.168.1.20'), remote);
  });
}
