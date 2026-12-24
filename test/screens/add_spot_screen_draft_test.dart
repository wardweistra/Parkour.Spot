import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/models/draft.dart';
import 'package:parkour_spot/models/spot_draft.dart';
import 'package:parkour_spot/screens/spots/add_spot_screen.dart';
import 'package:parkour_spot/services/auth_service.dart';
import 'package:parkour_spot/services/draft_service.dart';
import 'package:parkour_spot/services/geocoding_service.dart';
import 'package:parkour_spot/services/search_state_service.dart';
import 'package:parkour_spot/utils/image_preparation.dart';
import 'package:provider/provider.dart';

class _Maps extends GoogleMapsFlutterPlatform {
  @override
  Future<void> init(int mapId) async {}
  @override
  Widget buildViewWithConfiguration(
    int creationId,
    void Function(int id) onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) => const ColoredBox(color: Color(0xFFDDE8DD), child: SizedBox.expand());
}

class _Gps extends GeolocatorPlatform {
  _Gps({required this.allowed});
  final bool allowed;
  @override
  Future<LocationPermission> checkPermission() async =>
      allowed ? LocationPermission.always : LocationPermission.deniedForever;
  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async => Position(
    latitude: 51.5,
    longitude: -0.1,
    timestamp: DateTime(2027),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

class _User extends Fake implements User {
  @override
  String get uid => 'u1';
}

class _Auth extends ChangeNotifier implements AuthService {
  @override
  User? get currentUser => _User();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Search extends ChangeNotifier implements SearchStateService {
  @override
  bool get isSatellite => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Geocoding extends ChangeNotifier implements GeocodingService {
  int lookups = 0;
  @override
  Future<Map<String, String?>> geocodeCoordinatesDetails(
    double latitude,
    double longitude,
  ) async {
    lookups++;
    return {'address': 'South Bank', 'city': 'London', 'countryCode': 'GB'};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Drafts extends Fake implements DraftService {
  SpotDraft? stored;
  SpotDraft? saved;
  @override
  String newDraftId(String userId) => 'new';
  @override
  Future<Draft?> getDraft(String userId, String draftId) async => stored;
  @override
  Future<List<DraftPhoto>> loadPhotos(Draft draft) async => [
    for (final path in draft.photoPaths)
      DraftPhoto(
        PreparedImage(bytes: _pixel, contentType: 'image/png'),
        path: path,
      ),
  ];
  @override
  Future<DraftSaveResult> saveDraft(
    String userId,
    Draft draft, {
    required bool isNew,
    required List<DraftPhoto> photos,
    required Set<String> knownPhotoPaths,
    void Function(PreparedImage image, String path)? onPhotoStored,
    void Function(int current, int total)? onPhotoProgress,
  }) async {
    saved = draft as SpotDraft;
    return DraftSaveResult.saved;
  }

  @override
  Future<void> deletePhotos(Iterable<String> paths) async {}
}

final _pixel = Uint8List.fromList(
  '89504e470d0a1a0a0000000d49484452000000010000000108060000001f15c4890000000d'
          '49444154789c6360606060000000050001a5f645400000000049454e44ae426082'
      .splitPairs(),
);

extension on String {
  List<int> splitPairs() => [
    for (var i = 0; i < length; i += 2)
      int.parse(substring(i, i + 2), radix: 16),
  ];
}

void main() {
  late _Drafts drafts;
  late _Geocoding geocoding;

  setUp(() {
    drafts = _Drafts();
    geocoding = _Geocoding();
    GoogleMapsFlutterPlatform.instance = _Maps();
  });

  Future<void> open(
    WidgetTester tester, {
    bool gps = true,
    LatLng? location,
    String? draftId,
  }) async {
    tester.view
      ..physicalSize = const Size(1000, 2600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    GeolocatorPlatform.instance = _Gps(allowed: gps);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>(create: (_) => _Auth()),
          ChangeNotifierProvider<SearchStateService>(create: (_) => _Search()),
          ChangeNotifierProvider<GeocodingService>.value(value: geocoding),
          Provider<DraftService>.value(value: drafts),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorSchemeSeed: const Color(0xFF007FA8)),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AddSpotScreen(
                      initialLocation: location,
                      draftId: draftId,
                    ),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('keeps just where you are, and does not nag about it', (
    tester,
  ) async {
    await open(tester);
    await back(tester);
    expect(find.text('Open'), findsOneWidget);

    await open(tester);
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    expect(drafts.saved!.latitude, 51.5);
    expect(drafts.saved!.city, 'London');
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('never saves the default map position as the location', (
    tester,
  ) async {
    await open(tester, gps: false);
    expect(find.text('Save draft'), findsNothing);
    await tester.enterText(find.byType(TextFormField).first, 'Wall');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    expect(drafts.saved!.name, 'Wall');
    expect(drafts.saved!.hasLocation, isFalse);
    expect(drafts.saved!.address, isNull);
  });

  testWidgets('a pin from the map can be saved right away', (tester) async {
    await open(tester, location: const LatLng(52, 5));
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    expect(drafts.saved!.latitude, 52);
  });

  testWidgets('a draft without a location asks for one before submitting', (
    tester,
  ) async {
    drafts.stored = const SpotDraft(id: 'd', name: 'Wall', photoPaths: ['p']);
    await open(tester, draftId: 'd');
    expect(find.text('Edit draft'), findsOneWidget);
    expect(find.textContaining('pick a location on the map'), findsOneWidget);
    // Not filled in with wherever the user is now.
    expect(geocoding.lookups, 0);

    await tester.tap(find.byIcon(Icons.my_location));
    await tester.pumpAndSettle();
    expect(find.textContaining('pick a location on the map'), findsNothing);
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    expect(drafts.saved!.latitude, 51.5);
  });

  testWidgets('a complete draft reopens unchanged', (tester) async {
    drafts.stored = const SpotDraft(
      id: 'd',
      name: 'Wall',
      description: 'Dry',
      latitude: 52,
      longitude: 5,
      address: 'Dam 1',
      countryCode: 'NL',
      spotAccess: 'public',
      spotFeatures: ['walls_low'],
      spotFacilities: {'lighting': 'yes'},
      goodFor: ['vaults'],
      photoPaths: ['p'],
    );
    await open(tester, draftId: 'd');
    expect(find.text('Wall'), findsOneWidget);
    expect(find.text('Save draft'), findsNothing);
    expect(geocoding.lookups, 0);

    await tester.enterText(find.byType(TextFormField).first, 'Low wall');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    final saved = drafts.saved!;
    expect(saved.name, 'Low wall');
    expect(saved.description, 'Dry');
    expect((saved.latitude, saved.address), (52, 'Dam 1'));
    expect(saved.spotAccess, 'public');
    expect(saved.spotFeatures, ['walls_low']);
    expect(saved.spotFacilities, {'lighting': 'yes'});
    expect(saved.goodFor, ['vaults']);
  });
}
