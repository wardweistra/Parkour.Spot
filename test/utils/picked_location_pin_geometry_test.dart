import 'dart:ui' show Offset;

import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/utils/marker_icon_utils.dart';
import 'package:parkour_spot/utils/picked_location_pin_geometry.dart';

void main() {
  test('tip and head convert symmetrically', () {
    const height = MarkerIconUtils.mapPinSingleSpotLogicalHeight;
    const tip = Offset(120, 240);
    final head = PickedLocationPinGeometry.headFromTip(tip, height);
    expect(
      PickedLocationPinGeometry.tipFromHead(head, height),
      tip,
    );
  });
}