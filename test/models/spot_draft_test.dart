import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/draft.dart';
import 'package:parkour_spot/models/event_draft.dart';
import 'package:parkour_spot/models/spot_draft.dart';

void main() {
  test('a draft with only a location needs a name and a photo', () {
    final draft = SpotDraft.fromMap('d1', {'latitude': 52, 'longitude': 4.9});
    expect(draft.gaps, {SpotDraftGap.name, SpotDraftGap.photo});
  });

  test('empty fields are marked for removal and the rest round-trips', () {
    final fields = const SpotDraft(
      id: 'd1',
      name: ' ',
      description: ' Dry in rain ',
      spotAccess: 'public',
      spotFeatures: ['rocks'],
      spotFacilities: {'lighting': 'yes'},
      goodFor: ['vaults'],
    ).toEditableFields();
    expect(fields['name'], isNull);
    final read = SpotDraft.fromMap('d1', {
      for (final MapEntry(:key, :value) in fields.entries) key: ?value,
    });
    expect(read.description, 'Dry in rain');
    expect(read.spotAccess, 'public');
    expect(read.spotFeatures, ['rocks']);
    expect(read.spotFacilities, {'lighting': 'yes'});
    expect(read.goodFor, ['vaults']);
  });

  test('stored drafts are read by kind; unknown kinds are skipped', () {
    expect(Draft.fromMap('a', {'kind': 'spot'}), isA<SpotDraft>());
    expect(Draft.fromMap('a', {'kind': 'event'}), isA<EventDraft>());
    expect(Draft.fromMap('a', {'kind': 'list'}), isNull);
  });
}
