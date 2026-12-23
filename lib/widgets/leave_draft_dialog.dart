import 'package:material_ui/material_ui.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../l10n/app_localizations.dart';

enum LeaveDraftChoice { save, discard }

/// Asks what to do with a form that has unsaved changes. Null means stay.
Future<LeaveDraftChoice?> showLeaveDraftDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<LeaveDraftChoice>(
    context: context,
    builder: (dialogContext) {
      void choose(LeaveDraftChoice? choice) =>
          Navigator.of(dialogContext).pop(choice);
      return PointerInterceptor(
        child: AlertDialog(
          title: Text(l10n.draftLeaveTitle),
          content: Text(l10n.draftLeaveMessage),
          actions: [
            TextButton(
              onPressed: () => choose(null),
              child: Text(l10n.draftLeaveKeepEditing),
            ),
            TextButton(
              onPressed: () => choose(LeaveDraftChoice.discard),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              child: Text(l10n.draftLeaveDiscard),
            ),
            FilledButton(
              onPressed: () => choose(LeaveDraftChoice.save),
              child: Text(l10n.draftSaveButton),
            ),
          ],
        ),
      );
    },
  );
}
