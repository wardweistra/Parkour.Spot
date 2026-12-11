import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/models/community_activity.dart';
import 'package:parkour_spot/models/event_map_pin.dart';
import 'package:parkour_spot/widgets/community_activity_stream.dart';
import 'package:parkour_spot/widgets/country_flag_badge.dart';

final DateTime _now = DateTime.utc(2026, 11, 1, 12);

CommunityActivityItem _item(
  String id,
  CommunityActivityKind kind, {
  required DateTime occurredAt,
  DateTime? startAt,
  DateTime? endAt,
  String actor = 'Alex',
  String? actorUserId = 'u1',
  int? photoCount,
  double? rating,
  String? countryCode,
}) {
  return CommunityActivityItem(
    id: id,
    kind: kind,
    latitude: 52.37,
    longitude: 4.9,
    occurredAt: occurredAt,
    startAt: startAt,
    endAt: endAt,
    spotId: 'spot-$id',
    spotName: 'Spot $id',
    city: 'Amsterdam',
    countryCode: countryCode,
    actorUserId: actorUserId,
    actorDisplayName: actor,
    photoCount: photoCount,
    rating: rating,
  );
}

CommunityEventItem _event(
  String id,
  DateTime startAt, {
  int going = 0,
  int interested = 0,
  bool isPast = false,
  DateTime? endAt,
  String? city,
  String? countryCode,
}) {
  final resolvedEnd = endAt ?? startAt.add(const Duration(hours: 3));
  return CommunityEventItem(
    pin: EventMapPin(
      id: 'pin-$id',
      eventId: id,
      kind: EventMapPinKind.venue,
      latitude: 52.37,
      longitude: 4.9,
      title: 'Jam $id',
      startAt: startAt,
      endAt: resolvedEnd,
      city: city,
      countryCode: countryCode,
    ),
    goingCount: going,
    interestedCount: interested,
    isPast: isPast,
  );
}

