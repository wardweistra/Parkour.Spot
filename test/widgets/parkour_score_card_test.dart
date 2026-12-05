import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/models/parkour_event.dart';
import 'package:parkour_spot/widgets/parkour_score_card.dart';

void main() {
  final start = DateTime.utc(2027, 4, 11, 16);
  final end = DateTime.utc(2027, 4, 11, 23);

  Future<void> pump(
    WidgetTester tester, {
    required DateTime now,
    List<String> ids = const ['ps1'],
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ParkourScoreCard(
            now: now,
            event: ParkourEvent(
              id: 'e1',
              title: 'Qualifier',
              startAt: start,
              endAt: end,
              parkourScoreEventIds: ids,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('copy follows the event timing', (tester) async {
    await pump(tester, now: DateTime.utc(2027, 4, 1));
    expect(find.text('Scores will be live on ParkourScore'), findsOneWidget);
    expect(find.text('Live'), findsNothing);

    await pump(tester, now: DateTime.utc(2027, 4, 11, 18));
    expect(find.text('See live scores on ParkourScore'), findsOneWidget);
    expect(find.text('Live'), findsOneWidget);

    await pump(tester, now: DateTime.utc(2027, 4, 12));
    expect(find.text('See results on ParkourScore'), findsOneWidget);
    expect(find.text('Live'), findsNothing);
  });

  testWidgets('one ID makes the card a single link', (tester) async {
    await pump(tester, now: DateTime.utc(2027, 4, 12));
    expect(find.byIcon(Icons.open_in_new), findsOneWidget);
    expect(find.textContaining('Competition'), findsNothing);
  });

  testWidgets('several IDs list one row per competition', (tester) async {
    await pump(tester, now: DateTime.utc(2027, 4, 12), ids: ['a', 'b', 'a']);
    expect(find.text('Competition 1'), findsOneWidget);
    expect(find.text('Competition 2'), findsOneWidget);
    expect(find.text('Competition 3'), findsNothing);
    expect(find.byIcon(Icons.open_in_new), findsNWidgets(2));
  });

  testWidgets('shows nothing without IDs', (tester) async {
    await pump(tester, now: DateTime.utc(2027, 4, 12), ids: const []);
    expect(find.byType(InkWell), findsNothing);
  });
}
