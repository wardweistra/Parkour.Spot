import 'package:cloud_firestore/cloud_firestore.dart';

import 'event_draft.dart';
import 'spot_draft.dart';

/// Something a user started but has not submitted
/// (`users/{uid}/drafts/{draftId}`). Any field may be empty.
abstract class Draft {
  const Draft({
    required this.id,
    this.photoPaths = const <String>[],
    this.createdByApiClientName,
    this.updatedAt,
  });

  final String id;

  /// Storage paths in display order, readable by the owner only.
  final List<String> photoPaths;

  /// Name of the API key that made the draft, if one did.
  final String? createdByApiClientName;
  final DateTime? updatedAt;

  /// Value of the stored `kind` field.
  String get kind;

  /// The fields a user edits. Null marks a field that must not be stored.
  /// Photos and bookkeeping fields are left to the service.
  Map<String, Object?> toEditableFields();

  /// Null for a kind this version of the app does not know.
  static Draft? fromMap(String id, Map<String, dynamic> data) =>
      switch (data['kind']) {
        EventDraft.kindName => EventDraft.fromMap(id, data),
        SpotDraft.kindName => SpotDraft.fromMap(id, data),
        _ => null,
      };
}

/// Reads stored draft fields. A missing or malformed field counts as empty.
extension type DraftFields(Map<String, dynamic> data) {
  String? text(String key) {
    final value = data[key];
    return value is String && value.trim().isNotEmpty ? value : null;
  }

  DateTime? time(String key) {
    final value = data[key];
    return value is Timestamp ? value.toDate().toUtc() : null;
  }

  double? number(String key) {
    final value = data[key];
    return value is num ? value.toDouble() : null;
  }

  List<String> strings(String key) {
    final value = data[key];
    return value is List
        ? value.whereType<String>().toList(growable: false)
        : const <String>[];
  }
}

/// [value] without surrounding space, or null when nothing is left.
String? draftTextOrNull(String? value) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
