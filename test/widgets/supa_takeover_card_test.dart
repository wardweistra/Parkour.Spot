import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/models/parkour_event.dart';
import 'package:parkour_spot/models/supa_takeover_link.dart';
import 'package:parkour_spot/widgets/supa_takeover_card.dart';

void main() {
  final start = DateTime.utc(2026, 8, 1, 1);
  final end = DateTime.utc(2026, 8, 30, 11);

  Future<void> pump(
    WidgetTester tester, {
    required DateTime now,
    int count = 211,
    bool linked = true,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SupaTakeoverCard(
            now: now,
            event: ParkourEvent(
              id: 'e1',
              title: 'Tsui Ping Take over',
              startAt: start,
              endAt: end,
              supaTakeover: linked
                  ? SupaTakeoverLink(
                      id: '17',
                      url: Uri.parse(
                        'https://supatakeover.co.uk/takeovers/tsui-ping',
                      ),
                      challengeCount: count,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('copy follows the takeover timing and count', (tester) async {
    await pump(tester, now: DateTime.utc(2026, 7, 1));
    expect(
      find.text('Challenges will go live on SUPA Takeover'),
      findsOneWidget,
    );
    expect(find.text('Live'), findsNothing);

    await pump(tester, now: DateTime.utc(2026, 8, 10));
    expect(
      find.text('View the 211 challenges live on SUPA Takeover'),
      findsOneWidget,
    );
    expect(find.text('Live'), findsOneWidget);

    await pump(tester, now: DateTime.utc(2026, 9, 1));
    expect(
      find.text('See the 211 challenges on SUPA Takeover'),
      findsOneWidget,
    );
    expect(find.text('Live'), findsNothing);
  });

  testWidgets('words a count of one or none naturally', (tester) async {
    await pump(tester, now: DateTime.utc(2026, 8, 10), count: 1);
    expect(
      find.text('View the challenge live on SUPA Takeover'),
      findsOneWidget,
    );
    await pump(tester, now: DateTime.utc(2026, 8, 10), count: 0);
    expect(
      find.text('View the challenges live on SUPA Takeover'),
      findsOneWidget,
    );
  });

  testWidgets('is translated', (tester) async {
    await pump(
      tester,
      now: DateTime.utc(2026, 8, 10),
      locale: const Locale('nl'),
    );
    expect(
      find.text('Bekijk de 211 challenges live op SUPA Takeover'),
      findsOneWidget,
    );
  });

  testWidgets('is one link', (tester) async {
    await pump(tester, now: DateTime.utc(2026, 9, 1));
    expect(
      find.image(
        const AssetImage('assets/images/events/supa-takeover-logo.png'),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.open_in_new), findsOneWidget);
    expect(find.byType(InkWell), findsOneWidget);
  });

  testWidgets('uses the white logo in dark mode', (tester) async {
    await pump(
      tester,
      now: DateTime.utc(2026, 9, 1),
      brightness: Brightness.dark,
    );
    expect(
      find.image(
        const AssetImage('assets/images/events/supa-takeover-logo-white.png'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows a link passed in for an original', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SupaTakeoverCard(
            now: DateTime.utc(2026, 9, 1),
            event: ParkourEvent(
              id: 'native',
              title: 'READIJAM 2026',
              startAt: start,
              endAt: end,
            ),
            link: SupaTakeoverLink(
              id: '30',
              url: Uri.parse('https://supatakeover.co.uk/takeovers/readijam'),
              challengeCount: 102,
            ),
          ),
        ),
      ),
    );
    expect(
      find.text('See the 102 challenges on SUPA Takeover'),
      findsOneWidget,
    );
  });

  testWidgets('shows nothing without a link', (tester) async {
    await pump(tester, now: DateTime.utc(2026, 9, 1), linked: false);
    expect(find.byType(InkWell), findsNothing);
  });
}
