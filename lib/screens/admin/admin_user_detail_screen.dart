import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/event_interest.dart';
import '../../models/spot_check_in.dart';
import '../../models/spot_training_plan.dart';
import '../../models/user.dart' as app_user;
import '../../services/admin_user_activity_service.dart';
import '../../services/auth_service.dart';
import '../../services/user_management_service.dart';
import '../../widgets/page_scaffold.dart';
import 'admin_user_widgets.dart';

/// Admin page for one user: profile, counts, permissions, feature access,
/// and what they have done (ratings, public sessions, event RSVPs).
class AdminUserDetailScreen extends StatefulWidget {
  const AdminUserDetailScreen({
    super.key,
    required this.userId,
    this.activityService,
  });

  final String userId;

  /// Injected in tests; defaults to a Firestore-backed service.
  final AdminUserActivityService? activityService;

  @override
  State<AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

/// Load state for one independently fetched section.
class _SectionLoad<T> {
  const _SectionLoad.loading() : data = null, failed = false, loading = true;
  const _SectionLoad.done(T this.data) : failed = false, loading = false;
  const _SectionLoad.failed() : data = null, failed = true, loading = false;

  final T? data;
  final bool failed;
  final bool loading;
}

class _AdminUserDetailScreenState extends State<AdminUserDetailScreen> {
  late final AdminUserActivityService _activity =
      widget.activityService ?? AdminUserActivityService();

  _SectionLoad<List<AdminUserRating>> _ratings = const _SectionLoad.loading();
  _SectionLoad<AdminUserSessions> _sessions = const _SectionLoad.loading();
  _SectionLoad<AdminUserRsvps> _rsvps = const _SectionLoad.loading();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final service = context.read<UserManagementService>();
      service.loadUser(widget.userId);
      service.loadUserStats(widget.userId);
    });
    _loadRatings();
    _loadSessions();
    _loadRsvps();
  }

  Future<void> _loadRatings() => _load(
    _activity.fetchRatings(widget.userId),
    (load) => _ratings = load,
    'ratings',
  );

  Future<void> _loadSessions() => _load(
    _activity.fetchPublicSessions(widget.userId),
    (load) => _sessions = load,
    'sessions',
  );

  Future<void> _loadRsvps() => _load(
    _activity.fetchEventRsvps(widget.userId),
    (load) => _rsvps = load,
    'event RSVPs',
  );

  Future<void> _load<T>(
    Future<T> future,
    void Function(_SectionLoad<T> load) assign,
    String label,
  ) async {
    setState(() => assign(_SectionLoad<T>.loading()));
    try {
      final data = await future;
      if (!mounted) return;
      setState(() => assign(_SectionLoad<T>.done(data)));
    } catch (e, stackTrace) {
      debugPrint('AdminUserDetailScreen: failed to load $label: $e');
      debugPrint('$stackTrace');
      if (!mounted) return;
      setState(() => assign(_SectionLoad<T>.failed()));
    }
  }

  Future<void> _refreshAll() async {
    final service = context.read<UserManagementService>();
    await Future.wait([
      service.loadUser(widget.userId, forceRefresh: true),
      service.loadUserStats(widget.userId, forceRefresh: true),
      _loadRatings(),
      _loadSessions(),
      _loadRsvps(),
    ]);
  }

  void _goBack() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      context.go('/admin/users');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = context.select<AuthService, bool>((s) => s.isAdmin);
    if (!isAdmin) {
      return PageScaffold(
        title: 'User',
        onBack: _goBack,
        scrollable: false,
        body: const Center(child: Text('Administrator access required')),
      );
    }

    return Consumer<UserManagementService>(
      builder: (context, service, _) {
        final user = service.userById(widget.userId);
        final title = user == null ? 'User' : _displayName(user);
        final refreshAction = IconButton(
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh),
          onPressed: _refreshAll,
        );

        if (user == null) {
          final error = service.userError(widget.userId);
          return PageScaffold(
            title: title,
            onBack: _goBack,
            actions: [refreshAction],
            scrollable: false,
            body: Center(
              child: error == null
                  ? const CircularProgressIndicator()
                  : _InlineError(
                      message: error,
                      onRetry: () =>
                          service.loadUser(widget.userId, forceRefresh: true),
                    ),
            ),
          );
        }

        final account = _AccountColumn(user: user, service: service);
        final activity = _ActivityColumn(
          ratings: _ratings,
          sessions: _sessions,
          rsvps: _rsvps,
          onRetryRatings: _loadRatings,
          onRetrySessions: _loadSessions,
          onRetryRsvps: _loadRsvps,
        );

        return PageScaffold(
          title: title,
          onBack: _goBack,
          actions: [refreshAction],
          scrollable: false,
          padding: EdgeInsets.zero,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              return RefreshIndicator(
                onRefresh: _refreshAll,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(width: 380, child: account),
                            const SizedBox(width: 32),
                            Expanded(child: activity),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            account,
                            const SizedBox(height: 32),
                            activity,
                          ],
                        ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

String _displayName(app_user.User user) {
  final name = user.displayName?.trim();
  return name != null && name.isNotEmpty ? name : user.email;
}

// ---------------------------------------------------------------------------
// Account column: identity, counts, permissions, feature access.
// ---------------------------------------------------------------------------

class _AccountColumn extends StatelessWidget {
  const _AccountColumn({required this.user, required this.service});

  final app_user.User user;
  final UserManagementService service;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _IdentityHeader(user: user),
        const SizedBox(height: 28),
        const _SectionHeading(title: 'Activity'),
        _StatsRow(userId: user.id, service: service),
        const SizedBox(height: 28),
        const _SectionHeading(title: 'Permissions'),
        _ModeratorSwitch(user: user, service: service),
        const SizedBox(height: 28),
        const _SectionHeading(title: 'Feature access'),
        _FeatureAccessSection(
          user: user,
          userService: service,
          updatingFeatureAccess: service.isUpdatingFeatureAccess(user.id),
        ),
      ],
    );
  }
}

