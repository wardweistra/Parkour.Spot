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

  testWidgets('a rater whose profile is private is shown but not linked', (
    tester,
  ) async {
    final opened = <String>[];
    await tester.pumpWidget(
      _wrap(
        SpotRaterList(
          ratings: [
            Rating(spotId: 's', userId: 'pub', rating: 4, displayName: 'Ann'),
            Rating(spotId: 's', userId: 'priv', rating: 3, displayName: 'Bob'),
          ],
          canOpenProfile: (userId) => userId == 'pub',
          onRaterTap: (rating) => opened.add(rating.userId),
        ),
      ),
    );
    await tester.tap(find.text('Bob'));
    await tester.tap(find.text('Ann'));
    expect(opened, ['pub']);
  });

  testWidgets('only rows that can be removed show a remove button', (
    tester,
  ) async {
    final removed = <String>[];
    await tester.pumpWidget(
      _wrap(
        SpotRaterList(
          ratings: [
            Rating(spotId: 's', userId: 'live', rating: 4, displayName: 'Ann'),
            Rating(spotId: 's', userId: 'gone', rating: 1),
          ],
          onRaterTap: (_) {},
          canRemove: (rating) => rating.userId == 'gone',
          onRemove: (rating) => removed.add(rating.userId),
        ),
      ),
    );
    expect(find.byTooltip('Remove rating'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove rating'));
    expect(removed, ['gone']);
  });

  testWidgets('no remove buttons without canRemove', (tester) async {
    await tester.pumpWidget(
      _wrap(
        SpotRaterList(
          ratings: [Rating(spotId: 's', userId: 'gone', rating: 1)],
          onRaterTap: (_) {},
          onRemove: (_) {},
        ),
      ),
    );
    expect(find.byTooltip('Remove rating'), findsNothing);
  });
}
