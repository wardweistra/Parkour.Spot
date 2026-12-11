import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/rating.dart';
import '../utils/person_name.dart';

/// A rating as shown to people: "4" or "3.5".
String formatRaterScore(double rating) => rating == rating.roundToDouble()
    ? rating.toStringAsFixed(0)
    : rating.toStringAsFixed(1);

/// Rows of who rated a spot (avatar, name, score).
class SpotRaterList extends StatelessWidget {
  const SpotRaterList({
    super.key,
    required this.ratings,
    required this.onRaterTap,
    this.canOpenProfile,
    this.canRemove,
    this.onRemove,
  });

  final List<Rating> ratings;
  final ValueChanged<Rating> onRaterTap;

  /// Whether a rater's profile can be opened (see `ProfileLinkService`).
  /// Rows of raters whose profile can't be opened aren't tappable. When null,
  /// every named rater is.
  final bool Function(String userId)? canOpenProfile;

  /// Whether to show a remove button on a rater's row (admins). When null, no
  /// row has one.
  final bool Function(Rating rating)? canRemove;

  /// Called when the remove button on a row is pressed.
  final ValueChanged<Rating>? onRemove;

  @override
  Widget build(BuildContext context) {
    if (ratings.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < ratings.length; i++) ...[
          if (i > 0) const SizedBox(height: 4),
          SpotRaterListTile(
            rating: ratings[i],
            onTap: (canOpenProfile?.call(ratings[i].userId) ?? true)
                ? () => onRaterTap(ratings[i])
                : null,
            onRemove:
                (onRemove != null && (canRemove?.call(ratings[i]) ?? false))
                ? () => onRemove!(ratings[i])
                : null,
          ),
        ],
      ],
    );
  }
}

class SpotRaterListTile extends StatelessWidget {
  const SpotRaterListTile({
    super.key,
    required this.rating,
    this.onTap,
    this.onRemove,
  });

  final Rating rating;

  /// Opens the rater's profile; null when it can't be opened.
  final VoidCallback? onTap;

  /// Removes the rating; null hides the remove button.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    // No name (none set, or a deleted account): "Someone", no profile link.
    final name = knownPersonName(rating.displayName);
    final label =
        name ?? AppLocalizations.of(context)!.communityStreamAnonymousActor;
    final photo = rating.photoURL?.trim();
    final scoreLabel = formatRaterScore(rating.rating);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: name == null ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: cs.surfaceContainerHighest,
                  backgroundImage: (photo != null && photo.isNotEmpty)
                      ? NetworkImage(photo)
                      : null,
                  child: (photo == null || photo.isEmpty)
                      ? (name == null
                            ? Icon(Icons.person, color: cs.onSurfaceVariant)
                            : Text(
                                name[0].toUpperCase(),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.star, size: 18, color: Colors.amber.shade700),
                const SizedBox(width: 4),
                Text(
                  scoreLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (onRemove != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: AppLocalizations.of(context)!
                        .spotDetailRemoveRaterRating,
                    color: cs.error,
                    visualDensity: VisualDensity.compact,
                    onPressed: onRemove,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
