import 'dart:ui' show Offset;

/// Screen geometry for teardrop spot pins (anchor at bottom tip, head higher).
class PickedLocationPinGeometry {
  const PickedLocationPinGeometry._();

  /// Centre of the round pin head, as a fraction of pin height from the top.
  static const double headCentreFromTop = 57.5 / 160;

  static double headAboveTipDp(double pinHeightLogical) =>
      pinHeightLogical * (1 - headCentreFromTop);

  /// Map-widget-local tip (anchor) from the pin head centre.
  static Offset tipFromHead(Offset head, double pinHeightLogical) {
    return head + Offset(0, headAboveTipDp(pinHeightLogical));
  }

  /// Pin head centre from the tip screen position.
  static Offset headFromTip(Offset tip, double pinHeightLogical) {
    return tip - Offset(0, headAboveTipDp(pinHeightLogical));
  }
}
