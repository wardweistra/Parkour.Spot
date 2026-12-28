import 'dart:ui' show Offset;

import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Converts a map-widget-local offset (logical px) to [ScreenCoordinate] for
/// [GoogleMapController.getLatLng]. On Android the Maps plugin uses physical
/// pixels; on web, logical px match CSS px.
ScreenCoordinate logicalOffsetToScreenCoordinate(
  Offset logical, {
  required double devicePixelRatio,
  required bool usePhysicalPixels,
}) {
  if (!usePhysicalPixels) {
    return ScreenCoordinate(x: logical.dx.round(), y: logical.dy.round());
  }
  return ScreenCoordinate(
    x: (logical.dx * devicePixelRatio).round(),
    y: (logical.dy * devicePixelRatio).round(),
  );
}

/// Inverse of [logicalOffsetToScreenCoordinate] for [getScreenCoordinate] results.
Offset screenCoordinateToLogical(
  ScreenCoordinate coordinate, {
  required double devicePixelRatio,
  required bool usePhysicalPixels,
}) {
  if (!usePhysicalPixels) {
    return Offset(coordinate.x.toDouble(), coordinate.y.toDouble());
  }
  return Offset(
    coordinate.x / devicePixelRatio,
    coordinate.y / devicePixelRatio,
  );
}
