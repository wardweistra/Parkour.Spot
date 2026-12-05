import 'package:material_ui/material_ui.dart';

import '../constants/spot_detail_ui.dart';
import '../l10n/app_localizations.dart';
import '../models/parkour_event.dart';
import '../services/url_service.dart';
import '../utils/parkour_score_links.dart';

/// Link to an event's scores on ParkourScore. One ID makes the whole card the
/// link; several IDs list one row per competition.
class ParkourScoreCard extends StatelessWidget {
  const ParkourScoreCard({super.key, required this.event, this.now});

  final ParkourEvent event;

  /// Overrides the clock, for tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final ids = parkourScoreIdsOf(event);
    if (ids.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final phase = parkourScorePhase(event, now: now);
    final title = switch (phase) {
      ParkourScorePhase.upcoming => l10n.parkourScoreCardUpcoming,
      ParkourScorePhase.live => l10n.parkourScoreCardLive,
      ParkourScorePhase.finished => l10n.parkourScoreCardFinished,
    };
    final single = ids.length == 1;
    final radius = BorderRadius.circular(SpotDetailUi.surfaceRadius);

    void open(String id) => UrlService.openHttpOrHttpsUrl(
      parkourScoreEventUri(id, eventId: event.id).toString(),
      context,
    );

    final header = Row(
      children: [
        // ParkourScore's own mark, so the card reads as their link at a glance.
        SizedBox(
          width: 28,
          child: Image.asset(
            'assets/images/events/parkourscore-medal.png',
            height: 32,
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
        if (phase == ParkourScorePhase.live) ...[
          const SizedBox(width: 8),
          _LiveLabel(text: l10n.parkourScoreLiveLabel),
        ],
        if (single) ...[
          const SizedBox(width: 8),
          Icon(
            Icons.open_in_new,
            size: 20,
            color: colors.primary.withValues(alpha: 0.85),
          ),
        ],
      ],
    );

    final body = single
        ? Padding(padding: SpotDetailUi.detailCardPadding, child: header)
        : Padding(
            padding: SpotDetailUi.detailCardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                const SizedBox(height: 8),
                for (var i = 0; i < ids.length; i++)
                  _CompetitionRow(
                    label: l10n.parkourScoreCompetitionLabel(i + 1),
                    semanticsLabel:
                        '$title, '
                        '${l10n.parkourScoreCompetitionLabel(i + 1)}',
                    onTap: () => open(ids[i]),
                  ),
              ],
            ),
          );

    final card = Material(
      color: colors.primaryContainer.withValues(alpha: 0.15),
      borderRadius: radius,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
        ),
        child: single
            ? InkWell(
                onTap: () => open(ids.single),
                borderRadius: radius,
                child: body,
              )
            : body,
      ),
    );

    return single
        ? Semantics(
            button: true,
            link: true,
            label: title,
            excludeSemantics: true,
            child: card,
          )
        : card;
  }
}

class _CompetitionRow extends StatelessWidget {
  const _CompetitionRow({
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
  });

  final String label;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      link: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            // Lines the row text up with the header text after its icon.
            padding: const EdgeInsets.only(left: 38),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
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

class _LiveLabel extends StatelessWidget {
  const _LiveLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: colors.onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
