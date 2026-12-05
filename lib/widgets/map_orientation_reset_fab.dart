import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../l10n/app_localizations.dart';
import '../utils/map_camera_utils.dart';

/// Map button that turns the map back to north-up and flat. Only visible while
/// the camera is turned or tilted; its arrow points north.
class MapOrientationResetFab extends StatelessWidget {
  const MapOrientationResetFab({
    super.key,
    required this.camera,
    required this.onReset,
    required this.heroTag,
  });

  /// Latest camera position. Listened to here so that camera moves rebuild only
  /// this button and not the whole map screen.
  final ValueListenable<CameraPosition?> camera;

  /// Called with the camera update that restores the default orientation.
  final ValueChanged<CameraUpdate> onReset;

  final Object heroTag;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<CameraPosition?>(
      valueListenable: camera,
      builder: (context, position, _) {
        if (position == null || !isCameraTurnedOrTilted(position)) {
          return const SizedBox.shrink();
        }
        return PointerInterceptor(
          child: FloatingActionButton(
            onPressed: () => onReset(resetOrientationCameraUpdate(position)),
            heroTag: heroTag,
            mini: true,
            tooltip: AppLocalizations.of(context)!.mapResetOrientation,
            child: Transform.rotate(
              angle: -position.bearing * math.pi / 180,
              child: const Icon(Icons.navigation),
            ),
          ),
        );
      },
    );
  }
}
