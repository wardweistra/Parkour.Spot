import 'dart:math' as math;

import '../models/parkour_event.dart';

/// Why a candidate looks like the same event as the seed.
enum EventMatchReason {
  sameStart,
  overlappingDates,
  nearby,
  sameSpot,
  sameList,
  sameWebsite,
  sameParkourScore,
  similarTitle,
}

/// One candidate scored against the seed event.
class EventClusterMatch {
  const EventClusterMatch({
    required this.event,
    required this.likely,
    required this.reasons,
    this.distanceMeters,
  });

  final ParkourEvent event;
  final bool likely;
  final List<EventMatchReason> reasons;

  /// Distance between the two main locations, when both have one.
  final double? distanceMeters;
}

/// Distance under which two events count as being at the same place.
const double eventClusterNearbyMeters = 5000;

/// Title similarity from which two titles count as the same event.
const double eventClusterTitleSimilarity = 0.6;

/// The single-value field groups a moderator picks a source for.
enum EventClusterField { title, description, schedule, where, website }

/// Main coordinates: the server-resolved location, else the event's own pin.
({double latitude, double longitude})? eventMainCoordinates(
  ParkourEvent event,
) {
  final resolved = event.resolvedLocation;
  if (resolved != null) {
    return (latitude: resolved.latitude, longitude: resolved.longitude);
  }
  final lat = event.latitude;
  final lng = event.longitude;
  if (lat == null || lng == null || (lat == 0 && lng == 0)) return null;
  return (latitude: lat, longitude: lng);
}

double _haversineMeters(double lat1, double lng1, double lat2, double lng2) {
  const earthRadius = 6371000.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// End of the period an event occupies, for overlap checks.
DateTime _effectiveEnd(ParkourEvent event) {
  final end = event.endAt;
  if (end != null && !end.isBefore(event.startAt)) return end;
  return event.startAt.add(
    event.isDateOnly ? const Duration(days: 1) : const Duration(hours: 3),
  );
}

Set<String> _titleTokens(String title) {
  final normalized = title.toLowerCase().replaceAll(
    RegExp(r'[^\p{L}\p{N}]+', unicode: true),
    ' ',
  );
  return normalized.split(' ').where((token) => token.length >= 2).toSet();
}

/// Dice similarity of title words, 0–1. A title whose words all appear in the
/// other counts as a full match ("Jam" vs "Amsterdam Jam 2027" does not).
double eventTitleSimilarity(String a, String b) {
  final left = _titleTokens(a);
  final right = _titleTokens(b);
  if (left.isEmpty || right.isEmpty) return 0;
  final shared = left.intersection(right).length;
  final smaller = math.min(left.length, right.length);
  if (shared == smaller && smaller >= 2) return 1;
  return 2 * shared / (left.length + right.length);
}

String? _normalizedWebsite(String? url) {
  final trimmed = url?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri == null || uri.host.isEmpty) return trimmed.toLowerCase();
  final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  final path = uri.path.replaceFirst(RegExp(r'/+$'), '').toLowerCase();
  return '$host$path';
}

bool _sameSeriesInstance(ParkourEvent a, ParkourEvent b) {
  final sourceA = a.eventSourceId?.trim();
  final uidA = a.externalEventUid?.trim();
  if (sourceA == null || sourceA.isEmpty || uidA == null || uidA.isEmpty) {
    return false;
  }
  return sourceA == b.eventSourceId?.trim() &&
      uidA == b.externalEventUid?.trim();
}

