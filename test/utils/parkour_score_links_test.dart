import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/parkour_event.dart';
import 'package:parkour_spot/utils/parkour_score_links.dart';

ParkourEvent _event({
  required DateTime startAt,
  DateTime? endAt,
  String? timeZone,
  List<String> ids = const ['ps1'],
}) => ParkourEvent(
  id: 'e1',
  title: 'Qualifier',
  startAt: startAt,
  endAt: endAt,
  timeZone: timeZone,
  parkourScoreEventIds: ids,
);

void main() {
  test('builds the event link from the ID, with UTM tags', () {
    const base =
        'https://parkourscore.com/api/v1/event-link?id=fcd6-87b'
        '&utm_source=parkourspot&utm_medium=referral&utm_campaign=event-card';
    expect(
      parkourScoreEventUri('fcd6-87b', eventId: 'e1').toString(),
      '$base&utm_content=event-e1',
    );
    expect(parkourScoreEventUri('fcd6-87b').toString(), base);
  });

  test('recognises ParkourScore URLs only', () {
    expect(isParkourScoreUrl('https://parkourscore.com/events/x'), isTrue);
    expect(isParkourScoreUrl(' https://www.ParkourScore.com/ '), isTrue);
    expect(isParkourScoreUrl('https://parkourscore.com.evil.test/'), isFalse);
    expect(
      isParkourScoreUrl('https://example.com/?u=parkourscore.com'),
      isFalse,
    );
    expect(isParkourScoreUrl(null), isFalse);
  });

  test('drops empty and repeated IDs', () {
    final event = _event(
      startAt: DateTime.utc(2027),
      ids: ['a', ' ', 'a', 'b'],
    );
    expect(parkourScoreIdsOf(event), ['a', 'b']);
  });

  test('hides only a ParkourScore website when the card shows', () {
    ParkourEvent withSite(String? url, List<String> ids) => ParkourEvent(
      id: 'e1',
      title: 'Qualifier',
      startAt: DateTime.utc(2027),
      websiteUrl: url,
      parkourScoreEventIds: ids,
    );
    const ps = 'https://parkourscore.com/api/v1/event-link?id=ps1';
    expect(showsEventWebsiteLink(withSite(ps, ['ps1'])), isFalse);
    expect(showsEventWebsiteLink(withSite(ps, [])), isTrue);
    expect(
      showsEventWebsiteLink(withSite('https://jam.test', ['ps1'])),
      isTrue,
    );
    expect(showsEventWebsiteLink(withSite(' ', [])), isFalse);
  });

  group('parkourScorePhase', () {
    final start = DateTime.utc(2027, 4, 11, 16); // 12:00 in New York
    final end = DateTime.utc(2027, 4, 11, 23);

    test('upcoming, live and finished with an end time', () {
      final event = _event(startAt: start, endAt: end);
      expect(
        parkourScorePhase(
          event,
          now: start.subtract(const Duration(minutes: 1)),
        ),
        ParkourScorePhase.upcoming,
      );
      expect(parkourScorePhase(event, now: start), ParkourScorePhase.live);
      expect(parkourScorePhase(event, now: end), ParkourScorePhase.live);
      expect(
        parkourScorePhase(event, now: end.add(const Duration(minutes: 1))),
        ParkourScorePhase.finished,
      );
    });

    test('open end lasts until the end of the start day in its time zone', () {
      final event = _event(startAt: start, timeZone: 'America/New_York');
      // 23:30 in New York is 03:30 UTC the next day.
      expect(
        parkourScorePhase(event, now: DateTime.utc(2027, 4, 12, 3, 30)),
        ParkourScorePhase.live,
      );
      expect(
        parkourScorePhase(event, now: DateTime.utc(2027, 4, 12, 4, 30)),
        ParkourScorePhase.finished,
      );
    });
  });
}