class _IdentityHeader extends StatelessWidget {
  const _IdentityHeader({required this.user});

  final app_user.User user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final profilePath = adminProfilePathForUser(user);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminUserAvatar(user: user, radius: 32),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                _displayName(user),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 2),
              SelectableText(user.email, style: muted),
              if (user.createdAt != null) ...[
                const SizedBox(height: 2),
                Text('Joined ${_formatDate(user.createdAt!)}', style: muted),
              ],
              if (user.isAdmin || user.isModerator) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (user.isAdmin)
                      _RoleChip(
                        label: 'Admin',
                        background: scheme.primaryContainer,
                        foreground: scheme.onPrimaryContainer,
                      ),
                    if (user.isModerator)
                      _RoleChip(
                        label: 'Moderator',
                        background: scheme.tertiaryContainer,
                        foreground: scheme.onTertiaryContainer,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 4),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => context.push(profilePath),
                icon: const Icon(Icons.person_outline, size: 18),
                label: const Text('Public profile'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.userId, required this.service});

  final String userId;
  final UserManagementService service;

  @override
  Widget build(BuildContext context) {
    final stats = service.getStats(userId);
    if (service.isLoadingStats(userId) && stats == null) {
      return const _LoadingRow();
    }
    if (service.statsError(userId) != null && stats == null) {
      return _InlineError(
        message: service.statsError(userId)!,
        onRetry: () => service.loadUserStats(userId, forceRefresh: true),
      );
    }
    if (stats == null) {
      return _InlineError(
        message: 'No statistics available.',
        retryLabel: 'Load stats',
        onRetry: () => service.loadUserStats(userId, forceRefresh: true),
      );
    }
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            label: 'Spots created',
            value: stats.spotsCreated,
            icon: Icons.place_outlined,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(
            label: 'Spot reports',
            value: stats.spotReports,
            icon: Icons.flag_outlined,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(
            label: 'Ratings',
            value: stats.ratings,
            icon: Icons.star_outline,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: scheme.surfaceContainerHigh,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            '$value',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeratorSwitch extends StatelessWidget {
  const _ModeratorSwitch({required this.user, required this.service});

  final app_user.User user;
  final UserManagementService service;

  Future<void> _toggle(BuildContext context, bool value) async {
    final messenger = ScaffoldMessenger.of(context);
    final name = _displayName(user);
    final success = await service.updateModeratorStatus(user.id, value);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          !success
              ? 'Failed to update moderator status'
              : value
              ? 'Moderator access granted to $name'
              : 'Moderator access removed from $name',
        ),
        backgroundColor: !success
            ? Colors.red
            : value
            ? Colors.green
            : Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final updating = service.isUpdatingModerator(user.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          value: user.isModerator,
          title: const Text('Moderator access'),
          subtitle: const Text(
            'Allow this user to manage spot reports and moderation tools.',
          ),
          secondary: const Icon(Icons.security),
          contentPadding: EdgeInsets.zero,
          onChanged: updating ? null : (value) => _toggle(context, value),
        ),
        if (updating) const LinearProgressIndicator(minHeight: 2),
      ],
    );
  }
}