/// Scores [candidate] against [seed].
///
/// Likely means the dates line up and at least one other signal agrees:
/// nearby, same spot or list, same website, same ParkourScore event, or a
/// similar title. Instances of one recurring import series are never likely.
EventClusterMatch scoreEventClusterCandidate({
  required ParkourEvent seed,
  required ParkourEvent candidate,
}) {
  final reasons = <EventMatchReason>[];

  final startGap = seed.startAt.difference(candidate.startAt).abs();
  final overlaps =
      seed.startAt.isBefore(_effectiveEnd(candidate)) &&
      candidate.startAt.isBefore(_effectiveEnd(seed));
  if (startGap <= const Duration(hours: 1)) {
    reasons.add(EventMatchReason.sameStart);
  } else if (overlaps) {
    reasons.add(EventMatchReason.overlappingDates);
  }
  final datesMatch = reasons.isNotEmpty;

  double? distance;
  final a = eventMainCoordinates(seed);
  final b = eventMainCoordinates(candidate);
  if (a != null && b != null) {
    distance = _haversineMeters(
      a.latitude,
      a.longitude,
      b.latitude,
      b.longitude,
    );
    if (distance <= eventClusterNearbyMeters) {
      reasons.add(EventMatchReason.nearby);
    }
  }

  if (seed.spotIds.any(candidate.spotIds.contains)) {
    reasons.add(EventMatchReason.sameSpot);
  }
  if (seed.spotListIds.any(candidate.spotListIds.contains)) {
    reasons.add(EventMatchReason.sameList);
  }
  final siteA = _normalizedWebsite(seed.websiteUrl);
  if (siteA != null && siteA == _normalizedWebsite(candidate.websiteUrl)) {
    reasons.add(EventMatchReason.sameWebsite);
  }
  if (seed.parkourScoreEventIds.any(candidate.parkourScoreEventIds.contains)) {
    reasons.add(EventMatchReason.sameParkourScore);
  }
  if (eventTitleSimilarity(seed.title, candidate.title) >=
      eventClusterTitleSimilarity) {
    reasons.add(EventMatchReason.similarTitle);
  }

  final otherSignal = reasons.any(
    (reason) =>
        reason != EventMatchReason.sameStart &&
        reason != EventMatchReason.overlappingDates,
  );
  final likely =
      datesMatch && otherSignal && !_sameSeriesInstance(seed, candidate);

  return EventClusterMatch(
    event: candidate,
    likely: likely,
    reasons: reasons,
    distanceMeters: distance,
  );
}

/// Scores and orders candidates: likely first, then by start-time distance.
List<EventClusterMatch> rankEventClusterCandidates({
  required ParkourEvent seed,
  required Iterable<ParkourEvent> candidates,
}) {
  final matches = [
    for (final candidate in candidates)
      if (candidate.id != null &&
          candidate.id != seed.id &&
          !candidate.isDuplicate)
        scoreEventClusterCandidate(seed: seed, candidate: candidate),
  ];
  matches.sort((x, y) {
    if (x.likely != y.likely) return x.likely ? -1 : 1;
    final gapX = seed.startAt.difference(x.event.startAt).abs();
    final gapY = seed.startAt.difference(y.event.startAt).abs();
    return gapX.compareTo(gapY);
  });
  return matches;
}

/// How much optional detail an event carries; breaks basis ties.
int eventClusterDetailScore(ParkourEvent event) {
  var score = 0;
  if ((event.description?.trim() ?? '').isNotEmpty) score++;
  if ((event.websiteUrl?.trim() ?? '').isNotEmpty) score++;
  if (event.imageUrls.isNotEmpty) score++;
  if (event.endAt != null) score++;
  if (event.spotIds.isNotEmpty || event.spotListIds.isNotEmpty) score += 2;
  if (event.latitude != null && event.longitude != null) score++;
  return score;
}

bool _isNativeOriginal(ParkourEvent event) =>
    event.isNativeEvent && !event.isDuplicate;

/// Events ordered by how good a source they are: natives first, then most
/// detail, then oldest.
List<ParkourEvent> orderEventsBySourcePriority(Iterable<ParkourEvent> events) {
  final ordered = events.toList();
  ordered.sort((a, b) {
    final nativeA = _isNativeOriginal(a);
    final nativeB = _isNativeOriginal(b);
    if (nativeA != nativeB) return nativeA ? -1 : 1;
    final detail = eventClusterDetailScore(b)
        .compareTo(eventClusterDetailScore(a));
    if (detail != 0) return detail;
    final createdA = a.createdAt ?? a.startAt;
    final createdB = b.createdAt ?? b.startAt;
    return createdA.compareTo(createdB);
  });
  return ordered;
}

/// The native event to update, or null when a new native should be created.
String? pickEventClusterBaseId(Iterable<ParkourEvent> events) {
  for (final event in orderEventsBySourcePriority(events)) {
    if (_isNativeOriginal(event)) return event.id;
  }
  return null;
}

bool eventClusterFieldHasValue(ParkourEvent event, EventClusterField field) {
  switch (field) {
    case EventClusterField.title:
      return event.title.trim().isNotEmpty;
    case EventClusterField.description:
      return (event.description?.trim() ?? '').isNotEmpty;
    case EventClusterField.schedule:
      return true;
    case EventClusterField.where:
      return event.spotIds.isNotEmpty ||
          event.spotListIds.isNotEmpty ||
          (event.latitude != null && event.longitude != null);
    case EventClusterField.website:
      return (event.websiteUrl?.trim() ?? '').isNotEmpty;
  }
}

