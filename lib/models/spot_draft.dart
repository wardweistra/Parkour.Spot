import 'package:flutter/foundation.dart';

import 'draft.dart';

/// What a spot still needs before it can be submitted.
enum SpotDraftGap { name, location, photo }

/// A spot someone started but has not submitted.
@immutable
class SpotDraft extends Draft {
  const SpotDraft({
    required super.id,
    this.name,
    this.description,
    this.latitude,
    this.longitude,
    this.address,
    this.city,
    this.countryCode,
    this.spotAccess,
    this.spotFeatures = const <String>[],
    this.spotFacilities = const <String, String>{},
    this.goodFor = const <String>[],
    super.photoPaths,
    super.createdByApiClientName,
    super.updatedAt,
  });

  static const String kindName = 'spot';

  @override
  String get kind => kindName;

  final String? name;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? address;
  final String? city;
  final String? countryCode;
  final String? spotAccess;
  final List<String> spotFeatures;
  final Map<String, String> spotFacilities;
  final List<String> goodFor;

  bool get hasLocation => latitude != null && longitude != null;

  Set<SpotDraftGap> get gaps => {
    if (name == null) SpotDraftGap.name,
    if (!hasLocation) SpotDraftGap.location,
    if (photoPaths.isEmpty) SpotDraftGap.photo,
  };

  factory SpotDraft.fromMap(String id, Map<String, dynamic> data) {
    final fields = DraftFields(data);
    final facilities = data['spotFacilities'];
    return SpotDraft(
      id: id,
      name: fields.text('name'),
      description: fields.text('description'),
      latitude: fields.number('latitude'),
      longitude: fields.number('longitude'),
      address: fields.text('address'),
      city: fields.text('city'),
      countryCode: fields.text('countryCode'),
      spotAccess: fields.text('spotAccess'),
      spotFeatures: fields.strings('spotFeatures'),
      spotFacilities: {
        if (facilities is Map)
          for (final MapEntry(:key, :value) in facilities.entries)
            if (key is String && value is String) key: value,
      },
      goodFor: fields.strings('goodFor'),
      photoPaths: fields.strings('photoPaths'),
      createdByApiClientName: fields.text('createdByApiClientName'),
      updatedAt: fields.time('updatedAt'),
    );
  }

  @override
  Map<String, Object?> toEditableFields() => {
    'name': draftTextOrNull(name),
    'description': draftTextOrNull(description),
    'latitude': latitude,
    'longitude': longitude,
    'address': draftTextOrNull(address),
    'city': draftTextOrNull(city),
    'countryCode': draftTextOrNull(countryCode),
    'spotAccess': spotAccess,
    'spotFeatures': spotFeatures,
    'spotFacilities': spotFacilities,
    'goodFor': goodFor,
  };
}