Future<void> _pump(
  WidgetTester tester,
  CommunityActivityFeed feed, {
  ValueChanged<CommunityActivityItem>? onOpenSpot,
  ValueChanged<EventMapPin>? onOpenEvent,
  ValueChanged<CommunityActivityItem>? onLocateSpot,
  ValueChanged<EventMapPin>? onLocateEvent,
  ValueChanged<String>? onOpenActor,
  bool Function(String userId)? canOpenActor,
  VoidCallback? onLoadMorePast,
  VoidCallback? onLoadMoreUpcoming,
  VoidCallback? onAddEvent,
  bool loadingMorePast = false,
  bool loadingMoreUpcoming = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: CommunityActivityStream(
          feed: feed,
          now: _now,
          onOpenSpot: onOpenSpot ?? (_) {},
          onOpenEvent: onOpenEvent ?? (_) {},
          onLocateSpot: onLocateSpot,
          onLocateEvent: onLocateEvent,
          onOpenActor: onOpenActor,
          canOpenActor: canOpenActor,
          onLoadMorePast: onLoadMorePast,
          onLoadMoreUpcoming: onLoadMoreUpcoming,
          onAddEvent: onAddEvent,
          loadingMorePast: loadingMorePast,
          loadingMoreUpcoming: loadingMoreUpcoming,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double _topOf(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder).dy;

/// Scroll toward older past until [target] is built (Show earlier lives above
/// the centered "now" open position).
Future<void> _scrollTowardPastUntilVisible(
  WidgetTester tester,
  Finder target,
) async {
  final scrollable = find.byType(CustomScrollView);
  for (var i = 0; i < 24 && target.evaluate().isEmpty; i++) {
    await tester.drag(scrollable, const Offset(0, 500));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('uses a country flag in the place slot when a code is known', (
    tester,
  ) async {
    final feed = CommunityActivityFeed(
      past: [
        _item(
          'checkin',
          CommunityActivityKind.spotCheckIn,
          occurredAt: _now.subtract(const Duration(minutes: 20)),
          countryCode: 'NL',
        ),
      ],
      events: [
        _event(
          'jam',
          _now.add(const Duration(days: 2)),
          city: 'Rotterdam',
          countryCode: 'NL',
        ),
      ],
    );
    await _pump(tester, feed);

    expect(find.byType(CountryFlagBadge), findsNWidgets(2));
    expect(find.byIcon(Icons.place_outlined), findsNothing);
    expect(find.text('Spot checkin · Amsterdam'), findsOneWidget);
    expect(find.text('Rotterdam'), findsOneWidget);
  });

  testWidgets('keeps the place pin when an activity has no country', (
    tester,
  ) async {
    final feed = CommunityActivityFeed(
      past: [
        _item(
          'checkin',
          CommunityActivityKind.spotCheckIn,
          occurredAt: _now.subtract(const Duration(minutes: 20)),
        ),
      ],
      events: [
        _event('jam', _now.add(const Duration(days: 2)), city: 'Rotterdam'),
      ],
    );
    await _pump(tester, feed);

    expect(find.byType(CountryFlagBadge), findsNothing);
    expect(find.byIcon(Icons.place_outlined), findsNWidgets(2));
  });

  testWidgets('shows add-event suggestion when upcoming is empty', (
    tester,
  ) async {
    var tapped = false;
    final feed = CommunityActivityFeed(
      past: [
        _item(
          'checkin',
          CommunityActivityKind.spotCheckIn,
          occurredAt: _now.subtract(const Duration(minutes: 5)),
          endAt: _now.add(const Duration(hours: 1)),
          actor: 'Zoë',
        ),
      ],
    );
    await _pump(tester, feed, onAddEvent: () => tapped = true);
    expect(
      find.textContaining('Missing an event you expected'),
      findsOneWidget,
    );
    expect(find.text('Add new event'), findsOneWidget);
    await tester.tap(find.text('Add new event'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('shows add-event suggestion after upcoming items', (
    tester,
  ) async {
    final feed = CommunityActivityFeed(
      upcoming: [
        _item(
          'plan',
          CommunityActivityKind.spotTrainingPlan,
          occurredAt: _now,
          startAt: _now.add(const Duration(hours: 2)),
          endAt: _now.add(const Duration(hours: 4)),
          actor: 'Alex',
        ),
      ],
    );
    await _pump(tester, feed, onAddEvent: () {});
    expect(
      find.textContaining('Missing an event you expected'),
      findsOneWidget,
    );
    expect(find.text('Add new event'), findsOneWidget);
  });

  testWidgets('hides add-event suggestion while more upcoming can expand', (
    tester,
  ) async {
    await _pump(
      tester,
      CommunityActivityFeed(
        events: [_event('soon', _now.add(const Duration(hours: 2)))],
        upcomingPlanTotal: 2,
        eventTotal: 3,
        hasMoreUpcoming: true,
      ),
      onLoadMoreUpcoming: () {},
      onAddEvent: () {},
    );

    expect(find.text('Show 4 more upcoming'), findsOneWidget);
    expect(find.textContaining('Missing an event you expected'), findsNothing);
    expect(find.text('Add new event'), findsNothing);
  });

  testWidgets(
    'hides add-event suggestion when the upcoming page is empty but more can expand',
    (tester) async {
      await _pump(
        tester,
        CommunityActivityFeed(
          past: [
            _item(
              'checkin',
              CommunityActivityKind.spotCheckIn,
              occurredAt: _now.subtract(const Duration(minutes: 5)),
              actor: 'Zoë',
            ),
          ],
          upcomingPlanTotal: 3,
          hasMoreUpcoming: true,
        ),
        onLoadMoreUpcoming: () {},
        onAddEvent: () {},
      );

      expect(find.text('Show 3 more upcoming'), findsOneWidget);
      expect(
        find.textContaining('Missing an event you expected'),
        findsNothing,
      );
    },
  );

  testWidgets('renders past → now → upcoming with the expected copy', (
    tester,
  ) async {
    final feed = CommunityActivityFeed(
      past: [
        _item(
          'checkin',
          CommunityActivityKind.spotCheckIn,
          occurredAt: _now.subtract(const Duration(minutes: 5)),
          endAt: _now.add(const Duration(hours: 1)),
          actor: 'Zoë',
        ),
        _item(
          'photo',
          CommunityActivityKind.spotPhotoAdded,
          occurredAt: _now.subtract(const Duration(hours: 2)),
          actor: 'Yara',
          photoCount: 2,
        ),
        _item(
          'rated',
          CommunityActivityKind.spotRated,
          occurredAt: _now.subtract(const Duration(hours: 6)),
          actor: 'Sam',
          rating: 4,
        ),
        _item(
          'spot',
          CommunityActivityKind.spotAdded,
          occurredAt: _now.subtract(const Duration(days: 1)),
          actor: 'Xavi',
        ),
      ],
      upcoming: [
        _item(
          'plan',
          CommunityActivityKind.spotTrainingPlan,
          occurredAt: _now,
          startAt: _now.add(const Duration(hours: 3)),
          endAt: _now.add(const Duration(hours: 5)),
          actor: 'Ana',
        ),
      ],
      events: [_event('e1', _now.add(const Duration(days: 2)), going: 3)],
    );

    await _pump(tester, feed);

    expect(find.text('now'), findsOneWidget);
    expect(find.byType(CommunityNowDivider), findsOneWidget);

    final spotAdded = find.textContaining('has added this new spot');
    final photoAdded = find.textContaining('2 new photos');
    final rated = find.textContaining('rated this spot');
    final checkedIn = find.textContaining('has checked in to this spot');
    final planning = find.textContaining('is planning a session at this spot');
    final eventUpcoming = find.text('This event is coming up');

    // Oldest past may sit above the initial viewport (stream opens on "now").
    await _scrollTowardPastUntilVisible(tester, spotAdded);

    expect(spotAdded, findsOneWidget);
    expect(photoAdded, findsOneWidget);
    expect(rated, findsOneWidget);
    expect(checkedIn, findsOneWidget);
    expect(planning, findsOneWidget);
    expect(find.text('in 3 hours'), findsOneWidget);
    expect(eventUpcoming, findsOneWidget);
    expect(find.text('3 people are going'), findsOneWidget);
    expect(find.textContaining('Here until'), findsOneWidget);

    // Timeline: oldest past at the top, newest just above "now", then plans
    // and events soonest first.
    final nowTop = _topOf(tester, find.byType(CommunityNowDivider));
    expect(_topOf(tester, spotAdded), lessThan(_topOf(tester, rated)));
    expect(_topOf(tester, rated), lessThan(_topOf(tester, photoAdded)));
    expect(_topOf(tester, photoAdded), lessThan(_topOf(tester, checkedIn)));
    expect(_topOf(tester, checkedIn), lessThan(nowTop));
    expect(nowTop, lessThan(_topOf(tester, planning)));
    expect(_topOf(tester, planning), lessThan(_topOf(tester, eventUpcoming)));

    // No server paging affordance when the feed says there is nothing more.
    expect(find.textContaining('earlier activity'), findsNothing);
    expect(find.text('Show more upcoming'), findsNothing);
  });

  testWidgets('shows load-more past when hasMorePast and calls the callback', (
    tester,
  ) async {
    var loadMorePastCalls = 0;
    final past = List.generate(
      3,
      (i) => _item(
        'c$i',
        CommunityActivityKind.spotCheckIn,
        occurredAt: _now.subtract(Duration(hours: i + 1)),
        actor: 'Person$i',
      ),
    );
    await _pump(
      tester,
      CommunityActivityFeed(past: past, pastTotal: 7, hasMorePast: true),
      onLoadMorePast: () => loadMorePastCalls++,
    );

    final showEarlier = find.text('Show 4 earlier activities');
    await _scrollTowardPastUntilVisible(tester, showEarlier);
    expect(showEarlier, findsOneWidget);
    expect(find.textContaining('Person0 '), findsOneWidget);
    expect(find.textContaining('Person2 '), findsOneWidget);

    await tester.tap(showEarlier);
    await tester.pump();
    expect(loadMorePastCalls, 1);
  });

  testWidgets('keeps the viewport on existing past cards after Show earlier', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final initialPast = List.generate(
      4,
      (i) => _item(
        'keep$i',
        CommunityActivityKind.spotCheckIn,
        occurredAt: _now.subtract(Duration(hours: i + 1)),
        actor: 'Keep$i',
      ),
    );
    var feed = CommunityActivityFeed(
      past: initialPast,
      pastTotal: 12,
      hasMorePast: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return CommunityActivityStream(
                feed: feed,
                now: _now,
                onOpenSpot: (_) {},
                onOpenEvent: (_) {},
                onLoadMorePast: () {
                  setState(() {
                    final older = List.generate(
                      3,
                      (i) => _item(
                        'older$i',
                        CommunityActivityKind.spotCheckIn,
                        // Older than the initial page so they prepend above.
                        occurredAt: _now.subtract(Duration(hours: 10 + i)),
                        actor: 'Older$i',
                      ),
                    );
                    feed = CommunityActivityFeed(
                      past: [...older, ...initialPast],
                      pastTotal: 12,
                      hasMorePast: true,
                    );
                  });
                },
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final showEarlier = find.text('Show 8 earlier activities');
    await _scrollTowardPastUntilVisible(tester, showEarlier);

    final keepFinder = find.textContaining('Keep0 ');
    expect(keepFinder, findsOneWidget);
    final beforeTop = _topOf(tester, keepFinder);
    expect(showEarlier, findsOneWidget);

    await tester.tap(showEarlier);
    await tester.pumpAndSettle();

    // Prepended rows grow above the viewport (center-keyed scroll), so they
    // and the updated Show earlier control may not be built; visible cards
    // must stay put.
    expect(keepFinder, findsOneWidget);
    expect(feed.loadedPastCount, 7);
    expect(
      _topOf(tester, keepFinder),
      closeTo(beforeTop, 1),
      reason: 'Show earlier should pin existing cards, not drift them down',
    );

    // Multi-frame anchor correction must keep the pin across later pumps
    // (image / extent settling), not only the first post-insert frame.
    for (var i = 0; i < 8; i++) {
      await tester.pump();
    }
    expect(
      _topOf(tester, keepFinder),
      closeTo(beforeTop, 1),
      reason: 'viewport must stay pinned across settling frames',
    );
  });

  testWidgets('does not show jump-to-now when now is already visible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pump(
      tester,
      CommunityActivityFeed(
        past: [
          _item(
            'past',
            CommunityActivityKind.spotCheckIn,
            occurredAt: _now.subtract(const Duration(hours: 1)),
            actor: 'Past',
          ),
        ],
        upcoming: [
          _item(
            'up',
            CommunityActivityKind.spotTrainingPlan,
            occurredAt: _now,
            startAt: _now.add(const Duration(hours: 2)),
            endAt: _now.add(const Duration(hours: 3)),
            actor: 'Up',
          ),
        ],
      ),
    );

    expect(find.byType(CommunityNowDivider), findsOneWidget);
    expect(find.byKey(CommunityActivityStream.jumpToNowKey), findsNothing);
  });

  testWidgets('re-centers now when the feed is replaced after a map reload', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    CommunityActivityFeed feedFor(String prefix) {
      return CommunityActivityFeed(
        past: List.generate(
          10,
          (i) => _item(
            '$prefix-past$i',
            CommunityActivityKind.spotCheckIn,
            occurredAt: _now.subtract(Duration(hours: i + 1)),
            actor: 'Past$i',
          ),
        ),
        upcoming: List.generate(
          10,
          (i) => _item(
            '$prefix-up$i',
            CommunityActivityKind.spotTrainingPlan,
            occurredAt: _now,
            startAt: _now.add(Duration(hours: i + 1)),
            endAt: _now.add(Duration(hours: i + 2)),
            actor: 'Up$i',
          ),
        ),
      );
    }

    Future<void> pumpFeed(CommunityActivityFeed feed) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CommunityActivityStream(
              feed: feed,
              now: _now,
              onOpenSpot: (_) {},
              onOpenEvent: (_) {},
            ),
          ),
        ),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump();
      }
    }

    await pumpFeed(feedFor('a'));

    // Scroll into upcoming so "now" leaves the top of the panel.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1800));
    await tester.pumpAndSettle();

    await pumpFeed(feedFor('b'));
    await tester.pump(const Duration(milliseconds: 450));

    final nowBox =
        tester.renderObject(find.byType(CommunityNowDivider)) as RenderBox;
    final scrollBox = tester.renderObject(find.byType(Scrollable)) as RenderBox;
    expect(
      nowBox.localToGlobal(Offset(0, nowBox.size.height / 2)).dy,
      closeTo(
        scrollBox.localToGlobal(Offset(0, scrollBox.size.height / 2)).dy,
        scrollBox.size.height * 0.2,
      ),
      reason: 'map reload should place now mid-panel again',
    );
  });

  testWidgets('keeps now mid-panel when the viewport grows after open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final past = List.generate(
      12,
      (i) => _item(
        'past$i',
        CommunityActivityKind.spotCheckIn,
        occurredAt: _now.subtract(Duration(hours: i + 1)),
        actor: 'Past$i',
      ),
    );
    final upcoming = List.generate(
      12,
      (i) => _item(
        'up$i',
        CommunityActivityKind.spotTrainingPlan,
        occurredAt: _now,
        startAt: _now.add(Duration(hours: i + 1)),
        endAt: _now.add(Duration(hours: i + 2)),
        actor: 'Up$i',
      ),
    );
    final feed = CommunityActivityFeed(past: past, upcoming: upcoming);

    Future<void> pumpAtHeight(double height) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              height: height,
              child: CommunityActivityStream(
                feed: feed,
                now: _now,
                onOpenSpot: (_) {},
                onOpenEvent: (_) {},
              ),
            ),
          ),
        ),
      );
      // Flush center-on-now frames (sheet-open style growth).
      for (var i = 0; i < 8; i++) {
        await tester.pump();
      }
    }

    // Short first frame (collapsed / mid-open sheet), then expand.
    await pumpAtHeight(220);
    await pumpAtHeight(560);
    // Release timer (400ms) does a final mid-panel refine.
    await tester.pump(const Duration(milliseconds: 450));

    final nowBox =
        tester.renderObject(find.byType(CommunityNowDivider)) as RenderBox;
    final scrollBox = tester.renderObject(find.byType(Scrollable)) as RenderBox;
    final nowCenterY = nowBox
        .localToGlobal(Offset(0, nowBox.size.height / 2))
        .dy;
    final viewCenterY = scrollBox
        .localToGlobal(Offset(0, scrollBox.size.height / 2))
        .dy;
    expect(
      nowCenterY,
      closeTo(viewCenterY, scrollBox.size.height * 0.2),
      reason: 'after sheet expand, now should stay near mid-panel',
    );
  });

  testWidgets('shows a jump-to-now pill when now is scrolled offscreen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final past = List.generate(
      12,
      (i) => _item(
        'past$i',
        CommunityActivityKind.spotCheckIn,
        occurredAt: _now.subtract(Duration(hours: i + 1)),
        actor: 'Past$i',
      ),
    );
    final upcoming = List.generate(
      12,
      (i) => _item(
        'up$i',
        CommunityActivityKind.spotTrainingPlan,
        occurredAt: _now,
        startAt: _now.add(Duration(hours: i + 1)),
        endAt: _now.add(Duration(hours: i + 2)),
        actor: 'Up$i',
      ),
    );

    await _pump(tester, CommunityActivityFeed(past: past, upcoming: upcoming));
    // Flush initial center-on-now + visibility settle.
    for (var i = 0; i < 10; i++) {
      await tester.pump();
    }

    final jumpFinder = find.byKey(CommunityActivityStream.jumpToNowKey);
    // Opens with "now" mid-panel, so the jump control stays hidden.
    expect(jumpFinder, findsNothing);
    expect(find.byType(CommunityNowDivider), findsOneWidget);

    final scrollable = find.byType(CustomScrollView);
    final nowBox =
        tester.renderObject(find.byType(CommunityNowDivider)) as RenderBox;
    final scrollBox = tester.renderObject(find.byType(Scrollable)) as RenderBox;
    final nowCenterY = nowBox
        .localToGlobal(Offset(0, nowBox.size.height / 2))
        .dy;
    final viewCenterY = scrollBox
        .localToGlobal(Offset(0, scrollBox.size.height / 2))
        .dy;
    expect(
      nowCenterY,
      closeTo(viewCenterY, scrollBox.size.height * 0.2),
      reason: 'initial open should place now near mid-panel',
    );

    // Scroll deep into past so "now" leaves below the viewport.
    await tester.drag(scrollable, const Offset(0, 2400));
    await tester.pumpAndSettle();

    expect(jumpFinder, findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);

    await tester.tap(jumpFinder);
    await tester.pumpAndSettle();

    expect(jumpFinder, findsNothing);
    final recenteredNow =
        tester.renderObject(find.byType(CommunityNowDivider)) as RenderBox;
    final recenteredScroll =
        tester.renderObject(find.byType(Scrollable)) as RenderBox;
    expect(
      recenteredNow.localToGlobal(Offset(0, recenteredNow.size.height / 2)).dy,
      closeTo(
        recenteredScroll
            .localToGlobal(Offset(0, recenteredScroll.size.height / 2))
            .dy,
        recenteredScroll.size.height * 0.2,
      ),
      reason: 'jump-to-now should re-center the divider',
    );

    // Scroll deep into upcoming so "now" leaves above the viewport.
    await tester.drag(scrollable, const Offset(0, -2400));
    await tester.pumpAndSettle();

    expect(jumpFinder, findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_up), findsOneWidget);

    await tester.tap(jumpFinder);
    await tester.pumpAndSettle();
    expect(jumpFinder, findsNothing);
  });

  testWidgets('shows load-more upcoming when hasMoreUpcoming', (tester) async {
    var loadMoreUpcomingCalls = 0;
    await _pump(
      tester,
      CommunityActivityFeed(
        events: [_event('soon', _now.add(const Duration(hours: 2)))],
        upcomingPlanTotal: 2,
        eventTotal: 3,
        hasMoreUpcoming: true,
      ),
      onLoadMoreUpcoming: () => loadMoreUpcomingCalls++,
    );

    // upcomingTotal 5 − 1 loaded event = 4 remaining.
    expect(find.text('Show 4 more upcoming'), findsOneWidget);
    await tester.tap(find.text('Show 4 more upcoming'));
    await tester.pump();
    expect(loadMoreUpcomingCalls, 1);
  });

  testWidgets('uses generic upcoming label when remaining count is unknown', (
    tester,
  ) async {
    await _pump(
      tester,
      const CommunityActivityFeed(hasMoreUpcoming: true),
      onLoadMoreUpcoming: () {},
    );
    expect(find.text('Show more upcoming'), findsOneWidget);
  });

  testWidgets('hides load-more buttons when paging flags are false', (
    tester,
  ) async {
    final past = List.generate(
      5,
      (i) => _item(
        'c$i',
        CommunityActivityKind.spotCheckIn,
        occurredAt: _now.subtract(Duration(hours: i + 1)),
        actor: 'Person$i',
      ),
    );
    await _pump(
      tester,
      CommunityActivityFeed(past: past, pastTotal: 5),
      onLoadMorePast: () {},
      onLoadMoreUpcoming: () {},
    );

    expect(find.textContaining('earlier activity'), findsNothing);
    expect(find.text('Show more upcoming'), findsNothing);
    // Oldest loaded past row is above the centered "now"; scroll to confirm.
    final oldest = find.textContaining('Person4 ');
    await _scrollTowardPastUntilVisible(tester, oldest);
    expect(oldest, findsOneWidget);
  });

  testWidgets('shows 90-day history limit when past paging is exhausted', (
    tester,
  ) async {
    await _pump(
      tester,
      CommunityActivityFeed(
        past: [
          _item(
            'c0',
            CommunityActivityKind.spotCheckIn,
            occurredAt: _now.subtract(const Duration(hours: 1)),
            actor: 'Alex',
          ),
        ],
        pastTotal: 1,
        hasMorePast: false,
      ),
    );

    expect(
      find.text('Only activity from the last 90 days is shown'),
      findsOneWidget,
    );
  });

  testWidgets('hides 90-day limit while more past pages remain', (
    tester,
  ) async {
    await _pump(
      tester,
      CommunityActivityFeed(
        past: [
          _item(
            'c0',
            CommunityActivityKind.spotCheckIn,
            occurredAt: _now.subtract(const Duration(hours: 1)),
            actor: 'Alex',
          ),
        ],
        pastTotal: 5,
        hasMorePast: true,
      ),
      onLoadMorePast: () {},
    );

    expect(
      find.text('Only activity from the last 90 days is shown'),
      findsNothing,
    );
  });

  testWidgets('orders plans and events together by start time', (tester) async {
    final feed = CommunityActivityFeed(
      upcoming: [
        _item(
          'plan',
          CommunityActivityKind.spotTrainingPlan,
          occurredAt: _now,
          startAt: _now.add(const Duration(days: 3)),
          endAt: _now.add(const Duration(days: 3, hours: 2)),
          actor: 'Ana',
        ),
      ],
      events: [
        _event('soon', _now.add(const Duration(hours: 2))),
        _event('later', _now.add(const Duration(days: 10))),
      ],
    );
    await _pump(tester, feed);

    expect(find.text('in 3 days'), findsOneWidget);
    expect(find.text('in 2 hours'), findsOneWidget);
    expect(find.text('in 1 week'), findsOneWidget);

    final soon = find.text('Jam soon');
    final later = find.text('Jam later');
    final plan = find.textContaining('is planning a session');
    expect(_topOf(tester, soon), lessThan(_topOf(tester, plan)));
    expect(_topOf(tester, plan), lessThan(_topOf(tester, later)));
  });

  testWidgets('event in progress is labelled as happening now', (tester) async {
    await _pump(
      tester,
      CommunityActivityFeed(
        events: [_event('live', _now.subtract(const Duration(hours: 1)))],
      ),
    );
    expect(find.text('This event is happening now'), findsOneWidget);
    expect(find.text('No one has marked they are going yet'), findsNothing);
  });

  testWidgets('hides zero Going and Interested RSVP counts on events', (
    tester,
  ) async {
    await _pump(
      tester,
      CommunityActivityFeed(
        events: [
          _event('soon', _now.add(const Duration(days: 1)), interested: 1),
        ],
        pastEvents: [
          _event(
            'ended',
            _now.subtract(const Duration(days: 2)),
            endAt: _now
                .subtract(const Duration(days: 2))
                .add(const Duration(hours: 3)),
            going: 0,
            interested: 0,
            isPast: true,
          ),
        ],
      ),
    );

    expect(find.text('1 interested'), findsOneWidget);
    expect(find.text('No one has marked they are going yet'), findsNothing);
    expect(find.text('No one marked they attended'), findsNothing);
  });

  testWidgets('past events sit above now with past-tense RSVP copy', (
    tester,
  ) async {
    final feed = CommunityActivityFeed(
      past: [
        _item(
          'checkin',
          CommunityActivityKind.spotCheckIn,
          occurredAt: _now.subtract(const Duration(hours: 1)),
          actor: 'Zoë',
        ),
      ],
      pastEvents: [
        _event(
          'ended',
          _now.subtract(const Duration(days: 2)),
          endAt: _now
              .subtract(const Duration(days: 2))
              .add(const Duration(hours: 3)),
          going: 4,
          interested: 2,
          isPast: true,
        ),
      ],
      events: [_event('soon', _now.add(const Duration(days: 1)), going: 1)],
    );
    await _pump(tester, feed);

    final pastEvent = find.text('This event has ended');
    final upcomingEvent = find.text('This event is coming up');
    final nowDivider = find.byType(CommunityNowDivider);

    expect(pastEvent, findsOneWidget);
    expect(upcomingEvent, findsOneWidget);
    expect(find.text('4 people attended'), findsOneWidget);
    expect(find.text('2 were interested'), findsOneWidget);
    expect(find.text('1 person is going'), findsOneWidget);
    expect(find.text('2 days ago'), findsOneWidget);
    expect(find.text('tomorrow'), findsOneWidget);

    final nowTop = _topOf(tester, nowDivider);
    expect(_topOf(tester, pastEvent), lessThan(nowTop));
    expect(nowTop, lessThan(_topOf(tester, upcomingEvent)));
  });

  testWidgets('past events are included in remaining earlier count', (
    tester,
  ) async {
    final past = List.generate(
      2,
      (i) => _item(
        'c$i',
        CommunityActivityKind.spotCheckIn,
        occurredAt: _now.subtract(Duration(hours: i + 1)),
        actor: 'Person$i',
      ),
    );
    final pastEvents = List.generate(
      2,
      (i) => _event('pe$i', _now.subtract(Duration(days: i + 1)), isPast: true),
    );
    await _pump(
      tester,
      CommunityActivityFeed(
        past: past,
        pastEvents: pastEvents,
        pastTotal: 7,
        hasMorePast: true,
      ),
      onLoadMorePast: () {},
    );

    // 4 loaded, 7 total → show 3 earlier (above the centered "now").
    final showEarlier = find.text('Show 3 earlier activities');
    await _scrollTowardPastUntilVisible(tester, showEarlier);
    expect(showEarlier, findsOneWidget);
    expect(find.text('This event has ended'), findsWidgets);
  });

  testWidgets('taps open the spot, the event and the actor profile', (
    tester,
  ) async {
    CommunityActivityItem? openedSpot;
    EventMapPin? openedEvent;
    String? openedActor;
    final feed = CommunityActivityFeed(
      past: [
        _item(
          'spot',
          CommunityActivityKind.spotAdded,
          occurredAt: _now.subtract(const Duration(hours: 1)),
          actor: 'Xavi',
          actorUserId: 'xavi-id',
        ),
      ],
      events: [_event('e1', _now.add(const Duration(days: 1)))],
    );
    await _pump(
      tester,
      feed,
      onOpenSpot: (item) => openedSpot = item,
      onOpenEvent: (pin) => openedEvent = pin,
      onOpenActor: (id) => openedActor = id,
    );

    await tester.tap(find.textContaining('has added this new spot'));
    expect(openedSpot?.spotId, 'spot-spot');

    await tester.tap(find.text('Jam e1'));
    expect(openedEvent?.eventId, 'e1');

    await tester.tap(find.byType(CircleAvatar));
    expect(openedActor, 'xavi-id');
  });

  testWidgets('locate buttons focus the spot and event without opening', (
    tester,
  ) async {
    CommunityActivityItem? locatedSpot;
    EventMapPin? locatedEvent;
    var openedSpot = false;
    var openedEvent = false;
    final feed = CommunityActivityFeed(
      past: [
        _item(
          'spot',
          CommunityActivityKind.spotAdded,
          occurredAt: _now.subtract(const Duration(hours: 1)),
          actor: 'Xavi',
        ),
      ],
      events: [_event('e1', _now.add(const Duration(days: 1)))],
    );
    await _pump(
      tester,
      feed,
      onOpenSpot: (_) => openedSpot = true,
      onOpenEvent: (_) => openedEvent = true,
      onLocateSpot: (item) => locatedSpot = item,
      onLocateEvent: (pin) => locatedEvent = pin,
    );

    final locateButtons = find.byIcon(Icons.my_location);
    expect(locateButtons, findsNWidgets(2));

    await tester.tap(locateButtons.first);
    await tester.pumpAndSettle();
    expect(locatedSpot?.spotId, 'spot-spot');
    expect(openedSpot, isFalse);

    await tester.tap(locateButtons.last);
    await tester.pumpAndSettle();
    expect(locatedEvent?.eventId, 'e1');
    expect(openedEvent, isFalse);
  });

  testWidgets('falls back to "Someone" without a display name', (tester) async {
    await _pump(
      tester,
      CommunityActivityFeed(
        past: [
          _item(
            'anon',
            CommunityActivityKind.spotCheckIn,
            occurredAt: _now.subtract(const Duration(minutes: 1)),
            actor: '',
            actorUserId: null,
          ),
        ],
      ),
    );
    expect(find.text('Someone has checked in to this spot'), findsOneWidget);
    expect(find.text('1 min ago'), findsOneWidget);
  });

  testWidgets('actors without a name or an openable profile are not linked', (
    tester,
  ) async {
    final opened = <String>[];
    await _pump(
      tester,
      CommunityActivityFeed(
        past: [
          _item(
            'private',
            CommunityActivityKind.spotAdded,
            occurredAt: _now.subtract(const Duration(hours: 2)),
            actor: 'Bob',
            actorUserId: 'private-id',
          ),
          _item(
            'deleted',
            CommunityActivityKind.spotAdded,
            occurredAt: _now.subtract(const Duration(hours: 1)),
            actor: '',
            actorUserId: 'deleted-id',
          ),
        ],
      ),
      onOpenActor: opened.add,
      canOpenActor: (userId) => userId != 'private-id',
    );
    expect(find.text('Someone has added this new spot'), findsOneWidget);
    expect(find.byType(CircleAvatar), findsNWidgets(2));
    for (final avatar in find.byType(CircleAvatar).evaluate().toList()) {
      await tester.tap(find.byWidget(avatar.widget));
    }
    expect(opened, isEmpty);
  });
}