/// A comparable key for a field's value, so identical values group together.
String eventClusterFieldKey(ParkourEvent event, EventClusterField field) {
  switch (field) {
    case EventClusterField.title:
      return event.title.trim();
    case EventClusterField.description:
      return event.description?.trim() ?? '';
    case EventClusterField.schedule:
      return [
        event.startAt.toUtc().toIso8601String(),
        event.endAt?.toUtc().toIso8601String() ?? '',
        event.isDateOnly,
        event.timeZone ?? '',
      ].join('|');
    case EventClusterField.where:
      if (event.spotListIds.isNotEmpty) {
        return 'lists:${(List.of(event.spotListIds)..sort()).join(',')}';
      }
      if (event.spotIds.isNotEmpty) {
        return 'spots:${(List.of(event.spotIds)..sort()).join(',')}';
      }
      if (event.latitude != null && event.longitude != null) {
        return 'pin:${event.latitude!.toStringAsFixed(5)},'
            '${event.longitude!.toStringAsFixed(5)},'
            '${event.address?.trim() ?? ''}';
      }
      return '';
    case EventClusterField.website:
      return _normalizedWebsite(event.websiteUrl) ?? '';
  }
}

/// One distinct value of a field and the events that carry it.
class EventClusterFieldOption {
  const EventClusterFieldOption({required this.key, required this.events});

  final String key;
  final List<ParkourEvent> events;

  ParkourEvent get representative => events.first;
}

/// Distinct values of [field] across [events], in source-priority order.
/// Empty values come last.
List<EventClusterFieldOption> eventClusterFieldOptions(
  List<ParkourEvent> events,
  EventClusterField field,
) {
  final byKey = <String, List<ParkourEvent>>{};
  for (final event in orderEventsBySourcePriority(events)) {
    byKey.putIfAbsent(eventClusterFieldKey(event, field), () => []).add(event);
  }
  final options = [
    for (final entry in byKey.entries)
      EventClusterFieldOption(key: entry.key, events: entry.value),
  ];
  options.sort((a, b) {
    final emptyA = a.key.isEmpty;
    final emptyB = b.key.isEmpty;
    if (emptyA != emptyB) return emptyA ? 1 : -1;
    return 0;
  });
  return options;
}

/// Default source per field: the base when it has a value, else the
/// highest-priority event that does.
Map<EventClusterField, String> defaultEventClusterFieldSources({
  required List<ParkourEvent> events,
  required String? baseId,
}) {
  final ordered = orderEventsBySourcePriority(events);
  final base = baseId == null
      ? null
      : ordered.where((event) => event.id == baseId).firstOrNull;
  final sources = <EventClusterField, String>{};
  for (final field in EventClusterField.values) {
    final pick = (base != null && eventClusterFieldHasValue(base, field))
        ? base
        : ordered.firstWhere(
            (event) => eventClusterFieldHasValue(event, field),
            orElse: () => base ?? ordered.first,
          );
    sources[field] = pick.id!;
  }
  return sources;
}

/// Fields [duplicate] changed since [previous], its last reviewed state.
/// Without a stored state, falls back to the duplicate's recorded changes.
Set<EventClusterField> eventClusterUpdatedFields({
  required ParkourEvent duplicate,
  required ParkourEvent? previous,
}) {
  if (previous != null) {
    return {
      for (final field in EventClusterField.values)
        if (eventClusterFieldKey(previous, field) !=
            eventClusterFieldKey(duplicate, field))
          field,
    };
  }
  return {
    for (final name in duplicate.duplicateChangedFields)
      ?switch (name) {
        'title' => EventClusterField.title,
        'description' => EventClusterField.description,
        'schedule' => EventClusterField.schedule,
        'location' || 'linkedSpots' => EventClusterField.where,
        'website' => EventClusterField.website,
        _ => null,
      },
  };
}

/// Default source per field when working through a duplicate's updates: the
/// duplicate's new value only where [original] still has its previous one, so
/// an edit made on the original is never replaced unasked. An emptied value is
/// never preselected.
Map<EventClusterField, String> eventClusterUpdateFieldSources({
  required ParkourEvent original,
  required ParkourEvent duplicate,
  required ParkourEvent? previous,
}) {
  final updated = eventClusterUpdatedFields(
    duplicate: duplicate,
    previous: previous,
  );
  return {
    for (final field in EventClusterField.values)
      field:
          previous != null &&
              updated.contains(field) &&
              eventClusterFieldHasValue(duplicate, field) &&
              eventClusterFieldKey(original, field) ==
                  eventClusterFieldKey(previous, field)
          ? duplicate.id!
          : original.id!,
  };
}

