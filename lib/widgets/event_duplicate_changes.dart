import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/parkour_event.dart';
import '../services/admin_events_service.dart';
import '../services/auth_service.dart';
import '../utils/event_duplicate_review.dart';

/// Staff callout when a duplicate has unreviewed field changes.
class EventDuplicateChangesBanner extends StatelessWidget {
  const EventDuplicateChangesBanner({
    super.key,
    required this.changedGroups,
    required this.onReview,
    required this.onDismiss,
  });

  final List<EventDuplicateFieldGroup> changedGroups;
  final VoidCallback onReview;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final labels = changedGroups.map((group) => group.label(l10n)).join(', ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.tertiary.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.flag_outlined,
                size: 22,
                color: colors.onTertiaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.eventDuplicateChangesBannerTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.eventDuplicateChangesBannerBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onTertiaryContainer.withValues(
                          alpha: 0.9,
                        ),
                        height: 1.45,
                      ),
                    ),
                    if (labels.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        labels,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onTertiaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: onReview,
                child: Text(l10n.eventClusterResolveAction),
              ),
              TextButton(
                onPressed: onDismiss,
                child: Text(l10n.eventDuplicateChangesDismiss),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Clears a duplicate's pending changes without touching the original.
Future<bool> dismissEventDuplicateChanges({
  required BuildContext context,
  required ParkourEvent duplicateEvent,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final admin = context.read<AdminEventsService>();
  final auth = context.read<AuthService>();
  final ok = await admin.dismissDuplicatePendingChanges(
    duplicateEventId: duplicateEvent.id ?? '',
    userId: auth.currentUser?.uid,
    userName:
        auth.userProfile?.displayName ??
        auth.currentUser?.displayName ??
        auth.currentUser?.email,
  );
  if (!context.mounted) return ok;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        ok
            ? l10n.eventDuplicateChangesDismissSuccess
            : (admin.error ?? l10n.eventDuplicateChangesFailed),
      ),
      backgroundColor: ok ? Colors.green : Colors.red,
    ),
  );
  return ok;
}
