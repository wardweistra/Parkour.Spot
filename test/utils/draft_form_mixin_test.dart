import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/models/draft.dart';
import 'package:parkour_spot/models/event_draft.dart';
import 'package:parkour_spot/models/spot_draft.dart';
import 'package:parkour_spot/services/auth_service.dart';
import 'package:parkour_spot/services/draft_service.dart';
import 'package:parkour_spot/utils/draft_form_mixin.dart';
import 'package:parkour_spot/utils/image_preparation.dart';
import 'package:parkour_spot/widgets/draft_links.dart';
import 'package:provider/provider.dart';

class _User extends Fake implements User {
  @override
  String get uid => 'u1';
}

class _Auth extends ChangeNotifier implements AuthService {
  @override
  User? get currentUser => _User();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Drafts extends Fake implements DraftService {
  Draft? stored;
  List<DraftPhoto> storedPhotos = [];
  DraftSaveResult result = DraftSaveResult.saved;
  final saves = <({Draft draft, bool isNew, List<String?> paths})>[];
  final deletedPhotos = <String>[];

  @override
  String newDraftId(String userId) => 'new';
  @override
  Future<Draft?> getDraft(String userId, String draftId) async => stored;
  @override
  Future<List<DraftPhoto>> loadPhotos(Draft draft) async => storedPhotos;
  @override
  Future<DraftSaveResult> saveDraft(
    String userId,
    Draft draft, {
    required bool isNew,
    required List<DraftPhoto> photos,
    required Set<String> knownPhotoPaths,
    void Function(PreparedImage image, String path)? onPhotoStored,
    void Function(int current, int total)? onPhotoProgress,
  }) async {
    saves.add((
      draft: draft,
      isNew: isNew,
      paths: [for (final photo in photos) photo.path],
    ));
    return result;
  }

  @override
  Future<void> deletePhotos(Iterable<String> paths) async =>
      deletedPhotos.addAll(paths);
}

class _Form extends StatefulWidget {
  const _Form({this.draftId});
  final String? draftId;
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> with DraftFormMixin<_Form, SpotDraft> {
  final name = TextEditingController();
  final images = <PreparedImage>[];

  @override
  void initState() {
    super.initState();
    name.addListener(() => setState(() {}));
    initDraftForm(widget.draftId);
  }

  @override
  String get draftFormPath => '/spots/add';
  @override
  List<Object?> draftFormContents() => [name.text, ...images];
  @override
  bool get hasLocationToSave => false;
  @override
  SpotDraft buildDraft(String id) => SpotDraft(id: id, name: name.text);
  @override
  List<PreparedImage> get draftImages => [...images];
  @override
  int get maxDraftImages => 5;
  @override
  bool get isDraftFormLocked => false;
  @override
  bool get isPreparingDraftImages => false;
  @override
  Future<VoidCallback> prepareLoadedDraft(
    SpotDraft draft,
    List<PreparedImage> loaded,
  ) async => () {
    name.text = draft.name ?? '';
    images.addAll(loaded);
  };

  @override
  Widget build(BuildContext context) =>
      buildDraftLoadState(AppLocalizations.of(context)!) ??
      buildDraftFormPage(
        title: 'Form',
        body: Column(
          children: [
            TextField(controller: name),
            TextButton(
              onPressed: () => setState(images.clear),
              child: const Text('Remove photos'),
            ),
            SaveDraftLink(
              visible: canSaveDraft,
              isSaving: isSavingDraft,
              onPressed: saveDraftAndLeave,
            ),
          ],
        ),
      );
}

void main() {
  late _Drafts drafts;
  setUp(() => drafts = _Drafts());

  Future<void> open(WidgetTester tester, {String? draftId}) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>(create: (_) => _Auth()),
          Provider<DraftService>.value(value: drafts),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _Form(draftId: draftId),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('an untouched form closes without asking', (tester) async {
    await open(tester);
    expect(find.text('Save draft'), findsNothing);
    await back(tester);
    expect(find.text('Open'), findsOneWidget);
    expect(drafts.saves, isEmpty);
  });

  testWidgets('leaving a changed form can save it', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Wall');
    await tester.pump();
    await back(tester);
    expect(find.text('Save as a draft?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save draft'));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
    expect(drafts.saves.single.isNew, isTrue);
    expect((drafts.saves.single.draft as SpotDraft).name, 'Wall');
  });

  testWidgets('stays open when photos fail to save', (tester) async {
    drafts.result = DraftSaveResult.photosFailed;
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Wall');
    await tester.pump();
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    expect(find.text('Wall'), findsOneWidget);
  });

  testWidgets('a reopened draft updates and drops removed photos', (
    tester,
  ) async {
    drafts
      ..stored = const SpotDraft(id: 'd1', name: 'Wall', photoPaths: ['p1'])
      ..storedPhotos = [
        DraftPhoto(
          PreparedImage(bytes: Uint8List(1), contentType: 'image/jpeg'),
          path: 'p1',
        ),
      ];
    await open(tester, draftId: 'd1');
    expect(find.text('Wall'), findsOneWidget);
    expect(find.text('Save draft'), findsNothing);
    await tester.tap(find.text('Remove photos'));
    await tester.pump();
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    expect(drafts.saves.single.isNew, isFalse);
    expect(drafts.saves.single.draft.id, 'd1');
    expect(drafts.saves.single.paths, isEmpty);
    expect(drafts.deletedPhotos, ['p1']);
  });

  testWidgets('a draft that is gone or of another kind closes the form', (
    tester,
  ) async {
    for (final stored in [null, const EventDraft(id: 'd1')]) {
      drafts.stored = stored;
      await open(tester, draftId: 'd1');
      expect(find.text('This draft no longer exists.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    }
  });
}
