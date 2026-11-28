import 'dart:ui' show Offset;

import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/utils/map_screen_coordinates.dart';

void main() {
  test('physical pixel round-trip', () {
    const logical = Offset(100.5, 200.25);
    const dpr = 2.0;
    final sc = logicalOffsetToScreenCoordinate(
      logical,
      devicePixelRatio: dpr,
      usePhysicalPixels: true,
    );
    expect(sc.x, 201);
    expect(sc.y, 401);
    final back = screenCoordinateToLogical(
      sc,
      devicePixelRatio: dpr,
      usePhysicalPixels: true,
    );
    expect(back.dx, closeTo(100.5, 0.01));
    expect(back.dy, closeTo(200.5, 0.01));
  });
}