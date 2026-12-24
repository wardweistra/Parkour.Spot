import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'draft.dart';

/// What an event still needs before it can be submitted.
enum EventDraftGap { title, date, location }

/// An event someone started but has not submitted
/// (`users/{uid}/drafts/{draftId}` with kind `event`). Any field may be empty.
@immutable
class EventDraft extends Draft {
  const EventDraft({
    required super.id,
    this.title,
    this.description,
    this.websiteUrl,
    this.startAt,
    this.endAt,
    this.isDateOnly = false,
    this.timeZone,
    this.latitude,
    this.longitude,
    this.address,
    this.city,
    this.countryCode,
    this.addressQuery,
    this.spotIds = const <String>[],
    this.spotListIds = const <String>[],
    super.photoPaths,
    super.createdByApiClientName,
    super.updatedAt,
  });

  static const String kindName = 'event';

  @override
  String get kind => kindName;

  final String? title;
  final String? description;
  final String? websiteUrl;

  /// Null until a date was chosen.
  final DateTime? startAt;
  final DateTime? endAt;
  final bool isDateOnly;

  /// Null while the time zone follows the location.
  final String? timeZone;
  final double? latitude;
  final double? longitude;
  final String? address;
  final String? city;
  final String? countryCode;

  /// Address that was typed but not looked up yet.
  final String? addressQuery;
  final List<String> spotIds;
  final List<String> spotListIds;

  bool get hasPin => latitude != null && longitude != null;

  Set<EventDraftGap> get gaps => {
    if (title == null) EventDraftGap.title,
    if (startAt == null) EventDraftGap.date,
    if (!hasPin && spotIds.isEmpty && spotListIds.isEmpty)
      EventDraftGap.location,
  };

  bool isPast(DateTime now) {
    final end = endAt ?? startAt;
    return end != null && end.isBefore(now);
  }

  factory EventDraft.fromMap(String id, Map<String, dynamic> data) {
    final fields = DraftFields(data);
    return EventDraft(
      id: id,
      title: fields.text('title'),
      description: fields.text('description'),
      websiteUrl: fields.text('websiteUrl'),
      startAt: fields.time('startAt'),
      endAt: fields.time('endAt'),
      isDateOnly: data['isDateOnly'] == true,
      timeZone: fields.text('timeZone'),
      latitude: fields.number('latitude'),
      longitude: fields.number('longitude'),
      address: fields.text('address'),
      city: fields.text('city'),
      countryCode: fields.text('countryCode'),
      addressQuery: fields.text('addressQuery'),
      spotIds: fields.strings('spotIds'),
      spotListIds: fields.strings('spotListIds'),
      photoPaths: fields.strings('photoPaths'),
      createdByApiClientName: fields.text('createdByApiClientName'),
      updatedAt: fields.time('updatedAt'),
    );
  }

  @override
  Map<String, Object?> toEditableFields() {
    Timestamp? time(DateTime? value) =>
        value == null ? null : Timestamp.fromDate(value.toUtc());

    return {
      'title': draftTextOrNull(title),
      'description': draftTextOrNull(description),
      'websiteUrl': draftTextOrNull(websiteUrl),
      'startAt': time(startAt),
      'endAt': time(endAt),
      'isDateOnly': isDateOnly,
      'timeZone': draftTextOrNull(timeZone),
      'latitude': latitude,
      'longitude': longitude,
      'address': draftTextOrNull(address),
      'city': draftTextOrNull(city),
      'countryCode': draftTextOrNull(countryCode),
      'addressQuery': draftTextOrNull(addressQuery),
      'spotIds': spotIds,
      'spotListIds': spotListIds,
    };
  }
}
