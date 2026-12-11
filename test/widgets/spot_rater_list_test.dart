import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/models/rating.dart';
import 'package:parkour_spot/widgets/spot_rater_list.dart';

Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('a named rater links to their profile', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        SpotRaterListTile(
          rating: Rating(
            spotId: 's',
            userId: 'u',
            rating: 4,
            displayName: 'Ann',
          ),
          onTap: () => taps++,
        ),
      ),
    );
    expect(find.text('Ann'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    await tester.tap(find.text('Ann'));
    expect(taps, 1);
  });

  testWidgets(
    'a rater without a name (deleted account) is "Someone", unlinked',
    (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          SpotRaterListTile(
            rating: Rating(spotId: 's', userId: 'u', rating: 2),
            onTap: () => taps++,
          ),
        ),
      );
      expect(find.text('Someone'), findsOneWidget);
      expect(find.text('?'), findsNothing);
      expect(find.byIcon(Icons.person), findsOneWidget);
      await tester.tap(find.text('Someone'));
      expect(taps, 0);
    },
  );
}
