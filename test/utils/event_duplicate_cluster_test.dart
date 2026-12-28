import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/parkour_event.dart';
import 'package:parkour_spot/utils/event_duplicate_cluster.dart';

ParkourEvent _event({
  required String id,
  String title = 'Amsterdam Jam',
  DateTime? startAt,
  DateTime? endAt,
  double? latitude = 52.37,
  double? longitude = 4.89,
  String? address = 'Museumplein',
  String? eventSourceId = 'src-1',
  String? externalEventUid,
  String? websiteUrl,
  String? description,
  List<String> spotIds = const [],
  List<String> imageUrls = const [],
  List<String> parkourScoreEventIds = const [],
  bool needsModeratorReview = true,
  bool createdFromCreateNative = false,
  String? duplicateOf,
  DateTime? createdAt,
}) {
  return ParkourEvent(
    id: id,
    title: title,
    description: description,
    startAt: startAt ?? DateTime.utc(2027, 5, 1, 10),
    endAt: endAt,
    latitude: latitude,
    longitude: longitude,
    address: address,
    eventSourceId: eventSourceId,
    externalEventUid: externalEventUid,
    websiteUrl: websiteUrl,
    spotIds: spotIds,
    imageUrls: imageUrls,
    parkourScoreEventIds: parkourScoreEventIds,
    needsModeratorReview: needsModeratorReview,
    createdFromCreateNative: createdFromCreateNative,
    duplicateOf: duplicateOf,
    createdAt: createdAt,
  );
}

