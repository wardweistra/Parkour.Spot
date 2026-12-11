import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/utils/person_name.dart';

void main() {
  test('knownPersonName trims and treats blank or missing as unknown', () {
    expect(knownPersonName(' Ann '), 'Ann');
    expect(knownPersonName(null), isNull);
    expect(knownPersonName(''), isNull);
    expect(knownPersonName('   '), isNull);
  });
}
