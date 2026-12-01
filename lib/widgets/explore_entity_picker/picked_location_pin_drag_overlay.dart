import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../utils/map_screen_coordinates.dart';
import '../../utils/marker_icon_utils.dart';
import '../../utils/picked_location_pin_geometry.dart';

/// Enables dragging the picked-location pin on native mobile maps, matching the
/// PWA marker drag (tip anchor with an X on the ground while moving).
class PickedLocationPinDragOverlay extends StatefulWidget {
  const PickedLocationPinDragOverlay({
    super.key,
    required this.mapController,
    required this.location,
    required this.onLocationChanged,
    required this.onDraggingChanged,
  });

  final GoogleMapController? mapController;
  final LatLng location;
  final ValueChanged<LatLng> onLocationChanged;
  final ValueChanged<bool> onDraggingChanged;

  /// Native Google Maps marker drag with drop shadow works on web; Android
  /// needs a Flutter overlay so pin drag does not fight map pan gestures.
  static bool get isEnabled =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  State<PickedLocationPinDragOverlay> createState() =>
      _PickedLocationPinDragOverlayState();
}

class _PickedLocationPinDragOverlayState
    extends State<PickedLocationPinDragOverlay> {
  static const double _pinHeightLogical =
      MarkerIconUtils.mapPinSingleSpotLogicalHeight;
  static const double _hitRadiusLogical = 44;

  bool _dragging = false;
  Offset? _tipLogical;
  int _pointerId = -1;

  double get _pinWidthLogical =>
      MarkerIconUtils.mapPinLogicalWidthForHeight(_pinHeightLogical);

  static bool _usePhysicalScreenPixels(TargetPlatform platform) {
    return platform == TargetPlatform.android;
  }

  Future<Offset?> _tipLogicalForLocation(LatLng location) async {
    final controller = widget.mapController;
    if (controller == null) return null;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final platform = defaultTargetPlatform;
    try {
      final sc = await controller.getScreenCoordinate(location);
      return screenCoordinateToLogical(
        sc,
        devicePixelRatio: dpr,
        usePhysicalPixels: _usePhysicalScreenPixels(platform),
      );
    } catch (_) {
      return null;
    }
  }

  Future<LatLng?> _locationForTip(Offset tipLogical) async {
    final controller = widget.mapController;
    if (controller == null) return null;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final platform = defaultTargetPlatform;
    try {
      return await controller.getLatLng(
        logicalOffsetToScreenCoordinate(
          tipLogical,
          devicePixelRatio: dpr,
          usePhysicalPixels: _usePhysicalScreenPixels(platform),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _handlePointerDown(PointerDownEvent event) async {
    if (_pointerId != -1 || widget.mapController == null) return;
    _pointerId = event.pointer;
    final tip = await _tipLogicalForLocation(widget.location);
    // The pointer may have been released while awaiting (e.g. a quick tap).
    if (tip == null || !mounted || _pointerId != event.pointer) return;
    final head = PickedLocationPinGeometry.headFromTip(tip, _pinHeightLogical);
    if ((head - event.localPosition).distance > _hitRadiusLogical) return;

    setState(() {
      _dragging = true;
      _tipLogical = tip;
    });
    widget.onDraggingChanged(true);
  }

  Future<void> _handlePointerMove(PointerMoveEvent event) async {
    if (!_dragging || event.pointer != _pointerId) return;
    final tip =
        event.localPosition +
        Offset(0, PickedLocationPinGeometry.headAboveTipDp(_pinHeightLogical));
    final latLng = await _locationForTip(tip);
    if (!mounted || !_dragging || latLng == null) return;
    setState(() => _tipLogical = tip);
    widget.onLocationChanged(latLng);
  }

  void _handlePointerEnd(PointerEvent event) {
    if (event.pointer != _pointerId) return;
    _pointerId = -1;
    if (!_dragging) return;
    setState(() {
      _dragging = false;
      _tipLogical = null;
    });
    widget.onDraggingChanged(false);
  }

  @override
  Widget build(BuildContext context) {
    if (!PickedLocationPinDragOverlay.isEnabled) {
      return const SizedBox.shrink();
    }

    final tip = _tipLogical;

    return Stack(
      children: [
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _handlePointerDown,
            onPointerMove: _handlePointerMove,
            onPointerUp: _handlePointerEnd,
            onPointerCancel: _handlePointerEnd,
          ),
        ),
        if (_dragging && tip != null) ...[
          Positioned(
            left: tip.dx - 10,
            top: tip.dy - 10,
            child: IgnorePointer(
              child: Icon(
                Icons.close,
                size: 20,
                color: Theme.of(context).colorScheme.onSurface.withValues(
                      alpha: 0.55,
                    ),
              ),
            ),
          ),
          Positioned(
            left: tip.dx - _pinWidthLogical / 2,
            top: tip.dy - _pinHeightLogical,
            child: IgnorePointer(
              child: Image.asset(
                MarkerIconUtils.mapPinNormalSelectedAsset,
                width: _pinWidthLogical,
                height: _pinHeightLogical,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ],
    );
  }
}