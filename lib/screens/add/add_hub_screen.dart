import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../constants/spot_detail_ui.dart';
import '../../l10n/app_localizations.dart';
import '../../models/event_draft.dart';
import '../../services/auth_service.dart';
import '../../services/event_draft_service.dart';
import '../../widgets/draft_links.dart';
import '../../widgets/reserved_regions.dart';
import 'add_hub_panels.dart';

class AddHubScreen extends StatefulWidget {
  const AddHubScreen({super.key});

  @override
  State<AddHubScreen> createState() => _AddHubScreenState();
}

class _AddHubScreenState extends State<AddHubScreen> {
  String? _userId;

  /// Null while signed out.
  Stream<List<EventDraft>>? _drafts;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userId = context.watch<AuthService>().currentUser?.uid;
    if (userId == _userId) return;
    _userId = userId;
    _drafts = userId == null
        ? null
        : context.read<EventDraftService>().watchDrafts(userId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const SizedBox.shrink(),
        toolbarHeight: 0,
        elevation: 0,
        backgroundColor: scheme.surface,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SpotDetailUi.maxContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.all(
              SpotDetailUi.contentHorizontalPadding,
            ),
            children: [
              // The heading wraps beside iPhone Duo's status pill and the
              // panels start below it.
              AvoidReservedRegions(
                child: Text(
                  l10n.addHubHeading,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
              AvoidReservedRegions(
                child: Text(
                  l10n.addHubSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              AvoidReservedRegions(
                axis: Axis.vertical,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 640;
                    return AddHubPanelLayout(
                      equalHeight: isWide,
                      spotPanel: AddHubSpotPanel(
                        fillHeight: isWide,
                        onPressed: () => context.push('/spots/add'),
                      ),
                      eventPanel: AddHubEventPanel(
                        fillHeight: isWide,
                        onPressed: () => context.push('/events/add'),
                      ),
                    );
                  },
                ),
              ),
              if (_drafts != null)
                DraftsLink(
                  drafts: _drafts!,
                  onPressed: () => context.push('/profile/drafts'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
