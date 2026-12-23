import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/event_draft.dart';

void main() {
  test('a draft with only a location needs a title and a date', () {
    final draft = EventDraft.fromMap('d1', {
      'kind': 'event',
      'latitude': 52,
      'longitude': 4.9,
    });
    expect(draft.gaps, {EventDraftGap.title, EventDraftGap.date});
    expect(draft.isPast(DateTime.utc(2030)), isFalse);
  });

  test('linked spots and lists count as a location', () {
    expect(
      const EventDraft(id: 'd', spotIds: ['s1']).gaps,
      isNot(contains(EventDraftGap.location)),
    );
    expect(
      const EventDraft(id: 'd', spotListIds: ['l1']).gaps,
      isNot(contains(EventDraftGap.location)),
    );
    expect(
      const EventDraft(id: 'd', addressQuery: 'Dam 1').gaps,
      contains(EventDraftGap.location),
    );
  });

  test('empty fields are marked for removal and the rest round-trips', () {
    final startAt = DateTime.utc(2027, 5, 30, 12);
    final fields = EventDraft(
      id: 'd1',
      title: '  ',
      description: ' Bring water ',
      startAt: startAt,
      timeZone: 'Europe/Amsterdam',
      spotIds: const ['s1'],
    ).toEditableFields();
    expect(fields['title'], isNull);
    expect(fields['description'], 'Bring water');
    expect(fields['startAt'], Timestamp.fromDate(startAt));

    final read = EventDraft.fromMap('d1', {
      for (final MapEntry(:key, :value) in fields.entries) key: ?value,
    });
    expect(read.title, isNull);
    expect(read.startAt, startAt);
    expect(read.spotIds, ['s1']);
  });

  test('an event is past once its end is', () {
    final draft = EventDraft(
      id: 'd',
      startAt: DateTime.utc(2027, 5, 29),
      endAt: DateTime.utc(2027, 5, 30),
    );
    expect(draft.isPast(DateTime.utc(2027, 5, 29, 12)), isFalse);
    expect(draft.isPast(DateTime.utc(2027, 5, 31)), isTrue);
  });
}
