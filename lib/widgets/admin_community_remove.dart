import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/spot_check_in.dart';
import '../models/spot_training_plan.dart';
import '../models/spot_training_stats.dart';
import '../services/spot_check_in_service.dart';
import '../services/spot_training_plan_service.dart';
import '../utils/person_name.dart';

/// Admin-only delete button on a Community card or an event's people list.
class AdminCommunityRemoveButton extends StatelessWidget {
  const AdminCommunityRemoveButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      icon: Icon(
        Icons.delete_outline,
        size: 20,
        color: Theme.of(context).colorScheme.error,
      ),
      onPressed: onPressed,
    );
  }
}

/// Admins: confirm, then delete someone's [checkIn] with an audit log entry.
Future<void> removeCheckInAsAdmin(
  BuildContext context,
  SpotCheckIn checkIn,
) async {
  final l10n = AppLocalizations.of(context)!;
  final name =
      knownPersonName(checkIn.displayName) ??
      l10n.communityStreamAnonymousActor;
  await confirmAndRemoveAsAdmin(
    context,
    title: l10n.communityAdminRemoveCheckInTitle,
    message: l10n.communityAdminRemoveCheckInMessage(name),
    remove: () async {
      final svc = Provider.of<SpotCheckInService>(context, listen: false);
      final ok = await svc.deleteCheckInAsAdmin(checkIn);
      return ok
          ? (true, l10n.spotDetailCheckInRemoved)
          : (false, svc.error ?? l10n.spotDetailCheckInDeleteFailed);
    },
  );
}

/// Admins: confirm, then delete someone's [plan] with an audit log entry.
Future<void> removeTrainingPlanAsAdmin(
  BuildContext context,
  SpotTrainingPlan plan,
) async {
  final l10n = AppLocalizations.of(context)!;
  final name =
      knownPersonName(plan.displayName) ?? l10n.communityStreamAnonymousActor;
  await confirmAndRemoveAsAdmin(
    context,
    title: l10n.communityAdminRemoveTrainingPlanTitle,
    message: l10n.communityAdminRemoveTrainingPlanMessage(name),
    remove: () async {
      final svc = Provider.of<SpotTrainingPlanService>(context, listen: false);
      final ok = await svc.deletePlanAsAdmin(plan);
      return ok
          ? (true, l10n.spotDetailTrainingPlanRemoved)
          : (false, svc.error ?? l10n.spotDetailTrainingPlanDeleteFailed);
    },
  );
}

/// Admins: a "Recently trained" row is built from [trainer]'s public
/// check-ins at [spotId] in the last [windowDays] days. Look those up, confirm
/// with their count, then delete them (one audit log entry each); the stats
/// trigger then drops the row.
Future<void> removeRecentTrainerCheckInsAsAdmin(
  BuildContext context, {
  required String spotId,
  required SpotRecentTrainer trainer,
  required int windowDays,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final svc = Provider.of<SpotCheckInService>(context, listen: false);
  final checkIns = await svc.fetchRecentPublicCheckInsAtSpot(
    spotId: spotId,
    userId: trainer.userId,
    windowDays: windowDays,
  );
  if (!context.mounted) return;
  if (checkIns == null || checkIns.isEmpty) {
    _showResult(
      messenger,
      ok: checkIns != null,
      text: checkIns == null
          ? (svc.error ?? l10n.spotDetailCheckInDeleteFailed)
          : l10n.communityAdminRemoveRecentTrainerNothing,
    );
    return;
  }
  final name =
      knownPersonName(trainer.displayName) ??
      l10n.communityStreamAnonymousActor;
  await confirmAndRemoveAsAdmin(
    context,
    title: l10n.communityAdminRemoveRecentTrainerTitle,
    message: l10n.communityAdminRemoveRecentTrainerMessage(
      checkIns.length,
      name,
      windowDays,
    ),
    remove: () async {
      final ok = await svc.deleteCheckInsAsAdmin(checkIns);
      return ok
          ? (true, l10n.communityAdminRemoveRecentTrainerDone(checkIns.length))
          : (false, svc.error ?? l10n.spotDetailCheckInDeleteFailed);
    },
  );
}

void _showResult(
  ScaffoldMessengerState messenger, {
  required bool ok,
  required String text,
}) {
  messenger.showSnackBar(
    SnackBar(
      content: Text(text),
      backgroundColor: ok ? Colors.green : Colors.red,
      duration: const Duration(seconds: 2),
    ),
  );
}

/// Asks the admin to confirm, runs [remove], and shows its result (`(ok,
/// message)`) in a snackbar.
Future<void> confirmAndRemoveAsAdmin(
  BuildContext context, {
  required String title,
  required String message,
  required Future<(bool, String)> Function() remove,
}) async {
  // The card leaves the list as soon as the delete lands, so grab the
  // messenger while [context] is still mounted.
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.communityAdminRemoveCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(l10n.communityAdminRemoveConfirm),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return;
  final (ok, text) = await remove();
  _showResult(messenger, ok: ok, text: text);
}
