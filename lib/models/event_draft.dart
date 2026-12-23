import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// What an event still needs before it can be submitted.
enum EventDraftGap { title, date, location }

/// An event someone started but has not submitted
/// (`users/{uid}/drafts/{draftId}` with kind `event`). Any field may be empty.
@immutable
class EventDraft {
  const EventDraft({
    required this.id,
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
    this.photoPaths = const <String>[],
    this.createdByApiClientName,
    this.updatedAt,
  });

  static const String kind = 'event';

  final String id;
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

  /// Storage paths in display order, readable by the owner only.
  final List<String> photoPaths;

  /// Name of the API key that made the draft, if one did.
  final String? createdByApiClientName;
  final DateTime? updatedAt;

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
    String? text(String key) {
      final value = data[key];
      return value is String && value.trim().isNotEmpty ? value : null;
    }

    DateTime? time(String key) {
      final value = data[key];
      return value is Timestamp ? value.toDate().toUtc() : null;
    }

    double? number(String key) => (data[key] as num?)?.toDouble();

    List<String> strings(String key) {
      final value = data[key];
      return value is List
          ? value.whereType<String>().toList(growable: false)
          : const <String>[];
    }

    return EventDraft(
      id: id,
      title: text('title'),
      description: text('description'),
      websiteUrl: text('websiteUrl'),
      startAt: time('startAt'),
      endAt: time('endAt'),
      isDateOnly: data['isDateOnly'] == true,
      timeZone: text('timeZone'),
      latitude: number('latitude'),
      longitude: number('longitude'),
      address: text('address'),
      city: text('city'),
      countryCode: text('countryCode'),
      addressQuery: text('addressQuery'),
      spotIds: strings('spotIds'),
      spotListIds: strings('spotListIds'),
      photoPaths: strings('photoPaths'),
      createdByApiClientName: text('createdByApiClientName'),
      updatedAt: time('updatedAt'),
    );
  }

  /// The fields a user edits. Null marks a field that must not be stored.
  /// Photos and bookkeeping fields are left to the service.
  Map<String, Object?> toEditableFields() {
    String? text(String? value) {
      final trimmed = value?.trim() ?? '';
      return trimmed.isEmpty ? null : trimmed;
    }

    Timestamp? time(DateTime? value) =>
        value == null ? null : Timestamp.fromDate(value.toUtc());

    return {
      'title': text(title),
      'description': text(description),
      'websiteUrl': text(websiteUrl),
      'startAt': time(startAt),
      'endAt': time(endAt),
      'isDateOnly': isDateOnly,
      'timeZone': text(timeZone),
      'latitude': latitude,
      'longitude': longitude,
      'address': text(address),
      'city': text(city),
      'countryCode': text(countryCode),
      'addressQuery': text(addressQuery),
      'spotIds': spotIds,
      'spotListIds': spotListIds,
    };
  }
}