void main() {
  final seed = _event(id: 'seed');

  group('scoreEventClusterCandidate', () {
    test('same start and nearby is likely', () {
      final match = scoreEventClusterCandidate(
        seed: seed,
        candidate: _event(id: 'c', title: 'Other name', latitude: 52.371),
      );
      expect(match.likely, isTrue);
      expect(match.reasons, contains(EventMatchReason.sameStart));
      expect(match.reasons, contains(EventMatchReason.nearby));
      expect(match.distanceMeters, lessThan(200));
    });

    test('same dates alone is not likely', () {
      final match = scoreEventClusterCandidate(
        seed: seed,
        candidate: _event(
          id: 'c',
          title: 'Berlin Freerun',
          latitude: 52.52,
          longitude: 13.40,
        ),
      );
      expect(match.likely, isFalse);
      expect(match.reasons, [EventMatchReason.sameStart]);
    });

    test('similar title without location is likely when dates overlap', () {
      final match = scoreEventClusterCandidate(
        seed: seed,
        candidate: _event(
          id: 'c',
          title: 'Amsterdam Jam 2027',
          startAt: DateTime.utc(2027, 5, 1, 12),
          latitude: null,
          longitude: null,
        ),
      );
      expect(match.likely, isTrue);
      expect(match.reasons, contains(EventMatchReason.overlappingDates));
      expect(match.reasons, contains(EventMatchReason.similarTitle));
    });

    test('nearby but a week apart is not likely', () {
      final match = scoreEventClusterCandidate(
        seed: seed,
        candidate: _event(id: 'c', startAt: DateTime.utc(2027, 5, 8, 10)),
      );
      expect(match.likely, isFalse);
    });

    test('same website counts after normalizing', () {
      final match = scoreEventClusterCandidate(
        seed: _event(id: 's', websiteUrl: 'https://www.jam.nl/2027/'),
        candidate: _event(
          id: 'c',
          title: 'x',
          latitude: null,
          longitude: null,
          websiteUrl: 'http://jam.nl/2027',
        ),
      );
      expect(match.reasons, contains(EventMatchReason.sameWebsite));
      expect(match.likely, isTrue);
    });

    test('instances of one import series are never likely', () {
      final match = scoreEventClusterCandidate(
        seed: _event(id: 's', externalEventUid: 'weekly'),
        candidate: _event(id: 'c', externalEventUid: 'weekly'),
      );
      expect(match.likely, isFalse);
    });
  });

  group('rankEventClusterCandidates', () {
    test('drops duplicates and the seed, likely first', () {
      final ranked = rankEventClusterCandidates(
        seed: seed,
        candidates: [
          _event(id: 'far', title: 'x', latitude: 40, longitude: 3),
          _event(id: 'dup', duplicateOf: 'n1'),
          _event(id: 'seed'),
          _event(id: 'near', title: 'y'),
        ],
      );
      expect(ranked.map((m) => m.event.id), ['near', 'far']);
    });
  });

  group('pickEventClusterBaseId', () {
    test('prefers a native over a more detailed import', () {
      final id = pickEventClusterBaseId([
        _event(id: 'imp', description: 'long', websiteUrl: 'https://x.nl'),
        _event(id: 'nat', eventSourceId: null),
      ]);
      expect(id, 'nat');
    });

    test('among natives picks the most detailed', () {
      final id = pickEventClusterBaseId([
        _event(id: 'a', eventSourceId: null),
        _event(id: 'b', eventSourceId: null, description: 'More'),
      ]);
      expect(id, 'b');
    });

    test('returns null when there is no native', () {
      expect(pickEventClusterBaseId([_event(id: 'a')]), isNull);
    });
  });

  group('defaultEventClusterFieldSources', () {
    test('uses the base unless it lacks a value', () {
      final sources = defaultEventClusterFieldSources(
        events: [
          _event(id: 'nat', eventSourceId: null),
          _event(id: 'imp', description: 'From the feed'),
        ],
        baseId: 'nat',
      );
      expect(sources[EventClusterField.title], 'nat');
      expect(sources[EventClusterField.description], 'imp');
    });
  });

  group('eventClusterFieldOptions', () {
    test('groups identical values and puts empty last', () {
      final options = eventClusterFieldOptions([
        _event(id: 'a'),
        _event(id: 'b', websiteUrl: 'https://jam.nl'),
        _event(id: 'c', websiteUrl: 'https://www.jam.nl/'),
      ], EventClusterField.website);
      expect(options.length, 2);
      expect(options.first.events.map((e) => e.id), containsAll(['b', 'c']));
      expect(options.last.key, '');
    });
  });

  group('buildEventClusterPreview', () {
    test('takes each field from its source and unions photos', () {
      final events = [
        _event(id: 'nat', eventSourceId: null, imageUrls: ['1.jpg']),
        _event(
          id: 'imp',
          title: 'Feed title',
          spotIds: ['spot-1'],
          imageUrls: ['1.jpg', '2.jpg'],
          parkourScoreEventIds: ['ps-1'],
        ),
      ];
      final preview = buildEventClusterPreview(
        events: events,
        baseId: 'nat',
        fieldSources: {
          EventClusterField.title: 'imp',
          EventClusterField.description: 'nat',
          EventClusterField.schedule: 'nat',
          EventClusterField.where: 'imp',
          EventClusterField.website: 'nat',
        },
        photoEventIds: {'nat', 'imp'},
      );
      expect(preview.id, 'nat');
      expect(preview.title, 'Feed title');
      expect(preview.spotIds, ['spot-1']);
      expect(preview.latitude, isNull);
      expect(preview.imageUrls, ['1.jpg', '2.jpg']);
      expect(preview.parkourScoreEventIds, ['ps-1']);
    });
  });

  group('eventLooksAnnounced', () {
    test('import waiting for review is not announced', () {
      expect(eventLooksAnnounced(_event(id: 'a')), isFalse);
    });

    test('hand-made native is announced', () {
      expect(
        eventLooksAnnounced(
          _event(id: 'a', eventSourceId: null, needsModeratorReview: false),
        ),
        isTrue,
      );
    });

    test('Create Native copy is not announced', () {
      expect(
        eventLooksAnnounced(
          _event(
            id: 'a',
            eventSourceId: null,
            needsModeratorReview: false,
            createdFromCreateNative: true,
          ),
        ),
        isFalse,
      );
    });
  });

  test('eventTitleSimilarity', () {
    expect(eventTitleSimilarity('Amsterdam Jam', 'amsterdam jam!'), 1);
    expect(eventTitleSimilarity('Jam', 'Amsterdam Jam 2027'), lessThan(0.6));
    expect(eventTitleSimilarity('', 'x'), 0);
  });

  group('duplicate updates', () {
    final previous = _event(id: 'dup', title: 'Jam', address: 'Old Street');
    final duplicate = _event(
      id: 'dup',
      title: 'Summer Jam',
      address: 'New Street',
    );
    ParkourEvent original({
      String title = 'Jam',
      List<String> spots = const [],
    }) => _event(
      id: 'orig',
      title: title,
      address: spots.isEmpty ? 'Old Street' : null,
      latitude: spots.isEmpty ? 52.37 : null,
      longitude: spots.isEmpty ? 4.89 : null,
      spotIds: spots,
      eventSourceId: null,
    );

    test('marks only the fields the duplicate changed', () {
      expect(
        eventClusterUpdatedFields(duplicate: duplicate, previous: previous),
        {EventClusterField.title, EventClusterField.where},
      );
    });

    test('takes new values where the original was not edited', () {
      final sources = eventClusterUpdateFieldSources(
        original: original(),
        duplicate: duplicate,
        previous: previous,
      );
      expect(sources[EventClusterField.title], 'dup');
      expect(sources[EventClusterField.where], 'dup');
      expect(sources[EventClusterField.schedule], 'orig');
    });

    test('keeps what was edited or linked on the original', () {
      final sources = eventClusterUpdateFieldSources(
        original: original(title: 'Our Jam', spots: ['hub']),
        duplicate: duplicate,
        previous: previous,
      );
      expect(sources[EventClusterField.title], 'orig');
      expect(sources[EventClusterField.where], 'orig');
    });

    test('preselects nothing without a previous state', () {
      final sources = eventClusterUpdateFieldSources(
        original: original(),
        duplicate: duplicate,
        previous: null,
      );
      expect(sources.values.toSet(), {'orig'});
    });

    test('ticks duplicate photos only when added to unchanged photos', () {
      Set<String> ticked(List<String> originalPhotos) =>
          eventClusterUpdatePhotoIds(
            original: _event(
              id: 'orig',
              imageUrls: originalPhotos,
              eventSourceId: null,
            ),
            duplicate: _event(id: 'dup', imageUrls: ['a', 'b']),
            previous: _event(id: 'dup', imageUrls: ['a']),
          );
      expect(ticked(['a']), {'orig', 'dup'});
      expect(ticked(['c']), {'orig'});
    });
  });
}
