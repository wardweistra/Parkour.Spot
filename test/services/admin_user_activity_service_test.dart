import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/event_interest.dart';
import 'package:parkour_spot/models/parkour_event.dart';
import 'package:parkour_spot/services/admin_user_activity_service.dart';

AdminUserEventRsvp _rsvp(
  String id, {
  DateTime? start,
  DateTime? end,
  bool withEvent = true,
  DateTime? interestStart,
}) {
  return AdminUserEventRsvp(
    interest: EventInterest(
      eventId: id,
      userId: 'u1',
      status: EventInterestStatus.going,
      eventStartAt: interestStart,
    ),
    event: withEvent
        ? ParkourEvent(id: id, title: 'Event $id', startAt: start!, endAt: end)
        : null,
  );
}

void main() {
  group('AdminUserRsvps.partition', () {
    final now = DateTime.utc(2026, 12, 11, 12);

    test('splits on event end and sorts each side for reading', () {
      final rsvps = AdminUserRsvps.partition([
        _rsvp('past-old', start: DateTime.utc(2026, 1, 1)),
        _rsvp('soon', start: DateTime.utc(2026, 12, 20)),
        _rsvp('past-recent', start: DateTime.utc(2026, 11, 1)),
        _rsvp('later', start: DateTime.utc(2027, 2, 1)),
        // Started yesterday, ends tomorrow: still upcoming.
        _rsvp(
          'running',
          start: DateTime.utc(2026, 12, 10),
          end: DateTime.utc(2026, 12, 12),
        ),
      ], now);

      expect(rsvps.upcoming.map((r) => r.interest.eventId), [
        'running',
        'soon',
        'later',
      ]);
      expect(rsvps.past.map((r) => r.interest.eventId), [
        'past-recent',
        'past-old',
      ]);
      expect(rsvps.length, 5);
    });

    test('deleted events fall back to the stored start, or count as past', () {
      final rsvps = AdminUserRsvps.partition([
        _rsvp(
          'gone-future',
          withEvent: false,
          interestStart: DateTime.utc(2027, 1, 1),
        ),
        _rsvp('gone-unknown', withEvent: false),
      ], now);

      expect(rsvps.upcoming.single.interest.eventId, 'gone-future');
      expect(rsvps.past.single.interest.eventId, 'gone-unknown');
    });
  });

  test('AdminUserEvents.partition keeps running events upcoming', () {
    final now = DateTime.utc(2026, 12, 11, 12);
    ParkourEvent event(String id, DateTime start, [DateTime? end]) =>
        ParkourEvent(id: id, title: id, startAt: start, endAt: end);

    final events = AdminUserEvents.partition([
      event('old', DateTime.utc(2025, 5, 1)),
      event('next-year', DateTime.utc(2027, 3, 1)),
      event(
        'running',
        DateTime.utc(2026, 12, 11, 9),
        DateTime.utc(2026, 12, 11, 18),
      ),
      event('last-month', DateTime.utc(2026, 11, 2)),
    ], now);

    expect(events.upcoming.map((e) => e.id), ['running', 'next-year']);
    expect(events.past.map((e) => e.id), ['last-month', 'old']);
  });

  test('admin user page queries have composite indexes', () {
    final json =
        jsonDecode(File('firestore.indexes.json').readAsStringSync())
            as Map<String, dynamic>;
    final indexes = (json['indexes'] as List).cast<Map<String, dynamic>>();

    bool has(String collection, List<List<String>> fields) {
      return indexes.any((index) {
        if (index['collectionGroup'] != collection) return false;
        final actual = (index['fields'] as List)
            .cast<Map<String, dynamic>>()
            .map((f) => [f['fieldPath'] as String, f['order'] as String])
            .toList();
        if (actual.length != fields.length) return false;
        for (var i = 0; i < fields.length; i++) {
          if (actual[i][0] != fields[i][0] || actual[i][1] != fields[i][1]) {
            return false;
          }
        }
        return true;
      });
    }

    expect(
      has('spotCheckIns', [
        ['userId', 'ASCENDING'],
        ['isPrivate', 'ASCENDING'],
        ['checkedInAt', 'DESCENDING'],
      ]),
      isTrue,
    );
    expect(
      has('spotTrainingPlans', [
        ['userId', 'ASCENDING'],
        ['isPrivate', 'ASCENDING'],
        ['plannedEndAt', 'ASCENDING'],
      ]),
      isTrue,
    );
  });
}
