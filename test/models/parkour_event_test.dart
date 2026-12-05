import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/event_resolved_location.dart';
import 'package:parkour_spot/models/parkour_event.dart';

void main() {
  group('ParkourEvent', () {
    test('fromMap parses required fields and linked spot IDs', () {
      final startAt = DateTime.utc(2026, 5, 8, 17, 0);
      final endAt = DateTime.utc(2026, 5, 8, 19, 0);
      final createdAt = DateTime.utc(2026, 5, 1, 10, 0);
      final updatedAt = DateTime.utc(2026, 5, 2, 10, 0);

      final event = ParkourEvent.fromMap({
        'id': 'event-1',
        'title': 'Sunset Jam',
        'description': 'Open training session',
        'imageUrls': ['https://img.example/1.jpg', 'https://img.example/2.jpg'],
        'websiteUrl': 'https://parkour.spot/events/sunset-jam',
        'startAt': Timestamp.fromDate(startAt),
        'endAt': Timestamp.fromDate(endAt),
        'isDateOnly': true,
        'timeZone': 'Europe/Paris',
        'latitude': 52.3702,
        'longitude': 4.8952,
        'address': 'Amsterdam, Netherlands',
        'spotIds': ['spot-a', 'spot-b'],
        'spotListIds': ['list-1'],
        'createdBy': 'admin-uid',
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'contributors': [
          {'userId': 'user-1', 'userName': 'Alice'},
        ],
      });

      expect(event.id, 'event-1');
      expect(event.title, 'Sunset Jam');
      expect(event.description, 'Open training session');
      expect(event.imageUrls, [
        'https://img.example/1.jpg',
        'https://img.example/2.jpg',
      ]);
      expect(event.websiteUrl, 'https://parkour.spot/events/sunset-jam');
      expect(event.startAt.toUtc(), startAt);
      expect(event.endAt?.toUtc(), endAt);
      expect(event.isDateOnly, isTrue);
      expect(event.timeZone, 'Europe/Paris');
      expect(event.latitude, 52.3702);
      expect(event.longitude, 4.8952);
      expect(event.address, 'Amsterdam, Netherlands');
      expect(event.spotIds, ['spot-a', 'spot-b']);
      expect(event.spotListIds, ['list-1']);
      expect(event.createdBy, 'admin-uid');
      expect(event.createdAt?.toUtc(), createdAt);
      expect(event.updatedAt?.toUtc(), updatedAt);
      expect(event.contributors, [
        {'userId': 'user-1', 'userName': 'Alice'},
      ]);
      expect(event.duplicateOf, isNull);
      expect(event.isNativeEvent, isTrue);
    });

    test(
      'fromMap parses duplicateOf and external source for isNativeEvent',
      () {
        final event = ParkourEvent.fromMap({
          'title': 'Synced',
          'startAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
          'spotIds': const ['spot-x'],
          'eventSourceId': 'ics-source',
          'duplicateOf': 'native-original',
        });
        expect(event.duplicateOf, 'native-original');
        expect(event.isNativeEvent, isFalse);
        expect(event.isDuplicate, isTrue);
      },
    );

    test('isDuplicate ignores blank duplicateOf', () {
      final event = ParkourEvent(
        title: 'Jam',
        startAt: DateTime.utc(2026, 1, 1),
        duplicateOf: '  ',
      );
      expect(event.isDuplicate, isFalse);
    });

    test('hasLocation is true for coordinates, spots, or lists', () {
      final withCoords = ParkourEvent(
        title: 'Jam',
        startAt: DateTime.utc(2026, 1, 1),
        latitude: 52.37,
        longitude: 4.89,
      );
      final withSpots = ParkourEvent(
        title: 'Jam',
        startAt: DateTime.utc(2026, 1, 1),
        spotIds: const ['spot-1'],
      );
      final withLists = ParkourEvent(
        title: 'Jam',
        startAt: DateTime.utc(2026, 1, 1),
        spotListIds: const ['list-1'],
      );
      final missing = ParkourEvent(
        title: 'Jam',
        startAt: DateTime.utc(2026, 1, 1),
      );

      expect(withCoords.hasLocation, isTrue);
      expect(withSpots.hasLocation, isTrue);
      expect(withLists.hasLocation, isTrue);
      expect(missing.hasLocation, isFalse);
    });

    test('toFirestore keeps linked spots and trims description', () {
      final event = ParkourEvent(
        id: 'event-2',
        title: 'Community Session',
        description: '  Meet and train  ',
        imageUrls: const ['https://img.example/event.jpg'],
        websiteUrl: ' https://event.example/info ',
        startAt: DateTime.utc(2026, 6, 1, 14, 0),
        endAt: DateTime.utc(2026, 6, 1, 16, 0),
        isDateOnly: false,
        timeZone: 'Europe/Paris',
        latitude: 48.8566,
        longitude: 2.3522,
        address: '  Paris, France ',
        spotIds: const ['spot-c', 'spot-d'],
        createdBy: 'admin-uid',
        createdAt: DateTime.utc(2026, 5, 25, 8, 0),
        updatedAt: DateTime.utc(2026, 5, 25, 9, 0),
      );

      final map = event.toFirestore();

      expect(map['title'], 'Community Session');
      expect(map['description'], 'Meet and train');
      expect(map['imageUrls'], ['https://img.example/event.jpg']);
      expect(map['websiteUrl'], 'https://event.example/info');
      expect(map['timeZone'], 'Europe/Paris');
      expect(map['spotIds'], ['spot-c', 'spot-d']);
      expect(map['spotListIds'], isEmpty);
      expect(map['startAt'], DateTime.utc(2026, 6, 1, 14, 0));
      expect(map['endAt'], DateTime.utc(2026, 6, 1, 16, 0));
      expect(map['latitude'], 48.8566);
      expect(map['longitude'], 2.3522);
      expect(map['address'], 'Paris, France');
      expect(map['createdBy'], 'admin-uid');
      expect(map['createdAt'], DateTime.utc(2026, 5, 25, 8, 0));
      expect(map['updatedAt'], DateTime.utc(2026, 5, 25, 9, 0));
      expect(map.containsKey('isDateOnly'), isFalse);
    });

    test('fromMap defaults spotListIds to empty list', () {
      final event = ParkourEvent.fromMap({
        'title': 'No lists',
        'startAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
        'spotIds': const <String>[],
      });
      expect(event.spotListIds, isEmpty);
    });

    test('reads and writes ParkourScore ids', () {
      final event = ParkourEvent.fromMap({
        'title': 'Qualifier',
        'startAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
        'parkourScoreEventIds': [' ps1 ', '', 7, 'ps2'],
      });
      expect(event.parkourScoreEventIds, ['ps1', 'ps2']);
      expect(event.toFirestore()['parkourScoreEventIds'], ['ps1', 'ps2']);
      expect(
        event
            .copyWith(parkourScoreEventIds: const <String>[])
            .toFirestore()
            .containsKey('parkourScoreEventIds'),
        isFalse,
      );
    });

    test('toFirestore includes duplicateOf when non-empty', () {
      final event = ParkourEvent(
        title: 'Dup',
        startAt: DateTime.utc(2026, 7, 1, 12, 0),
        spotIds: const ['spot-z'],
        duplicateOf: '  orig-id  ',
      );
      final map = event.toFirestore();
      expect(map['duplicateOf'], 'orig-id');
    });

    test('fromMap parses duplicate pending-change fields', () {
      final event = ParkourEvent.fromMap({
        'title': 'Synced',
        'startAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
        'duplicateOf': 'native-original',
        'duplicateHasPendingChanges': true,
        'duplicateChangedFields': ['title', 'schedule', 'unknown'],
        'duplicateReviewBaseline': {'title': 'Previous jam'},
      });
      expect(event.duplicateHasPendingChanges, isTrue);
      expect(event.duplicateChangedFields, ['title', 'schedule', 'unknown']);
      expect(event.duplicateReviewBaseline, {'title': 'Previous jam'});
      expect(event.hasDuplicatePendingChanges, isTrue);
    });

    test('toFirestore omits duplicate review snapshot fields', () {
      final event = ParkourEvent(
        title: 'Dup',
        startAt: DateTime.utc(2026, 7, 1, 12, 0),
        duplicateOf: 'orig-id',
        duplicateHasPendingChanges: true,
        duplicateChangedFields: const ['title'],
        duplicateReviewBaseline: const {'title': 'Previous jam'},
      );
      final map = event.toFirestore();
      expect(map.containsKey('duplicateHasPendingChanges'), isFalse);
      expect(map.containsKey('duplicateChangedFields'), isFalse);
      expect(map.containsKey('duplicateReviewBaseline'), isFalse);
    });

    test('hasDuplicatePendingChanges requires a duplicate link', () {
      final event = ParkourEvent(
        title: 'Jam',
        startAt: DateTime.utc(2026, 1, 1),
        duplicateHasPendingChanges: true,
      );
      expect(event.hasDuplicatePendingChanges, isFalse);
    });

    test('fromMap and toFirestore round-trip needsModeratorReview', () {
      final event = ParkourEvent.fromMap({
        'title': 'Synced jam',
        'startAt': Timestamp.fromDate(DateTime.utc(2026, 8, 1)),
        'spotIds': const <String>[],
        'eventSourceId': 'ics-source',
        'needsModeratorReview': true,
      });
      expect(event.needsModeratorReview, isTrue);

      final map = event.toFirestore();
      expect(map['needsModeratorReview'], isTrue);
    });

    test('toFirestore includes date-only schedule fields when set', () {
      final event = ParkourEvent(
        title: 'Holiday Jam',
        startAt: DateTime.utc(2026, 12, 24),
        endAt: DateTime.utc(2026, 12, 26, 23, 59, 59, 999),
        isDateOnly: true,
        timeZone: 'Europe/Paris',
      );
      final map = event.toFirestore();
      expect(map['isDateOnly'], isTrue);
      expect(map['timeZone'], 'Europe/Paris');
    });

    test('toFirestore includes contributors when present', () {
      final event = ParkourEvent(
        title: 'Contributed event',
        startAt: DateTime.utc(2026, 7, 10, 12, 0),
        contributors: const [
          {'userId': 'user-2', 'userName': 'Bob'},
        ],
      );
      final map = event.toFirestore();
      expect(map['contributors'], [
        {'userId': 'user-2', 'userName': 'Bob'},
      ]);
    });

    test('fromMap parses createdFromCreateNative', () {
      final event = ParkourEvent.fromMap({
        'title': 'Promoted',
        'startAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
        'spotIds': const <String>[],
        'createdFromCreateNative': true,
      });
      expect(event.createdFromCreateNative, isTrue);
      expect(event.isNativeEvent, isTrue);
    });

    test('toFirestore includes createdFromCreateNative when true', () {
      final event = ParkourEvent(
        title: 'Promoted',
        startAt: DateTime.utc(2026, 1, 1, 12, 0),
        spotIds: const <String>[],
        createdBy: 'mod-uid',
        createdFromCreateNative: true,
      );
      final map = event.toFirestore();
      expect(map['createdFromCreateNative'], isTrue);
      expect(map.containsKey('eventSourceId'), isFalse);
    });

    test('native copy from external omits import fields', () {
      final external = ParkourEvent(
        title: 'ICS Jam',
        description: 'Imported session',
        imageUrls: const ['https://img.example/ics.jpg'],
        websiteUrl: 'https://example.com/event',
        startAt: DateTime.utc(2026, 8, 1, 18, 0),
        endAt: DateTime.utc(2026, 8, 1, 20, 0),
        latitude: 51.0,
        longitude: 5.0,
        address: 'Utrecht',
        spotIds: const ['spot-1'],
        spotListIds: const ['list-1'],
        eventSourceId: 'source-abc',
        eventSourceName: 'Community calendar',
        externalEventUid: 'uid-1',
        externalEventKey: 'key-1',
        createdBy: 'external-event-sync',
      );
      expect(external.isNativeEvent, isFalse);

      final native = ParkourEvent(
        title: external.title,
        description: external.description,
        imageUrls: external.imageUrls,
        websiteUrl: external.websiteUrl,
        startAt: external.startAt,
        endAt: external.endAt,
        latitude: external.latitude,
        longitude: external.longitude,
        address: external.address,
        spotIds: external.spotIds,
        spotListIds: external.spotListIds,
        createdBy: 'moderator-uid',
        createdAt: DateTime.utc(2026, 5, 17, 12, 0),
        updatedAt: DateTime.utc(2026, 5, 17, 12, 0),
        duplicateOf: null,
        createdFromCreateNative: true,
      );

      expect(native.isNativeEvent, isTrue);
      final map = native.toFirestore();
      expect(map['title'], 'ICS Jam');
      expect(map['spotIds'], ['spot-1']);
      expect(map['spotListIds'], ['list-1']);
      expect(map.containsKey('eventSourceId'), isFalse);
      expect(map.containsKey('eventSourceName'), isFalse);
      expect(map.containsKey('externalEventUid'), isFalse);
      expect(map.containsKey('externalEventKey'), isFalse);
      expect(map['createdFromCreateNative'], isTrue);
    });

    test('reads resolvedLocation and never writes it back', () {
      final event = ParkourEvent.fromMap({
        'title': 'Gent tour',
        'startAt': Timestamp.fromDate(DateTime.utc(2026, 11, 1, 10)),
        'spotListIds': ['list-1'],
        'resolvedLocation': {
          'source': 'list',
          'latitude': 51.05,
          'longitude': 3.72,
          'city': 'Gent',
          'countryCode': 'be',
          'spotId': 'spot-b',
          'spotName': 'Kouter',
          'spotListId': 'list-1',
          'spotListName': 'Gent tour spots',
        },
      });

      final resolved = event.resolvedLocation!;
      expect(resolved.source, EventResolvedLocationSource.list);
      expect(resolved.latitude, 51.05);
      expect(resolved.spotListName, 'Gent tour spots');
      expect(event.effectiveCity, 'Gent');
      expect(event.effectiveCountryCode, 'BE');
      expect(event.toFirestore().containsKey('resolvedLocation'), isFalse);
    });

    test('a linked spot wins over a city left from an earlier pin', () {
      final event = ParkourEvent.fromMap({
        'title': 'Lil GIZMO',
        'startAt': Timestamp.fromDate(DateTime.utc(2026, 11, 1, 10)),
        'spotIds': ['spot-1'],
        'city': 'Hamburg',
        'countryCode': 'DE',
        'resolvedLocation': {
          'source': 'spot',
          'latitude': 50.88,
          'longitude': 4.72,
          'city': 'Leuven',
          'countryCode': 'be',
          'spotId': 'spot-1',
          'spotName': 'Hal 5',
        },
      });

      expect(event.effectiveCity, 'Leuven');
      expect(event.effectiveCountryCode, 'BE');
    });

    test('effective city and country prefer the event fields', () {
      final event = ParkourEvent.fromMap({
        'title': 'Venue jam',
        'startAt': Timestamp.fromDate(DateTime.utc(2026, 11, 1, 10)),
        'city': 'Antwerpen',
        'countryCode': 'be',
        'resolvedLocation': {
          'source': 'venue',
          'latitude': 51.2,
          'longitude': 4.4,
          'city': 'Other',
          'countryCode': 'NL',
        },
      });

      expect(event.effectiveCity, 'Antwerpen');
      expect(event.effectiveCountryCode, 'BE');
    });

    test('ignores a resolvedLocation without coordinates', () {
      final event = ParkourEvent.fromMap({
        'title': 'Broken',
        'startAt': Timestamp.fromDate(DateTime.utc(2026, 11, 1, 10)),
        'resolvedLocation': {'source': 'spot', 'city': 'Gent'},
      });

      expect(event.resolvedLocation, isNull);
      expect(event.effectiveCity, isNull);
    });
  });
}
