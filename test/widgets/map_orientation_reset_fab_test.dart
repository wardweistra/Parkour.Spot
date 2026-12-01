import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/widgets/map_orientation_reset_fab.dart';

void main() {
  testWidgets('shows only while turned or tilted and resets only orientation', (
    tester,
  ) async {
    const target = LatLng(52.09, 5.12);
    final camera = ValueNotifier<CameraPosition?>(null);
    addTearDown(camera.dispose);
    CameraUpdate? update;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MapOrientationResetFab(
            camera: camera,
            onReset: (value) => update = value,
            heroTag: 'reset',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final fab = find.byType(FloatingActionButton);
    expect(fab, findsNothing);

    camera.value = const CameraPosition(target: target, zoom: 16, tilt: 30);
    await tester.pump();
    expect(fab, findsOneWidget);

    camera.value = const CameraPosition(target: target, zoom: 16, bearing: 90);
    await tester.pump();
    await tester.tap(fab);
    final json = update!.toJson() as List<Object?>;
    expect(json.first, 'newCameraPosition');
    expect(
      CameraPosition.fromMap(json[1]),
      const CameraPosition(target: target, zoom: 16),
    );

    camera.value = const CameraPosition(target: target, zoom: 16);
    await tester.pump();
    expect(fab, findsNothing);
  });
}
