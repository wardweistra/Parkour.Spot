// Drives the app through the App Store screenshot screens.
//
// Run through scripts/capture_store_screenshots.sh, not on its own: the test
// prints `STORE_SHOT <name>` when a screen is ready and holds it, and the
// script takes the screenshot with `xcrun simctl io` (that includes the
// native map, which Flutter's own screenshots leave out). It runs against
// production data, signed out. Location comes from a fake geolocator on
// London's South Bank: no permission prompt over the screens, and the map
// always starts in the same place.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/main.dart' as app;
import 'package:parkour_spot/router/app_router.dart';
import 'package:parkour_spot/services/search_state_service.dart';
import 'package:provider/provider.dart';

/// "South Bank - Imax 1", the spot the Play screenshots show too.
const _spotId = 'SS2h1MTqkpxA0c4PPfaZ';

class _SouthBankGeolocator extends GeolocatorPlatform {
  static final _position = Position(
    latitude: 51.5036,
    longitude: -0.1130,
    timestamp: DateTime.now(),
    accuracy: 10,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async => _position;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async => _position;

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) =>
      Stream.value(_position);

  @override
  Stream<ServiceStatus> getServiceStatusStream() =>
      Stream.value(ServiceStatus.enabled);
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester tester, int seconds) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Waits up to [seconds] for [finder]; fails the run if it never shows.
  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    int seconds = 30,
  }) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        throw StateError('Timed out waiting for $finder');
      }
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// Waits, as long as it takes, until the app reaches Firestore. A firewall
  /// on the Mac can hold a fresh install offline until someone allows it:
  /// the test prints `STORE_OFFLINE` and the script asks for that.
  Future<void> waitForNetwork(WidgetTester tester) async {
    final spot = FirebaseFirestore.instance.doc('spots/$_spotId');
    var reported = false;
    final end = DateTime.now().add(const Duration(minutes: 30));
    while (true) {
      Object? error;
      var done = false;
      spot
          .get(const GetOptions(source: Source.server))
          .then<void>(
            (_) {},
            onError: (Object e) {
              error = e;
            },
          )
          .whenComplete(() => done = true);
      while (!done) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      if (error == null) {
        if (reported) debugPrint('STORE_ONLINE');
        return;
      }
      if (DateTime.now().isAfter(end)) {
        throw StateError('Still offline after 30 minutes: $error');
      }
      if (!reported) {
        debugPrint('STORE_OFFLINE $error');
        reported = true;
      }
      await wait(tester, 5);
    }
  }

  Future<void> shot(WidgetTester tester, String name, {int settle = 8}) async {
    await wait(tester, settle);
    debugPrint('STORE_SHOT $name');
    // Hold still while the script captures the simulator screen.
    await wait(tester, 4);
  }

  Future<void> go(WidgetTester tester, String location) async {
    AppRouter.router.go(location);
    await wait(tester, 2);
  }

  testWidgets('store screenshots', (tester) async {
    GeolocatorPlatform.instance = _SouthBankGeolocator();
    // The map's own location dot asks iOS for access: the script grants it
    // now that this install exists (a grant before `flutter test` installs
    // doesn't survive).
    debugPrint('STORE_GRANT');
    await wait(tester, 4);
    app.main();
    // Splash, Firebase, first map data.
    await wait(tester, 12);
    await waitForNetwork(tester);

    // 1. The map around the simulator's location (South Bank, London).
    await go(tester, '/explore');
    await waitFor(tester, find.byIcon(Icons.my_location));
    await wait(tester, 4);
    // Center on "you" the way a user would; centering on its own at startup
    // can run before the map is ready and leave it on the default center.
    await tester.tap(find.byIcon(Icons.my_location).first);
    await shot(tester, 'map', settle: 10);

    // 2. and 4. A spot: the top, then its attributes.
    await go(tester, '/spot/$_spotId');
    final goodFor = find.text('Good for');
    await waitFor(tester, find.text('South Bank - Imax 1'));
    await shot(tester, 'detail_top', settle: 6);
    await tester.scrollUntilVisible(
      goodFor.first,
      400,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 30,
    );
    // Start the shot at the description, just below the status bar and the
    // floating back button, so nothing is cut off at the top.
    final description = find.textContaining('The world famous Imax 1').first;
    await Scrollable.ensureVisible(tester.element(description));
    await wait(tester, 1);
    final context = tester.element(description);
    final position = Scrollable.of(context).position;
    final topInset = MediaQuery.paddingOf(context).top;
    position.jumpTo(
      (position.pixels - topInset - 64).clamp(0, position.maxScrollExtent),
    );
    await shot(tester, 'detail_mid', settle: 4);

    // 5. A whole country.
    // A country URL only applies to a fresh explore screen (coming from
    // another route), and its lookup sometimes loses out to another camera
    // move and leaves the map empty: go again until the country shows spots.
    // The map's center and zoom as the app saved them, so the check doesn't
    // depend on what the search field or the spot count says. The zoom rules
    // out a lookup that lands on one city (Leiden, say) instead of the country.
    bool showsNetherlands() {
      final state = Provider.of<SearchStateService>(
        tester.element(find.byType(Scaffold).first),
        listen: false,
      );
      final lat = state.centerLat, lng = state.centerLng, zoom = state.zoom;
      return lat != null &&
          lng != null &&
          zoom != null &&
          lat > 50.7 &&
          lat < 53.6 &&
          lng > 3.3 &&
          lng < 7.3 &&
          zoom < 9;
    }

    for (var attempt = 0; attempt < 4; attempt++) {
      if (attempt > 0) {
        debugPrint('Netherlands did not show; trying again');
        await go(tester, '/spot/$_spotId');
      }
      await go(tester, '/explore?location=Netherlands');
      await wait(tester, 12);
      if (showsNetherlands()) break;
    }
    if (!showsNetherlands()) {
      throw StateError('The map never showed the Netherlands');
    }
    await shot(tester, 'nl', settle: 2);

    // 3. Its events: the "N activities" segment switches the bottom sheet to
    // the events stream and opens it. Wait for the count, which replaces a
    // bare "activities" label once the stream has loaded.
    final activities = find.textContaining(RegExp(r'^[\d,.]+ activit'));
    await waitFor(tester, activities);
    await tester.tap(activities.first);
    await waitFor(tester, find.textContaining('This event is '));
    // The stream opens with past activity above the "now" divider: start the
    // shot at "now", so it shows what's coming up.
    final now = find.text('now');
    await waitFor(tester, now);
    await wait(tester, 3);
    await Scrollable.ensureVisible(tester.element(now.first));
    await shot(tester, 'nl_events', settle: 3);
    // Back to the spots list, then close the sheet, so the filter shot sees
    // the sheet as it was.
    await tester.tap(find.textContaining(RegExp(r'^[\d,.]+ spots?$')).first);
    await wait(tester, 1);
    await tester.tap(find.byIcon(Icons.expand_more).first);
    await wait(tester, 2);

    // 6. Filters: photos and covered spots.
    await tester.tap(find.byTooltip('Filters').first);
    await wait(tester, 2);
    await tester.tap(find.text('Has photos').first);
    await wait(tester, 1);
    final covered = find.text('Covered');
    // Keep the top of the dialog in view: scroll only as far as needed.
    await Scrollable.ensureVisible(
      tester.element(covered.first),
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    await wait(tester, 1);
    await tester.tap(covered.first);
    await shot(tester, 'filter', settle: 3);
    // Leave the filters as they were.
    await tester.tap(find.text('Clear').last);
    await wait(tester, 1);
    final done = find.text('Done');
    if (done.evaluate().isNotEmpty) {
      await tester.tap(done.last);
    }
    await wait(tester, 2);

    // 7. What you can add.
    await go(tester, '/explore?tab=add');
    await shot(tester, 'addhub', settle: 4);
  });
}
