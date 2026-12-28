import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/widgets/full_screen_photo_viewer.dart';
import 'package:parkour_spot/widgets/spot_form/image_section.dart';

// Distinct lists, so each thumbnail has its own bytes. 1x1 transparent PNG.
Uint8List _png() => base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
  'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

Future<List<int>> _pump(
  WidgetTester tester,
  List<Uint8List?> images, {
  bool reorderable = true,
}) async {
  final removed = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SpotImageSection(
          selectedImageBytes: images,
          onPickFromGallery: () {},
          onTakePhoto: () {},
          onRemoveSelectedAt: removed.add,
          onRemoveExistingAt: (_) {},
          onReorderSelected: reorderable ? (_, _) {} : null,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return removed;
}

void main() {
  for (final reorderable in [true, false]) {
    testWidgets(
      'tapping a thumbnail opens that photo (reorderable: $reorderable)',
      (tester) async {
        final images = [_png(), null, _png(), _png()];
        await _pump(tester, images, reorderable: reorderable);

        await tester.tap(find.bySemanticsLabel('View photo').at(1));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        final viewer = tester.widget<FullScreenPhotoViewer>(
          find.byType(FullScreenPhotoViewer),
        );
        expect(viewer.images, hasLength(3));
        expect(
          (viewer.images[viewer.initialIndex] as MemoryImage).bytes,
          same(images[2]),
        );
        expect(find.text('2 / 3'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.chevron_right));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('3 / 3'), findsOneWidget);

        await tester.tap(find.byTooltip('Close'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(FullScreenPhotoViewer), findsNothing);
        expect(find.byType(SpotImageSection), findsOneWidget);
      },
    );
  }

  testWidgets('a single photo has no navigation arrows', (tester) async {
    await _pump(tester, [_png()]);
    await tester.tap(find.bySemanticsLabel('View photo'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('1 / 1'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('the remove button removes without opening the photo', (
    tester,
  ) async {
    final removed = await _pump(tester, [_png(), _png()]);
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pump(const Duration(seconds: 1));

    expect(removed, [1]);
    expect(find.byType(FullScreenPhotoViewer), findsNothing);
  });
}