class _FeatureAccessSection extends StatefulWidget {
  const _FeatureAccessSection({
    required this.user,
    required this.userService,
    required this.updatingFeatureAccess,
  });

  final app_user.User user;
  final UserManagementService userService;
  final bool updatingFeatureAccess;

  @override
  State<_FeatureAccessSection> createState() => _FeatureAccessSectionState();
}

class _FeatureAccessSectionState extends State<_FeatureAccessSection> {
  final TextEditingController _newFeatureController = TextEditingController();
  final Map<String, bool> _localFeatureAccess = {};

  @override
  void initState() {
    super.initState();
    _syncLocalFeatureAccess();
  }

  @override
  void didUpdateWidget(_FeatureAccessSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.id != widget.user.id ||
        !_mapsEqual(oldWidget.user.featureAccess, widget.user.featureAccess)) {
      _syncLocalFeatureAccess();
    }
  }

  bool _mapsEqual(Map<String, bool>? a, Map<String, bool>? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  void _syncLocalFeatureAccess() {
    _localFeatureAccess.clear();
    if (widget.user.featureAccess != null) {
      _localFeatureAccess.addAll(widget.user.featureAccess!);
    }
  }

  @override
  void dispose() {
    _newFeatureController.dispose();
    super.dispose();
  }

  Future<void> _updateFeatureAccess(String featureName, bool hasAccess) async {
    final messenger = ScaffoldMessenger.of(context);
    final bool success = await widget.userService.updateFeatureAccess(
      widget.user.id,
      featureName,
      hasAccess,
    );
    if (!mounted) return;

    if (success) {
      setState(() => _localFeatureAccess[featureName] = hasAccess);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            hasAccess
                ? 'Access granted to "$featureName"'
                : 'Access removed from "$featureName"',
          ),
          backgroundColor: hasAccess ? Colors.green : Colors.orange,
        ),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Failed to update feature access'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _removeFeatureAccess(String featureName) async {
    final messenger = ScaffoldMessenger.of(context);
    final bool success = await widget.userService.updateFeatureAccess(
      widget.user.id,
      featureName,
      false,
    );
    if (!mounted) return;

    if (success) {
      setState(() => _localFeatureAccess.remove(featureName));
      messenger.showSnackBar(
        SnackBar(
          content: Text('Removed "$featureName" access'),
          backgroundColor: Colors.orange,
        ),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Failed to remove feature access'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _addFeatureAccess() async {
    final messenger = ScaffoldMessenger.of(context);
    final featureName = _newFeatureController.text.trim();
    if (featureName.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Please enter a feature name'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_localFeatureAccess.containsKey(featureName)) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Feature already exists'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final bool success = await widget.userService.updateFeatureAccess(
      widget.user.id,
      featureName,
      true,
    );
    if (!mounted) return;

    if (success) {
      setState(() => _localFeatureAccess[featureName] = true);
      _newFeatureController.clear();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Added "$featureName" access'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Failed to add feature access'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.updatingFeatureAccess) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16.0),
        child: LinearProgressIndicator(minHeight: 2),
      );
    }

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_localFeatureAccess.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'No feature access configured',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          _ListCard(
            children: [
              for (final entry in _localFeatureAccess.entries)
                ListTile(
                  title: Text(entry.key),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: entry.value,
                        onChanged: (value) =>
                            _updateFeatureAccess(entry.key, value),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Remove feature access',
                        onPressed: () => _removeFeatureAccess(entry.key),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newFeatureController,
                decoration: const InputDecoration(
                  labelText: 'Feature name',
                  hintText: 'e.g., spotLists',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onSubmitted: (_) => _addFeatureAccess(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Add feature access',
              onPressed: _addFeatureAccess,
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Activity column: ratings, public sessions, event RSVPs.
// ---------------------------------------------------------------------------

class _ActivityColumn extends StatelessWidget {
  const _ActivityColumn({
    required this.ratings,
    required this.sessions,
    required this.rsvps,
    required this.onRetryRatings,
    required this.onRetrySessions,
    required this.onRetryRsvps,
  });

  final _SectionLoad<List<AdminUserRating>> ratings;
  final _SectionLoad<AdminUserSessions> sessions;
  final _SectionLoad<AdminUserRsvps> rsvps;
  final VoidCallback onRetryRatings;
  final VoidCallback onRetrySessions;
  final VoidCallback onRetryRsvps;

  @override
  Widget build(BuildContext context) {
    final sessionData = sessions.data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(title: 'Ratings', count: ratings.data?.length),
        _sectionBody(
          load: ratings,
          errorMessage: 'Unable to load ratings',
          onRetry: onRetryRatings,
          isEmpty: (data) => data.isEmpty,
          emptyMessage: 'No ratings yet.',
          build: (data) => _ExpandableListCard(
            itemCount: data.length,
            itemBuilder: (context, i) => _RatingRow(entry: data[i]),
          ),
        ),
        const SizedBox(height: 32),
        _SectionHeading(
          title: 'Check-ins and training plans',
          count: sessionData == null
              ? null
              : sessionData.upcomingPlans.length +
                    sessionData.recentCheckIns.length,
          caption:
              'Public only: upcoming plans and check-ins from the last '
              '${adminRecentCheckInWindow.inDays} days, as shown on spots and '
              'in Activity.',
        ),
        _sectionBody(
          load: sessions,
          errorMessage: 'Unable to load check-ins and training plans',
          onRetry: onRetrySessions,
          isEmpty: (data) => data.isEmpty,
          emptyMessage: 'No public check-ins or plans right now.',
          build: (data) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (data.upcomingPlans.isNotEmpty) ...[
                _GroupLabel('Upcoming plans', data.upcomingPlans.length),
                _ExpandableListCard(
                  itemCount: data.upcomingPlans.length,
                  itemBuilder: (context, i) =>
                      _PlanRow(plan: data.upcomingPlans[i]),
                ),
              ],
              if (data.upcomingPlans.isNotEmpty &&
                  data.recentCheckIns.isNotEmpty)
                const SizedBox(height: 16),
              if (data.recentCheckIns.isNotEmpty) ...[
                _GroupLabel('Recent check-ins', data.recentCheckIns.length),
                _ExpandableListCard(
                  itemCount: data.recentCheckIns.length,
                  itemBuilder: (context, i) =>
                      _CheckInRow(checkIn: data.recentCheckIns[i]),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 32),
        _SectionHeading(title: 'Event RSVPs', count: rsvps.data?.length),
        _sectionBody(
          load: rsvps,
          errorMessage: 'Unable to load event RSVPs',
          onRetry: onRetryRsvps,
          isEmpty: (data) => data.isEmpty,
          emptyMessage: 'No Going or Interested RSVPs.',
          build: (data) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (data.upcoming.isNotEmpty) ...[
                _GroupLabel('Upcoming', data.upcoming.length),
                _ExpandableListCard(
                  itemCount: data.upcoming.length,
                  itemBuilder: (context, i) => _RsvpRow(rsvp: data.upcoming[i]),
                ),
              ],
              if (data.upcoming.isNotEmpty && data.past.isNotEmpty)
                const SizedBox(height: 16),
              if (data.past.isNotEmpty) ...[
                _GroupLabel('Past', data.past.length),
                _ExpandableListCard(
                  itemCount: data.past.length,
                  itemBuilder: (context, i) => _RsvpRow(rsvp: data.past[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionBody<T>({
    required _SectionLoad<T> load,
    required String errorMessage,
    required VoidCallback onRetry,
    required bool Function(T data) isEmpty,
    required String emptyMessage,
    required Widget Function(T data) build,
  }) {
    if (load.loading) return const _LoadingRow();
    if (load.failed) {
      return _InlineError(message: errorMessage, onRetry: onRetry);
    }
    final data = load.data as T;
    if (isEmpty(data)) return _EmptyLine(emptyMessage);
    return build(data);
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.entry});

  final AdminUserRating entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final score = entry.rating.rating;
    final filled = score.round().clamp(0, 5);
    final ratedAt = entry.ratedAt;
    final edited =
        entry.rating.updatedAt != null &&
        entry.rating.createdAt != null &&
        entry.rating.updatedAt!.isAfter(entry.rating.createdAt!);

    return _LinkRow(
      title: entry.spotName ?? 'Spot unavailable',
      titleMuted: entry.spotName == null,
      onTap: () => context.push('/spot/${entry.rating.spotId}'),
      subtitle: Row(
        children: [
          Semantics(
            label: '$filled out of 5 stars',
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 1; i <= 5; i++)
                    Icon(
                      i <= filled ? Icons.star : Icons.star_border,
                      size: 16,
                      color: i <= filled
                          ? Colors.amber.shade700
                          : scheme.outline,
                    ),
                ],
              ),
            ),
          ),
          if (ratedAt != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${_formatDate(ratedAt)}${edited ? ' (edited)' : ''}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.plan});

  final SpotTrainingPlan plan;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return _LinkRow(
      icon: Icons.event_outlined,
      title: _spotTitle(plan.spotName),
      titleMuted: _isBlank(plan.spotName),
      onTap: () => context.push('/spot/${plan.spotId}'),
      subtitle: _SessionSubtitle(
        when: _formatRange(plan.plannedStartAt, plan.plannedEndAt),
        comment: plan.comment,
      ),
      badge: plan.contains(now) ? 'Now' : null,
    );
  }
}

class _CheckInRow extends StatelessWidget {
  const _CheckInRow({required this.checkIn});

  final SpotCheckIn checkIn;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return _LinkRow(
      icon: Icons.where_to_vote_outlined,
      title: _spotTitle(checkIn.spotName),
      titleMuted: _isBlank(checkIn.spotName),
      onTap: () => context.push('/spot/${checkIn.spotId}'),
      subtitle: _SessionSubtitle(
        when: _formatRange(checkIn.checkedInAt, checkIn.expectedEndAt),
        comment: checkIn.comment,
      ),
      badge: checkIn.isActiveAt(now) ? 'Here now' : null,
    );
  }
}

class _SessionSubtitle extends StatelessWidget {
  const _SessionSubtitle({required this.when, this.comment});

  final String when;
  final String? comment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final note = comment?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(when, style: style),
        if (note != null && note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '“$note”',
              style: theme.textTheme.bodySmall,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}

class _RsvpRow extends StatelessWidget {
  const _RsvpRow({required this.rsvp});

  final AdminUserEventRsvp rsvp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final event = rsvp.event;
    final start = rsvp.startAt;
    final place = [
      event?.effectiveCity,
      event?.effectiveCountryCode,
    ].whereType<String>().where((s) => s.trim().isNotEmpty).join(', ');
    final details = [
      if (start != null) _formatDate(start),
      if (place.isNotEmpty) place,
    ].join(' · ');
    final going = rsvp.interest.status == EventInterestStatus.going;

    return _LinkRow(
      title: event?.title ?? 'Event unavailable',
      titleMuted: event == null,
      onTap: () => context.push('/event/${rsvp.interest.eventId}'),
      subtitle: details.isEmpty
          ? null
          : Text(
              details,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
      status: _RsvpStatus(going: going),
    );
  }
}

class _RsvpStatus extends StatelessWidget {
  const _RsvpStatus({required this.going});

  final bool going;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = going ? scheme.primary : scheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(going ? Icons.check_circle : Icons.star, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          going ? 'Going' : 'Interested',
          style: theme.textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared building blocks.
// ---------------------------------------------------------------------------

/// Tappable row that opens a spot or event.
class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.titleMuted = false,
    this.badge,
    this.status,
  });

  final String title;
  final VoidCallback onTap;
  final Widget? subtitle;
  final IconData? icon;
  final bool titleMuted;

  /// Short live-state label, e.g. "Here now".
  final String? badge;

  /// Trailing status shown before the chevron, e.g. Going / Interested.
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: titleMuted ? scheme.onSurfaceVariant : null,
                          fontStyle: titleMuted ? FontStyle.italic : null,
                        ),
                      ),
                      if (badge != null) _LiveBadge(label: badge!),
                    ],
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    subtitle!,
                  ],
                ],
              ),
            ),
            if (status != null) ...[
              const SizedBox(width: 12),
              Padding(padding: const EdgeInsets.only(top: 2), child: status),
            ],
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: scheme.onPrimaryContainer),
      ),
    );
  }
}

