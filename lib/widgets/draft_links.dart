import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/event_draft.dart';

/// Quiet way to keep an unfinished form. Hidden until there is something to
/// save, so most people never see it.
class SaveDraftLink extends StatelessWidget {
  const SaveDraftLink({
    super.key,
    required this.visible,
    required this.isSaving,
    required this.onPressed,
  });

  final bool visible;
  final bool isSaving;

  /// Null while the form is busy.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (!visible && !isSaving) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: TextButton(
          onPressed: isSaving ? null : onPressed,
          style: _quietStyle(context),
          child: Text(isSaving ? l10n.draftSaving : l10n.draftSaveButton),
        ),
      ),
    );
  }
}

/// Link to the drafts of someone who has any; shows nothing otherwise, also
/// while loading or when loading fails.
class DraftsLink extends StatelessWidget {
  const DraftsLink({super.key, required this.drafts, required this.onPressed});

  final Stream<List<EventDraft>> drafts;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<EventDraft>>(
      stream: drafts,
      builder: (context, snapshot) {
        final count = snapshot.data?.length ?? 0;
        if (count == 0) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Center(
            child: TextButton(
              onPressed: onPressed,
              style: _quietStyle(context),
              child: Text(AppLocalizations.of(context)!.draftsCount(count)),
            ),
          ),
        );
      },
    );
  }
}

ButtonStyle _quietStyle(BuildContext context) => TextButton.styleFrom(
  foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
);
