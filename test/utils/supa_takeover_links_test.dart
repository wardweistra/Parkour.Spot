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
      'https://supatakeover.co.uk/takeovers/ignite/challenges'
      '?utm_source=parkourspot&utm_medium=referral&utm_campaign=event-card'
      '&utm_content=event-abc',
    );
  });

  test('supaTakeoverUri adds /challenges once', () {
    for (final page in [
      'https://supatakeover.co.uk/takeovers/ignite/',
      'https://supatakeover.co.uk/takeovers/ignite/challenges',
    ]) {
      final uri = supaTakeoverUri(
        SupaTakeoverLink(id: '16', url: Uri.parse(page), challengeCount: 1),
      );
      expect(uri.path, '/takeovers/ignite/challenges');
    }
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

  group('supaTakeoverLinkFor', () {
    SupaTakeoverLink linkTo(String id) => SupaTakeoverLink(
      id: id,
      url: Uri.parse('https://supatakeover.co.uk/takeovers/t$id'),
      challengeCount: 10,
    );
    ParkourEvent event(
      String id, {
      SupaTakeoverLink? link,
      String? duplicateOf,
      bool hidden = false,
    }) => ParkourEvent(
      id: id,
      title: 'READIJAM 2026',
      startAt: DateTime.utc(2026, 8, 22),
      supaTakeover: link,
      duplicateOf: duplicateOf,
      hidden: hidden,
    );

    test('prefers the event\'s own link', () {
      final own = linkTo('1');
      expect(
        supaTakeoverLinkFor(
          event('native', link: own),
          duplicates: [
            event('import', link: linkTo('2'), duplicateOf: 'native'),
          ],
        ),
        same(own),
      );
    });

    test('takes the link of an import merged into a native event', () {
      final imported = linkTo('30');
      expect(
        supaTakeoverLinkFor(
          event('native'),
          duplicates: [
            event('ics', duplicateOf: 'native'),
            event('supa', link: imported, duplicateOf: 'native'),
          ],
        ),
        same(imported),
      );
    });

    test('skips hidden duplicates and ones of another event', () {
      expect(
        supaTakeoverLinkFor(
          event('native'),
          duplicates: [
            event('a', link: linkTo('1'), duplicateOf: 'native', hidden: true),
            event('b', link: linkTo('2'), duplicateOf: 'other'),
          ],
        ),
        isNull,
      );
    });

    test('picks the same link whatever order duplicates load in', () {
      final first = event('a', link: linkTo('1'), duplicateOf: 'native');
      final second = event('b', link: linkTo('2'), duplicateOf: 'native');
      for (final order in [
        [first, second],
        [second, first],
      ]) {
        expect(
          supaTakeoverLinkFor(event('native'), duplicates: order)?.id,
          '1',
        );
      }
    });

    test('hides a SUPA website on the original too', () {
      final native = ParkourEvent(
        id: 'native',
        title: 'READIJAM 2026',
        startAt: DateTime.utc(2026, 8, 22),
        websiteUrl: 'https://supatakeover.co.uk/takeovers/readijam-2026',
      );
      expect(showsEventWebsiteLink(native), isTrue);
      expect(
        showsEventWebsiteLink(native, supaTakeover: linkTo('30')),
        isFalse,
      );
    });
  });
}
