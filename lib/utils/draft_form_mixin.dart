import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/draft.dart';
import '../services/auth_service.dart';
import '../services/draft_service.dart';
import '../widgets/leave_draft_dialog.dart';
import '../widgets/page_scaffold.dart';
import 'image_preparation.dart';

/// Lets a form be saved as a private draft, reopened, and left without losing
/// anything by accident.
mixin DraftFormMixin<W extends StatefulWidget, D extends Draft> on State<W> {
  /// Null until the form is saved as a draft for the first time.
  String? _draftId;
  bool _isDraftStored = false;
  bool _isLoadingDraft = false;
  bool _draftLoadFailed = false;
  bool _isSavingDraft = false;

  /// Storage path of each photo that is already stored with the draft.
  final Map<PreparedImage, String> _photoPaths = Map.identity();

  /// Every stored photo this form has seen, also ones removed from it since.
  final Set<String> _knownPhotoPaths = {};

  /// Form contents when it was opened or last saved.
  late List<Object?> _savedContents;

  bool get isSavingDraft => _isSavingDraft;

  /// Path of this form, to come back to after signing in.
  String get draftFormPath;

  /// What the user entered. Values the form fills in by itself are left out, so
  /// they do not count as changes.
  List<Object?> draftFormContents();

  /// Whether the form holds a location worth keeping by itself.
  bool get hasLocationToSave;

  /// The form as it is, however incomplete.
  D buildDraft(String id);

  List<PreparedImage> get draftImages;
  int get maxDraftImages;

  /// While true, the form can't be saved or left.
  bool get isDraftFormLocked;

  /// While true, photos are on their way into the form.
  bool get isPreparingDraftImages;

  /// Loads what [draft] refers to. The result fills in the form, inside
  /// setState.
  Future<VoidCallback> prepareLoadedDraft(D draft, List<PreparedImage> images);

  /// Runs after the form shows a loaded draft.
  void onDraftShown(D draft) {}

  Future<LeaveDraftChoice?> askBeforeLeaving() => showLeaveDraftDialog(context);

  bool get hasUnsavedChanges =>
      !_isLoadingDraft &&
      !_draftLoadFailed &&
      !listEquals(draftFormContents(), _savedContents);

  /// A form that only has a location can be saved right away, to keep just that.
  bool get canSaveDraft =>
      hasUnsavedChanges || (!_isDraftStored && hasLocationToSave);

  bool get mustConfirmLeaving =>
      _isSavingDraft || isDraftFormLocked || hasUnsavedChanges;

  /// Call from initState once the form has its first contents. With a
  /// [draftId], that draft is loaded into the form.
  void initDraftForm(String? draftId) {
    _savedContents = draftFormContents();
    _draftId = draftId;
    if (draftId == null) return;
    _isLoadingDraft = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDraft());
  }

  Future<void> _loadDraft() async {
    if (!mounted) return;
    final userId = context.read<AuthService>().currentUser?.uid;
    final service = context.read<DraftService>();
    setState(() {
      _isLoadingDraft = true;
      _draftLoadFailed = false;
    });
    try {
      if (userId == null) throw StateError('Not signed in');
      final draft = await service.getDraft(userId, _draftId!);
      if (!mounted) return;
      if (draft is! D) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.draftNotFound)),
        );
        leaveDraftForm();
        return;
      }
      final photos = await service.loadPhotos(draft);
      if (!mounted) return;
      final show = await prepareLoadedDraft(draft, [
        for (final photo in photos) photo.image,
      ]);
      if (!mounted) return;
      setState(() {
        show();
        _photoPaths
          ..clear()
          ..addAll({for (final photo in photos) photo.image: photo.path!});
        _knownPhotoPaths
          ..clear()
          ..addAll(draft.photoPaths);
        _isDraftStored = true;
        _isLoadingDraft = false;
        _savedContents = draftFormContents();
      });
      onDraftShown(draft);
    } catch (e) {
      debugPrint('Failed to load draft: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingDraft = false;
        _draftLoadFailed = true;
      });
    }
  }

  /// True when nothing the user entered would be lost by leaving.
  Future<bool> _saveDraft() async {
    if (_isSavingDraft || isDraftFormLocked || isPreparingDraftImages) {
      return false;
    }
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final userId = context.read<AuthService>().currentUser?.uid;
    if (userId == null) {
      context.go('/login?redirectTo=${Uri.encodeComponent(draftFormPath)}');
      return false;
    }
    final service = context.read<DraftService>();
    final images = draftImages;
    if (images.length > maxDraftImages) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.addEventMaxPhotos(maxDraftImages))),
      );
      return false;
    }

    final contents = draftFormContents();
    final draft = buildDraft(_draftId ??= service.newDraftId(userId));
    setState(() => _isSavingDraft = true);
    try {
      final result = await service.saveDraft(
        userId,
        draft,
        isNew: !_isDraftStored,
        photos: [
          for (final image in images)
            DraftPhoto(image, path: _photoPaths[image]),
        ],
        knownPhotoPaths: {..._knownPhotoPaths},
        onPhotoStored: (image, path) {
          _photoPaths[image] = path;
          _knownPhotoPaths.add(path);
        },
      );
      _isDraftStored = true;
      if (result == DraftSaveResult.photosFailed) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.draftPhotosSaveFailed),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
      if (result == DraftSaveResult.saved) {
        final removed = _knownPhotoPaths.difference({
          for (final image in images) ?_photoPaths[image],
        });
        _photoPaths.removeWhere((_, path) => removed.contains(path));
        _knownPhotoPaths.removeAll(removed);
        unawaited(service.deletePhotos(removed));
      }
      _savedContents = contents;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result == DraftSaveResult.savedOffline
                ? l10n.draftSavedOffline
                : l10n.draftSaved,
          ),
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Failed to save draft: $e');
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.draftSaveFailed),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    } finally {
      if (mounted) setState(() => _isSavingDraft = false);
    }
  }

  Future<void> saveDraftAndLeave() async {
    if (await _saveDraft() && mounted) leaveDraftForm();
  }

  /// Back button and system back: asks first when something would be lost.
  Future<void> handleDraftFormBack() async {
    if (_isSavingDraft || isDraftFormLocked) return;
    if (!hasUnsavedChanges) {
      leaveDraftForm();
      return;
    }
    final choice = await askBeforeLeaving();
    if (!mounted) return;
    switch (choice) {
      case LeaveDraftChoice.save:
        await saveDraftAndLeave();
      case LeaveDraftChoice.discard:
        leaveDraftForm();
      case null:
        break;
    }
  }

  void leaveDraftForm([bool? result]) {
    if (Navigator.canPop(context)) {
      Navigator.of(context).pop(result);
    } else {
      context.go('/explore?tab=add');
    }
  }

  /// Call once the form was submitted. A failure is only logged: the user can
  /// still delete the draft.
  Future<void> deleteSubmittedDraft(DraftService service, String userId) async {
    if (!_isDraftStored) return;
    try {
      await service.deleteDraft(userId, _draftId!);
    } catch (e) {
      debugPrint('Failed to delete submitted draft: $e');
    }
  }

  /// Shown instead of the form until a draft is loaded; null once it is.
  Widget? buildDraftLoadState(AppLocalizations l10n) {
    if (!_isLoadingDraft && !_draftLoadFailed) return null;
    return PageScaffold(
      title: l10n.draftEditTitle,
      onBack: leaveDraftForm,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: _isLoadingDraft
              ? const CircularProgressIndicator()
              : Column(
                  children: [
                    Text(l10n.draftLoadFailed, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: _loadDraft,
                      child: Text(l10n.profileRetry),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  /// The form's page, which asks before unsaved changes are left behind.
  Widget buildDraftFormPage({required String title, required Widget body}) {
    final confirm = mustConfirmLeaving;
    return PopScope(
      canPop: !confirm,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && confirm) handleDraftFormBack();
      },
      child: PageScaffold(
        title: title,
        onBack: handleDraftFormBack,
        handleSystemBack: !confirm,
        // Something typed now would not be in the draft.
        body: AbsorbPointer(absorbing: _isSavingDraft, child: body),
      ),
    );
  }
}
