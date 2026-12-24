import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/draft.dart';
import '../../models/event_draft.dart';
import '../../models/spot_draft.dart';
import '../../services/auth_service.dart';
import '../../services/draft_service.dart';
import '../../utils/event_schedule_utils.dart';
import '../../widgets/page_scaffold.dart';

/// Spots and events the signed-in user started but has not submitted.
class MyDraftsScreen extends StatefulWidget {
  const MyDraftsScreen({super.key});

  @override
  State<MyDraftsScreen> createState() => _MyDraftsScreenState();
}

class _MyDraftsScreenState extends State<MyDraftsScreen> {
  String? _userId;
  Stream<List<Draft>>? _drafts;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userId = context.watch<AuthService>().currentUser?.uid;
    if (userId != _userId) {
      _userId = userId;
      _watch();
    }
  }

  void _watch() {
    final userId = _userId;
    _drafts = userId == null
        ? null
        : context.read<DraftService>().watchDrafts(userId);
  }

  Future<void> _delete(Draft draft) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_l10n.draftsDeleteTitle),
        content: Text(_l10n.draftsDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_l10n.profileCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_l10n.draftsDeleteConfirm),
          ),
        ],
      ),
    );
    final userId = _userId;
    if (confirmed != true || !mounted || userId == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final failed = _l10n.draftsDeleteFailed;
    try {
      await context.read<DraftService>().deleteDraft(userId, draft.id);
    } catch (e) {
      debugPrint('Failed to delete draft: $e');
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: _l10n.draftsTitle,
      scrollable: false,
      body: _drafts == null
          ? _Message(
              title: _l10n.draftsSignInPrompt,
              action: FilledButton(
                onPressed: () => context.go(
                  '/login?redirectTo=${Uri.encodeComponent('/profile/drafts')}',
                ),
                child: Text(_l10n.profileSignInButton),
              ),
            )
          : StreamBuilder<List<Draft>>(
              stream: _drafts,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _Message(
                    title: _l10n.draftsLoadFailed,
                    action: FilledButton.tonal(
                      onPressed: () => setState(_watch),
                      child: Text(_l10n.profileRetry),
                    ),
                  );
                }
                final drafts = snapshot.data;
                if (drafts == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (drafts.isEmpty) {
                  return _Message(
                    title: _l10n.draftsEmptyTitle,
                    description: _l10n.draftsEmptyDescription,
                  );
                }
                return ListView.separated(
                  itemCount: drafts.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => DraftTile(
                    draft: drafts[index],
                    onOpen: () => context.push(
                      Uri(
                        path: drafts[index] is SpotDraft
                            ? '/spots/add'
                            : '/events/add',
                        queryParameters: {'draft': drafts[index].id},
                      ).toString(),
                    ),
                    onDelete: () => _delete(drafts[index]),
                  ),
                );
              },
            ),
    );
  }
}

/// One draft, with what it still needs before it can be submitted.
class DraftTile extends StatelessWidget {
  const DraftTile({
    super.key,
    required this.draft,
    required this.onOpen,
    required this.onDelete,
  });

  final Draft draft;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final draft = this.draft;
    final apiClient = draft.createdByApiClientName;

    final IconData icon;
    final String title;
    final String? detail;
    final List<String> gaps;
    var isPast = false;
    switch (draft) {
      case SpotDraft():
        icon = Icons.place_outlined;
        title = draft.name ?? l10n.draftsUntitledSpot;
        detail = draft.address ?? draft.city;
        gaps = [
          for (final gap in draft.gaps)
            switch (gap) {
              SpotDraftGap.name => l10n.draftsMissingName,
              SpotDraftGap.location => l10n.draftsMissingLocation,
              SpotDraftGap.photo => l10n.draftsMissingPhoto,
            },
        ];
      case EventDraft(:final startAt):
        icon = Icons.event_outlined;
        title = draft.title ?? l10n.draftsUntitledEvent;
        detail = startAt == null
            ? null
            : EventScheduleUtils.formatSummaryLine(
                context,
                startAt: startAt,
                endAt: draft.endAt,
                isDateOnly: draft.isDateOnly,
                timeZone: draft.timeZone,
              );
        gaps = [
          for (final gap in draft.gaps)
            switch (gap) {
              EventDraftGap.title => l10n.draftsMissingTitle,
              EventDraftGap.date => l10n.draftsMissingDate,
              EventDraftGap.location => l10n.draftsMissingLocation,
            },
        ];
        isPast = draft.isPast(DateTime.now());
      default:
        throw ArgumentError.value(draft, 'draft', 'Unknown kind');
    }
    final status = gaps.isNotEmpty
        ? l10n.draftsMissing(gaps.join(', '))
        : isPast
        ? l10n.draftsDatePassed
        : l10n.draftsReady;
    final needsWork = gaps.isNotEmpty || isPast;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: Icon(icon, color: scheme.primary),
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail != null) Text(detail),
          Text(
            status,
            style: TextStyle(
              color: needsWork ? scheme.onSurfaceVariant : scheme.primary,
            ),
          ),
          if (apiClient != null) Text(l10n.draftsCreatedBy(apiClient)),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        tooltip: l10n.draftsDeleteTooltip,
        onPressed: onDelete,
      ),
      onTap: onOpen,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.title, this.description, this.action});

  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.edit_note, size: 64),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (description != null) ...[
            const SizedBox(height: 8),
            Text(description!, textAlign: TextAlign.center),
          ],
          if (action != null) ...[const SizedBox(height: 24), action!],
        ],
      ),
    );
  }
}
