import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/parkour_event.dart';
import 'package:parkour_spot/utils/event_duplicate_merge.dart';

ParkourEvent _event({
  String title = 'Original',
  String? description,
  List<String> imageUrls = const [],
  String? websiteUrl,
  DateTime? startAt,
  DateTime? endAt,
  bool isDateOnly = false,
  String? timeZone,
  String? timeZoneSource,
  double? latitude,
  double? longitude,
  String? address,
  String? city,
  String? countryCode,
  List<String> spotIds = const [],
  List<String> spotListIds = const [],
  List<String> parkourScoreEventIds = const [],
}) {
  return ParkourEvent(
    title: title,
    description: description,
    imageUrls: imageUrls,
    websiteUrl: websiteUrl,
    startAt: startAt ?? DateTime.utc(2026, 7, 1, 10),
    endAt: endAt,
    isDateOnly: isDateOnly,
    timeZone: timeZone,
    timeZoneSource: timeZoneSource,
    latitude: latitude,
    longitude: longitude,
    address: address,
    city: city,
    countryCode: countryCode,
    spotIds: spotIds,
    spotListIds: spotListIds,
    parkourScoreEventIds: parkourScoreEventIds,
  );
}

void main() {
  group('buildEventDuplicateMergeUpdates', () {
    test('returns empty map when no flags set', () {
      final original = _event(title: 'A');
      final duplicate = _event(
        title: 'B',
        description: 'Desc',
        imageUrls: ['https://example.com/a.jpg'],
      );

      expect(
        buildEventDuplicateMergeUpdates(
          original: original,
          duplicate: duplicate,
        ),
        isEmpty,
      );
    });

    test('appends unique photos only', () {
      final original = _event(imageUrls: ['https://example.com/a.jpg']);
      final duplicate = _event(
        imageUrls: ['https://example.com/a.jpg', 'https://example.com/b.jpg'],
      );

      final updates = buildEventDuplicateMergeUpdates(
        original: original,
        duplicate: duplicate,
        transferPhotos: true,
      );

      expect(updates['imageUrls'], [
        'https://example.com/a.jpg',
        'https://example.com/b.jpg',
      ]);
    });

    test('does not update photos when all already present', () {
      final original = _event(imageUrls: ['https://example.com/a.jpg']);
      final duplicate = _event(imageUrls: ['https://example.com/a.jpg']);

      expect(
        buildEventDuplicateMergeUpdates(
          original: original,
          duplicate: duplicate,
          transferPhotos: true,
        ),
        isEmpty,
      );
    });

    test('adds spots or lists of the same kind', () {
      expect(
        buildEventDuplicateMergeUpdates(
          original: _event(spotIds: ['s1']),
          duplicate: _event(spotIds: ['s1', 's2']),
          transferLinkedSpots: true,
        ),
        {
          'spotIds': ['s1', 's2'],
        },
      );
      expect(
        buildEventDuplicateMergeUpdates(
          original: _event(spotListIds: ['l1']),
          duplicate: _event(spotListIds: ['l2']),
          transferLinkedSpots: true,
        ),
        {
          'spotListIds': ['l1', 'l2'],
        },
      );
    });

    test(
      'overwrites title description location schedule website when flagged',
      () {
        final original = _event(
          title: 'Original',
          description: 'Old',
          websiteUrl: 'https://old.example',
          latitude: 1,
          longitude: 2,
          address: 'Old St',
          startAt: DateTime.utc(2026, 1, 1),
        );
        final duplicate = _event(
          title: 'Duplicate Title',
          description: 'New desc',
          websiteUrl: 'https://new.example',
          latitude: 50.1,
          longitude: 4.2,
          address: 'New St',
          city: 'Brussels',
          countryCode: 'BE',
          startAt: DateTime.utc(2026, 8, 15, 9),
          endAt: DateTime.utc(2026, 8, 15, 17),
          isDateOnly: true,
          timeZone: 'Europe/Brussels',
          timeZoneSource: 'feed',
        );

        final updates = buildEventDuplicateMergeUpdates(
          original: original,
          duplicate: duplicate,
          overwriteTitle: true,
          overwriteDescription: true,
          overwriteLocation: true,
          overwriteSchedule: true,
          overwriteWebsite: true,
        );

        expect(updates['title'], 'Duplicate Title');
        expect(updates['description'], 'New desc');
        expect(updates['websiteUrl'], 'https://new.example');
        expect(updates['latitude'], 50.1);
        expect(updates['longitude'], 4.2);
        expect(updates['address'], 'New St');
        expect(updates['city'], 'Brussels');
        expect(updates['countryCode'], 'BE');
        expect(
          updates['startAt'],
          Timestamp.fromDate(DateTime.utc(2026, 8, 15, 9)),
        );
        expect(
          updates['endAt'],
          Timestamp.fromDate(DateTime.utc(2026, 8, 15, 17)),
        );
        expect(updates['isDateOnly'], isTrue);
        expect(updates['timeZone'], 'Europe/Brussels');
        expect(updates['timeZoneSource'], 'feed');
      },
    );

    test('skips overwrite fields when duplicate lacks values', () {
      final original = _event(title: 'Original', description: 'Keep');
      final duplicate = _event(title: '  ', description: null, websiteUrl: '');

      final updates = buildEventDuplicateMergeUpdates(
        original: original,
        duplicate: duplicate,
        overwriteTitle: true,
        overwriteDescription: true,
        overwriteWebsite: true,
      );

      expect(updates, isEmpty);
    });
  });

  group('eventHas* helpers', () {
    test('detect transferable and overwriteable fields', () {
      final empty = _event(title: 'T');
      expect(eventHasTransferablePhotos(empty), isFalse);
      expect(eventHasTransferableLinkedSpots(empty), isFalse);
      expect(eventHasOverwriteDescription(empty), isFalse);
      expect(eventHasOverwriteLocation(empty), isFalse);
      expect(eventHasOverwriteWebsite(empty), isFalse);
      expect(eventHasOverwriteTitle(empty), isTrue);
      expect(eventHasOverwriteSchedule(empty), isTrue);

      final full = _event(
        title: 'T',
        description: 'D',
        imageUrls: ['https://example.com/x.jpg'],
        websiteUrl: 'https://example.com',
        latitude: 1,
        longitude: 2,
        spotIds: ['s1'],
      );
      expect(eventHasTransferablePhotos(full), isTrue);
      expect(eventHasTransferableLinkedSpots(full), isTrue);
      expect(eventHasOverwriteDescription(full), isTrue);
      expect(eventHasOverwriteLocation(full), isTrue);
      expect(eventHasOverwriteWebsite(full), isTrue);
    });
  });

  group('linked spots replace a pin', () {
    final pinned = _event(
      latitude: 42.38,
      longitude: -71.42,
      address: 'Old street 1',
      city: 'Sudbury',
      countryCode: 'US',
    );

    test('clears the pin when spots are added', () {
      final updates = buildEventDuplicateMergeUpdates(
        original: pinned,
        duplicate: _event(spotIds: ['hub']),
        transferLinkedSpots: true,
      );
      expect(updates['spotIds'], ['hub']);
      for (final field in [
        'latitude',
        'longitude',
        'address',
        'city',
        'countryCode',
      ]) {
        expect(updates[field], FieldValue.delete(), reason: field);
      }
    });

    test('clears the pin when a list is added', () {
      final updates = buildEventDuplicateMergeUpdates(
        original: pinned,
        duplicate: _event(spotListIds: ['l1']),
        transferLinkedSpots: true,
      );
      expect(updates['latitude'], FieldValue.delete());
    });

    test('overwrite location takes a linked duplicate over the pin', () {
      final updates = buildEventDuplicateMergeUpdates(
        original: pinned,
        duplicate: _event(spotIds: ['hub']),
        overwriteLocation: true,
      );
      expect(updates['spotIds'], ['hub']);
      expect(updates['latitude'], FieldValue.delete());
    });

    test('a map location replaces linked spots and lists', () {
      for (final original in [
        _event(spotIds: ['hub']),
        _event(spotListIds: ['l1']),
      ]) {
        final updates = buildEventDuplicateMergeUpdates(
          original: original,
          duplicate: _event(latitude: 1, longitude: 2),
          overwriteLocation: true,
        );
        expect(updates['latitude'], 1);
        expect(
          updates[original.spotIds.isEmpty ? 'spotListIds' : 'spotIds'],
          isEmpty,
        );
      }
    });

    test('an address without coordinates leaves linked spots alone', () {
      expect(
        buildEventDuplicateMergeUpdates(
          original: _event(spotIds: ['hub']),
          duplicate: _event(city: 'Sudbury'),
          overwriteLocation: true,
        ),
        isEmpty,
      );
    });

    test('a spot replaces a list and a list replaces spots', () {
      expect(
        buildEventDuplicateMergeUpdates(
          original: _event(spotListIds: ['l1']),
          duplicate: _event(spotIds: ['hub']),
          transferLinkedSpots: true,
        ),
        {
          'spotIds': ['hub'],
          'spotListIds': <String>[],
        },
      );
      expect(
        buildEventDuplicateMergeUpdates(
          original: _event(spotIds: ['hub']),
          duplicate: _event(spotListIds: ['l1']),
          transferLinkedSpots: true,
        ),
        {
          'spotIds': <String>[],
          'spotListIds': ['l1'],
        },
      );
    });

    test('leaves an original without a pin alone', () {
      final updates = buildEventDuplicateMergeUpdates(
        original: _event(),
        duplicate: _event(spotIds: ['hub']),
        transferLinkedSpots: true,
      );
      expect(updates.keys, ['spotIds']);
    });
  });

  group('ParkourScore ids', () {
    test('adds the ids the original lacks, keeping its own', () {
      final updates = buildEventDuplicateMergeUpdates(
        original: _event(parkourScoreEventIds: ['ps0', 'ps1']),
        duplicate: _event(parkourScoreEventIds: ['ps1', 'ps2']),
        transferParkourScoreIds: true,
      );
      expect(updates['parkourScoreEventIds'], ['ps0', 'ps1', 'ps2']);
    });

    test('writes nothing when none are missing or the option is off', () {
      expect(
        buildEventDuplicateMergeUpdates(
          original: _event(parkourScoreEventIds: ['ps1']),
          duplicate: _event(parkourScoreEventIds: ['ps1']),
          transferParkourScoreIds: true,
        ),
        isEmpty,
      );
      expect(
        buildEventDuplicateMergeUpdates(
          original: _event(),
          duplicate: _event(parkourScoreEventIds: ['ps1']),
        ),
        isEmpty,
      );
    });

    test('lists missing ids once', () {
      expect(
        parkourScoreIdsMissingFromOriginal(
          original: _event(parkourScoreEventIds: ['ps1']),
          duplicate: _event(parkourScoreEventIds: ['ps2', 'ps1', 'ps2']),
        ),
        ['ps2'],
      );
    });
  });
}