/// Card of rows separated by hairlines; shows [initialCount] until expanded.
class _ExpandableListCard extends StatefulWidget {
  const _ExpandableListCard({
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  static const int initialCount = 10;

  @override
  State<_ExpandableListCard> createState() => _ExpandableListCardState();
}

class _ExpandableListCardState extends State<_ExpandableListCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final total = widget.itemCount;
    final visible = _expanded
        ? total
        : total.clamp(0, _ExpandableListCard.initialCount);
    final hidden = total - visible;
    return _ListCard(
      children: [
        for (var i = 0; i < visible; i++) widget.itemBuilder(context, i),
        if (hidden > 0)
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: const RoundedRectangleBorder(),
            ),
            onPressed: () => setState(() => _expanded = true),
            icon: const Icon(Icons.expand_more),
            label: Text('Show $hidden more'),
          ),
      ],
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.count, this.caption});

  final String title;
  final int? count;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: title),
                if (count != null)
                  TextSpan(
                    text: '  $count',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(
              caption!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label, this.count);

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        '$label · $count',
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _LoadingRow extends StatelessWidget {
  const _LoadingRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      message,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({
    required this.message,
    required this.onRetry,
    this.retryLabel = 'Retry',
  });

  final String message;
  final VoidCallback onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh, size: 18),
          label: Text(retryLabel),
        ),
      ],
    );
  }
}

String _spotTitle(String? name) =>
    _isBlank(name) ? 'Spot unavailable' : name!.trim();

bool _isBlank(String? value) => value == null || value.trim().isEmpty;

String _formatDate(DateTime date) => DateFormat.yMMMd().format(date.toLocal());

/// "Sat, Dec 12, 2026 · 14:00–16:00", or two full stamps across midnight.
String _formatRange(DateTime start, DateTime end) {
  final s = start.toLocal();
  final e = end.toLocal();
  final day = DateFormat.yMMMEd().format(s);
  final time = DateFormat.Hm();
  final sameDay = s.year == e.year && s.month == e.month && s.day == e.day;
  if (sameDay) return '$day · ${time.format(s)}–${time.format(e)}';
  return '$day ${time.format(s)} – '
      '${DateFormat.MMMEd().format(e)} ${time.format(e)}';
}
