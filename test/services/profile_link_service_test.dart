import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/services/profile_link_service.dart';

void main() {
  late List<List<String>> lookups;
  late Map<String, PublicProfileSummary> profiles;
  late DateTime now;
  Object? failWith;

  ProfileLinkService service({String? me}) => ProfileLinkService(
    currentUserId: () => me,
    now: () => now,
    lookup: (ids) async {
      lookups.add(ids);
      if (failWith != null) throw failWith!;
      return {
        for (final id in ids)
          if (profiles.containsKey(id)) id: profiles[id]!,
      };
    },
  );

  setUp(() {
    lookups = [];
    failWith = null;
    now = DateTime(2026, 12, 11, 12);
    profiles = {
      'public': PublicProfileSummary.fromData({'displayName': 'Ann'}),
      'private': PublicProfileSummary.fromData({
        'displayName': 'Bob',
        'username': 'bob',
        'isPublicProfile': false,
      }),
    };
  });

  test('opens public profiles only, after looking them up', () async {
    final links = service();
    expect(links.canOpen('public'), isFalse, reason: 'not looked up yet');
    expect(links.summaryFor('public'), isNull);

    await links.prefetch(['public', 'private', 'deleted']);

    expect(links.canOpen('public'), isTrue);
    expect(links.canOpen('private'), isFalse);
    expect(links.canOpen('deleted'), isFalse);
    expect(links.summaryFor('private')?.name, 'Bob');
    expect(links.summaryFor('deleted'), PublicProfileSummary.missing);
  });

  test('your own profile opens even when private', () {
    final links = service(me: 'private');
    expect(links.canOpen('private'), isTrue);
  });

  test('guest placeholders and empty IDs are never looked up', () async {
    final links = service();
    expect(links.canOpen('__anonymous__'), isFalse);
    expect(links.summaryFor('__anonymous__'), PublicProfileSummary.missing);
    expect(links.canOpen(''), isFalse);
    expect(links.canOpen(null), isFalse);
    await links.prefetch(['__anonymous__', ' ', null]);
    expect(lookups, isEmpty);
  });

  test('IDs asked for in one frame share lookups of at most 30', () async {
    final links = service();
    var notified = 0;
    links.addListener(() => notified++);
    final ids = [for (var i = 0; i < 31; i++) 'u$i'];
    for (final id in ids) {
      links.canOpen(id);
      links.canOpen(id);
    }
    await pumpEventQueue();

    expect(lookups.map((l) => l.length), [30, 1]);
    expect(notified, 1);

    links.canOpen('u0');
    await pumpEventQueue();
    expect(lookups, hasLength(2), reason: 'cached');
  });

  test('looks profiles up again once the cache is stale', () async {
    final links = service();
    await links.prefetch(['public']);
    expect(links.canOpen('public'), isTrue);

    profiles['public'] = PublicProfileSummary.fromData({
      'displayName': 'Ann',
      'isPublicProfile': false,
    });
    now = now.add(links.maxAge);
    expect(
      links.canOpen('public'),
      isTrue,
      reason: 'old answer until reloaded',
    );
    await pumpEventQueue();
    expect(links.canOpen('public'), isFalse);
  });

  test('a failed lookup shows names unlinked and retries later', () async {
    final links = service();
    failWith = Exception('offline');
    await links.prefetch(['public']);
    expect(links.summaryFor('public'), PublicProfileSummary.missing);
    expect(lookups, hasLength(1));

    failWith = null;
    await pumpEventQueue();
    expect(lookups, hasLength(1), reason: 'no retry on every build');

    now = now.add(const Duration(minutes: 1));
    links.canOpen('public');
    await pumpEventQueue();
    expect(links.canOpen('public'), isTrue);
  });
}
