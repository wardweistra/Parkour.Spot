import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/parkour_event.dart';

/// Builds Firestore field updates to apply to [original] when merging data from
/// [duplicate] during mark-as-duplicate. Returns an empty map when nothing changes.
///
/// An event's location is one of spot lists, spots or a map location, so
/// choosing one kind removes the others from [original].
///
/// [transferLinkedSpots] adds to spots or lists of the same kind and replaces
/// anything else. [overwriteLocation] replaces the original's location with the
/// duplicate's, whichever kind it is.
Map<String, dynamic> buildEventDuplicateMergeUpdates({
  required ParkourEvent original,
  required ParkourEvent duplicate,
  bool transferPhotos = false,
  bool transferLinkedSpots = false,
  bool overwriteTitle = false,
  bool overwriteDescription = false,
  bool overwriteLocation = false,
  bool overwriteSchedule = false,
  bool overwriteWebsite = false,
  bool transferParkourScoreIds = false,
}) {
  final updates = <String, dynamic>{};

  if (transferPhotos && duplicate.imageUrls.isNotEmpty) {
    final existingPhotos = List<String>.from(original.imageUrls);
    final newPhotos = duplicate.imageUrls
        .where((url) => !existingPhotos.contains(url))
        .toList();
    if (newPhotos.isNotEmpty) {
      updates['imageUrls'] = [...existingPhotos, ...newPhotos];
    }
  }

  if (overwriteTitle && duplicate.title.trim().isNotEmpty) {
    updates['title'] = duplicate.title;
  }

  if (overwriteDescription) {
    final description = duplicate.description?.trim();
    if (description != null && description.isNotEmpty) {
      updates['description'] = duplicate.description;
    }
  }

  // Spot lists win over spots, and either wins over a map location.
  final usesLists = duplicate.spotListIds.isNotEmpty;
  if (usesLists || duplicate.spotIds.isNotEmpty) {
    if (transferLinkedSpots || overwriteLocation) {
      final sameKind = usesLists
          ? original.spotListIds.isNotEmpty
          : original.spotListIds.isEmpty && original.spotIds.isNotEmpty;
      final keep = sameKind && !overwriteLocation;
      final spotIds = usesLists
          ? const <String>[]
          : <String>{
              if (keep) ...original.spotIds,
              ...duplicate.spotIds,
            }.toList();
      final spotListIds = usesLists
          ? <String>{
              if (keep) ...original.spotListIds,
              ...duplicate.spotListIds,
            }.toList()
          : const <String>[];
      if (!_sameIds(spotIds, original.spotIds)) updates['spotIds'] = spotIds;
      if (!_sameIds(spotListIds, original.spotListIds)) {
        updates['spotListIds'] = spotListIds;
      }
      if (_hasPin(original)) {
        for (final field in const [
          'latitude',
          'longitude',
          'address',
          'city',
          'countryCode',
        ]) {
          updates[field] = FieldValue.delete();
        }
      }
    }
  } else if (overwriteLocation) {
    final hasCoordinates =
        duplicate.latitude != null &&
        duplicate.longitude != null &&
        (duplicate.latitude != 0.0 || duplicate.longitude != 0.0);
    final originalLinked =
        original.spotIds.isNotEmpty || original.spotListIds.isNotEmpty;
    if (hasCoordinates) {
      updates['latitude'] = duplicate.latitude;
      updates['longitude'] = duplicate.longitude;
      if (original.spotIds.isNotEmpty) updates['spotIds'] = const <String>[];
      if (original.spotListIds.isNotEmpty) {
        updates['spotListIds'] = const <String>[];
      }
    }
    // Address text alone is not a map location, so it cannot replace links.
    if (hasCoordinates || !originalLinked) {
      if (duplicate.address != null && duplicate.address!.trim().isNotEmpty) {
        updates['address'] = duplicate.address;
      }
      if (duplicate.city != null && duplicate.city!.trim().isNotEmpty) {
        updates['city'] = duplicate.city;
      }
      if (duplicate.countryCode != null &&
          duplicate.countryCode!.trim().isNotEmpty) {
        updates['countryCode'] = duplicate.countryCode;
      }
    }
  }

  if (overwriteSchedule) {
    updates['startAt'] = Timestamp.fromDate(duplicate.startAt.toUtc());
    updates['endAt'] = duplicate.endAt != null
        ? Timestamp.fromDate(duplicate.endAt!.toUtc())
        : null;
    updates['isDateOnly'] = duplicate.isDateOnly;
    updates['timeZone'] = duplicate.timeZone;
    updates['timeZoneSource'] = duplicate.timeZoneSource;
  }

  if (overwriteWebsite) {
    final website = duplicate.websiteUrl?.trim();
    if (website != null && website.isNotEmpty) {
      updates['websiteUrl'] = duplicate.websiteUrl;
    }
  }

  if (transferParkourScoreIds) {
    final added = parkourScoreIdsMissingFromOriginal(
      original: original,
      duplicate: duplicate,
    );
    if (added.isNotEmpty) {
      updates['parkourScoreEventIds'] = [
        ...original.parkourScoreEventIds,
        ...added,
      ];
    }
  }

  return updates;
}

bool _sameIds(List<String> left, List<String> right) =>
    left.length == right.length && left.toSet().containsAll(right);

bool _hasPin(ParkourEvent event) =>
    event.latitude != null && event.longitude != null;

/// ParkourScore ids on [duplicate] that [original] does not carry yet.
List<String> parkourScoreIdsMissingFromOriginal({
  required ParkourEvent original,
  required ParkourEvent duplicate,
}) {
  final existing = original.parkourScoreEventIds.toSet();
  return duplicate.parkourScoreEventIds
      .where((id) => !existing.contains(id))
      .toSet()
      .toList();
}

/// Whether [event] has photos that can be transferred to an original.
bool eventHasTransferablePhotos(ParkourEvent event) =>
    event.imageUrls.isNotEmpty;

/// Whether [event] has linked spots/lists that can be transferred.
bool eventHasTransferableLinkedSpots(ParkourEvent event) =>
    event.spotIds.isNotEmpty || event.spotListIds.isNotEmpty;

bool eventHasOverwriteTitle(ParkourEvent event) =>
    event.title.trim().isNotEmpty;

bool eventHasOverwriteDescription(ParkourEvent event) =>
    event.description != null && event.description!.trim().isNotEmpty;

bool eventHasOverwriteLocation(ParkourEvent event) {
  if (event.latitude != null &&
      event.longitude != null &&
      (event.latitude != 0.0 || event.longitude != 0.0)) {
    return true;
  }
  if (event.address != null && event.address!.trim().isNotEmpty) return true;
  if (event.city != null && event.city!.trim().isNotEmpty) return true;
  if (event.countryCode != null && event.countryCode!.trim().isNotEmpty) {
    return true;
  }
  return false;
}

/// Schedule is always present on events ([ParkourEvent.startAt] is required).
bool eventHasOverwriteSchedule(ParkourEvent _) => true;

bool eventHasOverwriteWebsite(ParkourEvent event) =>
    event.websiteUrl != null && event.websiteUrl!.trim().isNotEmpty;
