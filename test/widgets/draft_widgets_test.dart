import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/models/draft.dart';
import 'package:parkour_spot/models/event_draft.dart';
import 'package:parkour_spot/models/spot_draft.dart';
import 'package:parkour_spot/screens/profile/my_drafts_screen.dart';
import 'package:parkour_spot/widgets/draft_links.dart';
import 'package:parkour_spot/widgets/leave_draft_dialog.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('the drafts link only shows to people with drafts', (
    tester,
  ) async {
    final drafts = StreamController<List<Draft>>();
    addTearDown(drafts.close);
    await tester.pumpWidget(
      _app(DraftsLink(drafts: drafts.stream, onPressed: () {})),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextButton), findsNothing);

    for (final (ids, label) in [
      (<String>[], null),
      (['a'], '1 draft'),
      (['a', 'b'], '2 drafts'),
      (<String>[], null),
    ]) {
      drafts.add([for (final id in ids) EventDraft(id: id)]);
      await tester.pumpAndSettle();
      if (label == null) {
        expect(find.byType(TextButton), findsNothing);
      } else {
        expect(find.text(label), findsOneWidget);
      }
    }
  });

  testWidgets('the save link hides until there is something to save', (
    tester,
  ) async {
    var saves = 0;
    Future<void> pump({required bool visible, bool isSaving = false}) =>
        tester.pumpWidget(
          _app(
            SaveDraftLink(
              visible: visible,
              isSaving: isSaving,
              onPressed: () => saves++,
            ),
          ),
        );
    await pump(visible: false);
    await tester.pumpAndSettle();
    expect(find.byType(TextButton), findsNothing);
    await pump(visible: true);
    await tester.tap(find.text('Save draft'));
    expect(saves, 1);
    await pump(visible: true, isSaving: true);
    await tester.tap(find.text('Saving draft…'));
    expect(saves, 1);
  });

  testWidgets('a draft tile says what is missing and who made it', (
    tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      _app(
        DraftTile(
          draft: const EventDraft(
            id: 'd1',
            spotIds: ['s1'],
            createdByApiClientName: 'Claude',
          ),
          onOpen: () => opened = true,
          onDelete: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Untitled event'), findsOneWidget);
    expect(find.text('Still needed: title, date'), findsOneWidget);
    expect(find.text('Added by Claude'), findsOneWidget);
    await tester.tap(find.text('Untitled event'));
    expect(opened, isTrue);
  });

  testWidgets('a spot draft tile shows its place and gaps', (tester) async {
    Future<void> pump(SpotDraft draft) async {
      await tester.pumpWidget(
        _app(DraftTile(draft: draft, onOpen: () {}, onDelete: () {})),
      );
      await tester.pumpAndSettle();
    }

    await pump(
      const SpotDraft(id: 'd1', latitude: 52, longitude: 4, address: 'Dam 1'),
    );
    expect(find.text('Untitled spot'), findsOneWidget);
    expect(find.text('Dam 1'), findsOneWidget);
    expect(find.text('Still needed: name, photo'), findsOneWidget);
    await pump(
      const SpotDraft(
        id: 'd1',
        name: 'Wall',
        latitude: 52,
        longitude: 4,
        photoPaths: ['p'],
      ),
    );
    expect(find.text('Ready to submit'), findsOneWidget);
  });

  testWidgets('leaving asks to save, discard or stay', (tester) async {
    final choices = <LeaveDraftChoice?>[];
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                choices.add(await showLeaveDraftDialog(context)),
            child: const Text('Leave'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final label in ['Save draft', 'Discard changes', 'Keep editing']) {
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(choices, [LeaveDraftChoice.save, LeaveDraftChoice.discard, null]);
  });
}
