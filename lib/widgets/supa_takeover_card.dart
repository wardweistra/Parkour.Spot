import 'package:material_ui/material_ui.dart';

import '../constants/spot_detail_ui.dart';
import '../l10n/app_localizations.dart';
import '../models/parkour_event.dart';
import '../services/url_service.dart';
import '../utils/event_live_phase.dart';
import '../utils/supa_takeover_links.dart';
import 'event_live_label.dart';

/// Link from an imported takeover to its challenges on SUPA Takeover. Looks
/// like the ParkourScore card, so partner links read the same way.
class SupaTakeoverCard extends StatelessWidget {
  const SupaTakeoverCard({super.key, required this.event, this.now});

  final ParkourEvent event;

  /// Overrides the clock, for tests.
  final DateTime? now;

  /// Close to SUPA Takeover's own page background.
  static const Color _logoBackground = Color(0xFF111111);

  @override
  Widget build(BuildContext context) {
    final link = event.supaTakeover;
    if (link == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final phase = eventLivePhase(event, now: now);
    final title = switch (phase) {
      EventLivePhase.upcoming => l10n.supaTakeoverCardUpcoming,
      EventLivePhase.live => l10n.supaTakeoverCardLive(link.challengeCount),
      EventLivePhase.finished => l10n.supaTakeoverCardFinished(
        link.challengeCount,
      ),
    };
    final radius = BorderRadius.circular(SpotDetailUi.surfaceRadius);

    return Semantics(
      button: true,
      link: true,
      label: title,
      excludeSemantics: true,
      child: Material(
        color: colors.primaryContainer.withValues(alpha: 0.15),
        borderRadius: radius,
        child: InkWell(
          onTap: () => UrlService.openHttpOrHttpsUrl(
            supaTakeoverUri(link, eventId: event.id).toString(),
            context,
          ),
          borderRadius: radius,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
            ),
            padding: SpotDetailUi.detailCardPadding,
            child: Row(
              children: [
                // SUPA Takeover's logo is white and purple, made for a dark
                // background, so it sits on a dark badge in both themes.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _logoBackground,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Image.asset(
                    'assets/images/events/supa-takeover-logo.png',
                    height: 30,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                ),
                if (phase == EventLivePhase.live) ...[
                  const SizedBox(width: 8),
                  EventLiveLabel(text: l10n.parkourScoreLiveLabel),
                ],
                const SizedBox(width: 8),
                Icon(
                  Icons.open_in_new,
                  size: 20,
                  color: colors.primary.withValues(alpha: 0.85),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
