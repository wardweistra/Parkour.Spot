import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/models/parkour_event.dart';
import 'package:parkour_spot/screens/moderator/moderator_event_cluster_screen.dart';
import 'package:parkour_spot/services/admin_events_service.dart';
import 'package:parkour_spot/services/auth_service.dart';
import 'package:provider/provider.dart';

ParkourEvent _event(
  String id,
  String title, {
  String? duplicateOf,
  bool pending = false,
  Map<String, dynamic>? baseline,
}) => ParkourEvent(
  id: id,
  title: title,
  startAt: DateTime.utc(2027, 7, 1, 22),
  timeZone: 'America/New_York',
  eventSourceId: duplicateOf == null ? null : 'feed',
  duplicateOf: duplicateOf,
  duplicateHasPendingChanges: pending,
  duplicateReviewBaseline: baseline,
);

class _Auth extends ChangeNotifier implements AuthService {
  @override
  bool get isModerator => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Events extends ChangeNotifier implements AdminEventsService {
  Map<String, dynamic>? result;
  List<String>? eventIds;
  String? baseId;

  final docs = {
    'orig': _event('orig', 'Jam'),
    'dup': _event(
      'dup',
      'Summer Jam',
      duplicateOf: 'orig',
      pending: true,
      baseline: {
        'title': 'Jam',
        'startAt': DateTime.utc(2027, 7, 1, 22),
        'timeZone': 'America/New_York',
      },
    ),
    'other': _event('other', 'Other listing', duplicateOf: 'orig'),
  };

  @override
  Future<ParkourEvent?> getEventById(String eventId) async => docs[eventId];

  @override
  Future<List<ParkourEvent>> getEventsDuplicating(String eventId) async => [
    docs['dup']!,
    docs['other']!,
  ];

  @override
  Future<EventClusterResolveOutcome> resolveEventDuplicateCluster({
    required String seedEventId,
    required List<String> eventIds,
    required String? baseEventId,
    required Map<String, dynamic> result,
  }) async {
    this.eventIds = eventIds;
    baseId = baseEventId;
    this.result = result;
    return const EventClusterResolveOutcome(
      eventId: 'orig',
      created: false,
      duplicateCount: 1,
      announced: false,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('resolves a duplicate update against its original', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final events = _Events();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: _Auth()),
          ChangeNotifierProvider<AdminEventsService>.value(value: events),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ModeratorEventClusterScreen(eventId: 'dup'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Other duplicates of this event'), findsOneWidget);
    expect(find.text('Other listing'), findsOneWidget);
    expect(find.text('Previously: Jam'), findsOneWidget);
    expect(find.text('Updated'), findsNWidgets(2));

    await tester.tap(find.text('Apply and clear updates'));
    await tester.pumpAndSettle();

    expect(events.baseId, 'orig');
    expect(events.eventIds, ['dup', 'orig']);
    expect(events.result!['title'], 'Summer Jam');
  });
}