/// Events whose photos are preselected when working through updates. Photos
/// are merged, so the duplicate's are ticked only when it added some and the
/// original's photos are still the ones it had before.
Set<String> eventClusterUpdatePhotoIds({
  required ParkourEvent original,
  required ParkourEvent duplicate,
  required ParkourEvent? previous,
}) {
  final before = previous?.imageUrls.toSet();
  final added =
      before != null &&
      duplicate.imageUrls.any((url) => !before.contains(url)) &&
      before.length == original.imageUrls.toSet().length &&
      before.containsAll(original.imageUrls);
  return {
    if (original.imageUrls.isNotEmpty) original.id!,
    if (added) duplicate.id!,
  };
}

/// The event that results from the chosen sources. Photos are the union of
/// the events in [photoEventIds], base first, capped at 20.
ParkourEvent buildEventClusterPreview({
  required List<ParkourEvent> events,
  required String? baseId,
  required Map<EventClusterField, String> fieldSources,
  required Set<String> photoEventIds,
}) {
  final byId = {for (final event in events) event.id!: event};
  ParkourEvent from(EventClusterField field) =>
      byId[fieldSources[field]] ?? events.first;

  final titleSource = from(EventClusterField.title);
  final descriptionSource = from(EventClusterField.description);
  final schedule = from(EventClusterField.schedule);
  final where = from(EventClusterField.where);
  final website = from(EventClusterField.website);

  final photos = <String>[];
  for (final event in orderEventsBySourcePriority(events)) {
    if (!photoEventIds.contains(event.id)) continue;
    for (final url in event.imageUrls) {
      if (!photos.contains(url) && photos.length < 20) photos.add(url);
    }
  }

  final hasLists = where.spotListIds.isNotEmpty;
  final hasSpots = !hasLists && where.spotIds.isNotEmpty;
  final hasPin =
      !hasLists &&
      !hasSpots &&
      where.latitude != null &&
      where.longitude != null;

  final parkourScoreIds = <String>[];
  for (final event in events) {
    for (final id in event.parkourScoreEventIds) {
      if (!parkourScoreIds.contains(id)) parkourScoreIds.add(id);
    }
  }

  final base = baseId == null ? null : byId[baseId];
  return ParkourEvent(
    id: base?.id,
    title: titleSource.title.trim(),
    description: descriptionSource.description?.trim(),
    imageUrls: photos,
    websiteUrl: website.websiteUrl?.trim(),
    startAt: schedule.startAt,
    endAt: schedule.endAt,
    isDateOnly: schedule.isDateOnly,
    timeZone: schedule.timeZone,
    timeZoneSource: schedule.timeZoneSource,
    latitude: hasPin ? where.latitude : null,
    longitude: hasPin ? where.longitude : null,
    address: hasPin ? where.address : null,
    city: where.city ?? where.resolvedLocation?.city,
    countryCode: where.countryCode ?? where.resolvedLocation?.countryCode,
    spotIds: hasSpots ? List.of(where.spotIds) : const <String>[],
    spotListIds: hasLists ? List.of(where.spotListIds) : const <String>[],
    parkourScoreEventIds: parkourScoreIds,
    createdBy: base?.createdBy,
    createdAt: base?.createdAt,
    resolvedLocation: where.resolvedLocation,
  );
}

/// Whether nearby users were (probably) told about this event already.
/// Mirrors `eventLooksAnnounced` in functions/lib/event-duplicate-cluster.js.
bool eventLooksAnnounced(ParkourEvent event) {
  if (event.announcedAt != null) return true;
  if (event.isNativeEvent) {
    return !event.createdFromCreateNative && !event.needsModeratorReview;
  }
  return !event.needsModeratorReview;
}

/// The payload the `resolveEventDuplicateCluster` callable expects.
Map<String, dynamic> eventClusterResultPayload(ParkourEvent result) {
  return {
    'title': result.title,
    'description': result.description ?? '',
    'websiteUrl': result.websiteUrl ?? '',
    'imageUrls': result.imageUrls,
    'startAt': result.startAt.toUtc().toIso8601String(),
    'endAt': result.endAt?.toUtc().toIso8601String(),
    'isDateOnly': result.isDateOnly,
    'timeZone': result.timeZone ?? '',
    'timeZoneSource': result.timeZoneSource ?? '',
    'latitude': result.latitude,
    'longitude': result.longitude,
    'address': result.address ?? '',
    'city': result.city ?? '',
    'countryCode': result.countryCode ?? '',
    'spotIds': result.spotIds,
    'spotListIds': result.spotListIds,
  };
}

/// Whether the event has ended. Past events are never announced.
bool eventClusterIsPast(ParkourEvent event, {DateTime? now}) {
  final end =
      event.endAt ??
      (event.isDateOnly
          ? event.startAt.add(const Duration(days: 1))
          : event.startAt);
  return end.isBefore(now ?? DateTime.now());
}
