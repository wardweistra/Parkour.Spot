import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/parkour_event.dart';
import 'package:parkour_spot/models/supa_takeover_link.dart';
import 'package:parkour_spot/utils/parkour_score_links.dart';
import 'package:parkour_spot/utils/supa_takeover_links.dart';

void main() {
  final link = SupaTakeoverLink(
    id: '16',
    url: Uri.parse('https://supatakeover.co.uk/takeovers/ignite'),
    challengeCount: 100,
  );

  group('SupaTakeoverLink.fromMap', () {
    test('reads what the sync writes', () {
      final read = SupaTakeoverLink.fromMap({
        'id': '16',
        'url': 'https://supatakeover.co.uk/takeovers/ignite',
        'challengeCount': 100,
      })!;
      expect(read.id, '16');
      expect(
        read.url.toString(),
        'https://supatakeover.co.uk/takeovers/ignite',
      );
      expect(read.challengeCount, 100);
    });

    test('treats a missing or bad count as 0', () {
      for (final count in [null, -1, 'many']) {
        expect(
          SupaTakeoverLink.fromMap({
            'id': 16,
            'url': 'https://supatakeover.co.uk/takeovers/ignite',
            'challengeCount': count,
          })!.challengeCount,
          0,
        );
      }
    });

    test('is null without an id or an http(s) page', () {
      expect(SupaTakeoverLink.fromMap(null), isNull);
      expect(SupaTakeoverLink.fromMap('x'), isNull);
      expect(
        SupaTakeoverLink.fromMap({'id': ' ', 'url': 'https://a.test'}),
        isNull,
      );
      expect(SupaTakeoverLink.fromMap({'id': '1', 'url': null}), isNull);
      expect(
        SupaTakeoverLink.fromMap({'id': '1', 'url': 'javascript:alert(1)'}),
        isNull,
      );
    });

    test('is read from Firestore-shaped event data', () {
      final event = ParkourEvent.fromMap({
        'title': 'Ignite',
        'startAt': '2026-06-13T13:00:00Z',
        'supaTakeover': {
          'id': '16',
          'url': 'https://supatakeover.co.uk/takeovers/ignite',
          'challengeCount': 100,
        },
      });
      expect(event.supaTakeover?.challengeCount, 100);
      expect(event.copyWith(title: 'x').supaTakeover, same(event.supaTakeover));
      expect(event.toFirestore().containsKey('supaTakeover'), isFalse);
    });
  });

  test('supaTakeoverUri adds the referral tags', () {
    expect(
      supaTakeoverUri(link, eventId: 'abc').toString(),
      'https://supatakeover.co.uk/takeovers/ignite'
      '?utm_source=parkourspot&utm_medium=referral&utm_campaign=event-card'
      '&utm_content=event-abc',
    );
  });

  test('isSupaTakeoverUrl', () {
    expect(isSupaTakeoverUrl('https://supatakeover.co.uk/takeovers/x'), isTrue);
    expect(isSupaTakeoverUrl('https://WWW.supatakeover.co.uk/'), isTrue);
    expect(isSupaTakeoverUrl('https://supatakeover.co.uk.evil.test/'), isFalse);
    expect(isSupaTakeoverUrl('ftp://supatakeover.co.uk/'), isFalse);
    expect(isSupaTakeoverUrl(null), isFalse);
  });

  test('the website link gives way to the SUPA Takeover card', () {
    ParkourEvent event(String site, {bool linked = true}) => ParkourEvent(
      title: 'Ignite',
      startAt: DateTime.utc(2026, 6, 13),
      websiteUrl: site,
      supaTakeover: linked ? link : null,
    );
    expect(showsEventWebsiteLink(event(link.url.toString())), isFalse);
    expect(
      showsEventWebsiteLink(event(link.url.toString(), linked: false)),
      isTrue,
    );
    expect(showsEventWebsiteLink(event('https://jam.test')), isTrue);
  });
}
