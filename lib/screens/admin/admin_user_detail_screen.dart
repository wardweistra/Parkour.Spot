import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/event_interest.dart';
import '../../models/parkour_event.dart';
import '../../models/spot.dart';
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

  _SectionLoad<List<Spot>> _createdSpots = const _SectionLoad.loading();
  _SectionLoad<List<AdminUserRating>> _ratings = const _SectionLoad.loading();
  _SectionLoad<AdminUserSessions> _sessions = const _SectionLoad.loading();
  _SectionLoad<AdminUserEvents> _createdEvents = const _SectionLoad.loading();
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
    _loadCreatedSpots();
    _loadRatings();
    _loadSessions();
    _loadCreatedEvents();
    _loadRsvps();
  }

  Future<void> _loadCreatedSpots() => _load(
    _activity.fetchCreatedSpots(widget.userId),
    (load) => _createdSpots = load,
    'created spots',
  );

  Future<void> _loadCreatedEvents() => _load(
    _activity.fetchCreatedEvents(widget.userId),
    (load) => _createdEvents = load,
    'created events',
  );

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
      _loadCreatedSpots(),
      _loadRatings(),
      _loadSessions(),
      _loadCreatedEvents(),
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
        final activity = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SpotsGroup(
              userId: user.id,
              service: service,
              created: _createdSpots,
              ratings: _ratings,
              sessions: _sessions,
              onRetryCreated: _loadCreatedSpots,
              onRetryRatings: _loadRatings,
              onRetrySessions: _loadSessions,
            ),
            const SizedBox(height: 48),
            _EventsGroup(
              created: _createdEvents,
              rsvps: _rsvps,
              onRetryCreated: _loadCreatedEvents,
              onRetryRsvps: _loadRsvps,
            ),
          ],
        );

        return PageScaffold(
          title: title,
          onBack: _goBack,
          actions: [refreshAction],
          scrollable: false,
          padding: EdgeInsets.zero,
          body: LayoutBuilder(
            builder: (context, constraints) {
              Widget scrolling(Widget child, EdgeInsets padding) {
                return RefreshIndicator(
                  onRefresh: _refreshAll,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: padding,
                    child: child,
                  ),
                );
              }

              if (constraints.maxWidth < 900) {
                return scrolling(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [account, const SizedBox(height: 40), activity],
                  ),
                  const EdgeInsets.fromLTRB(16, 16, 16, 32),
                );
              }
              // Wide: the account rail stays in view while activity scrolls.
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 396,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 0, 32),
                      child: account,
                    ),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    child: scrolling(
                      activity,
                      const EdgeInsets.fromLTRB(0, 16, 16, 32),
                    ),
                  ),
                ],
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
// Account column: identity, permissions, feature access.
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
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
// Activity: everything about spots, then everything about events.
// ---------------------------------------------------------------------------

/// Created spots, ratings, and public check-ins / training plans.
class _SpotsGroup extends StatelessWidget {
  const _SpotsGroup({
    required this.userId,
    required this.service,
    required this.created,
    required this.ratings,
    required this.sessions,
    required this.onRetryCreated,
    required this.onRetryRatings,
    required this.onRetrySessions,
  });

  final String userId;
  final UserManagementService service;
  final _SectionLoad<List<Spot>> created;
  final _SectionLoad<List<AdminUserRating>> ratings;
  final _SectionLoad<AdminUserSessions> sessions;
  final VoidCallback onRetryCreated;
  final VoidCallback onRetryRatings;
  final VoidCallback onRetrySessions;

  @override
  Widget build(BuildContext context) {
    final sessionData = sessions.data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GroupHeader(
          icon: Icons.place_outlined,
          title: 'Spots',
          summary: _SpotReportsSummary(userId: userId, service: service),
        ),
        _SectionHeading(title: 'Created', count: created.data?.length),
        _sectionBody(
          load: created,
          errorMessage: 'Unable to load created spots',
          onRetry: onRetryCreated,
          isEmpty: (data) => data.isEmpty,
          emptyMessage: 'No spots created.',
          build: (data) => _ExpandableListCard(
            itemCount: data.length,
            itemBuilder: (context, i) => _CreatedSpotRow(spot: data[i]),
          ),
        ),
        const _SectionGap(),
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
        const _SectionGap(),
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
          build: (data) => _SplitLists(
            firstLabel: 'Upcoming plans',
            first: [for (final p in data.upcomingPlans) _PlanRow(plan: p)],
            secondLabel: 'Recent check-ins',
            second: [
              for (final c in data.recentCheckIns) _CheckInRow(checkIn: c),
            ],
          ),
        ),
      ],
    );
  }
}

/// Created events and Going / Interested RSVPs.
class _EventsGroup extends StatelessWidget {
  const _EventsGroup({
    required this.created,
    required this.rsvps,
    required this.onRetryCreated,
    required this.onRetryRsvps,
  });

  final _SectionLoad<AdminUserEvents> created;
  final _SectionLoad<AdminUserRsvps> rsvps;
  final VoidCallback onRetryCreated;
  final VoidCallback onRetryRsvps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _GroupHeader(icon: Icons.event_outlined, title: 'Events'),
        _SectionHeading(title: 'Created', count: created.data?.length),
        _sectionBody(
          load: created,
          errorMessage: 'Unable to load created events',
          onRetry: onRetryCreated,
          isEmpty: (data) => data.isEmpty,
          emptyMessage: 'No events created.',
          build: (data) => _SplitLists(
            firstLabel: 'Upcoming',
            first: [for (final e in data.upcoming) _CreatedEventRow(event: e)],
            secondLabel: 'Past',
            second: [for (final e in data.past) _CreatedEventRow(event: e)],
          ),
        ),
        const _SectionGap(),
        _SectionHeading(title: 'RSVPs', count: rsvps.data?.length),
        _sectionBody(
          load: rsvps,
          errorMessage: 'Unable to load event RSVPs',
          onRetry: onRetryRsvps,
          isEmpty: (data) => data.isEmpty,
          emptyMessage: 'No Going or Interested RSVPs.',
          build: (data) => _SplitLists(
            firstLabel: 'Upcoming',
            first: [for (final r in data.upcoming) _RsvpRow(rsvp: r)],
            secondLabel: 'Past',
            second: [for (final r in data.past) _RsvpRow(rsvp: r)],
          ),
        ),
      ],
    );
  }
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

/// "3 spot reports submitted": the one spot count without a list here.
class _SpotReportsSummary extends StatelessWidget {
  const _SpotReportsSummary({required this.userId, required this.service});

  final String userId;
  final UserManagementService service;

  @override
  Widget build(BuildContext context) {
    final stats = service.getStats(userId);
    if (stats == null) {
      if (service.statsError(userId) == null) return const SizedBox.shrink();
      return _InlineError(
        message: 'Unable to count spot reports',
        onRetry: () => service.loadUserStats(userId, forceRefresh: true),
      );
    }
    final n = stats.spotReports;
    final theme = Theme.of(context);
    return Text(
      n == 1 ? '1 spot report submitted' : '$n spot reports submitted',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Two labelled cards (e.g. Upcoming / Past); a side with no rows is left out.
class _SplitLists extends StatelessWidget {
  const _SplitLists({
    required this.firstLabel,
    required this.first,
    required this.secondLabel,
    required this.second,
  });

  final String firstLabel;
  final List<Widget> first;
  final String secondLabel;
  final List<Widget> second;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (first.isNotEmpty) ...[
          _GroupLabel(firstLabel, first.length),
          _ExpandableListCard(
            itemCount: first.length,
            itemBuilder: (context, i) => first[i],
          ),
        ],
        if (first.isNotEmpty && second.isNotEmpty) const SizedBox(height: 16),
        if (second.isNotEmpty) ...[
          _GroupLabel(secondLabel, second.length),
          _ExpandableListCard(
            itemCount: second.length,
            itemBuilder: (context, i) => second[i],
          ),
        ],
      ],
    );
  }
}

class _CreatedSpotRow extends StatelessWidget {
  const _CreatedSpotRow({required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final place = _joinPlace(spot.city, spot.countryCode);
    final details = [
      if (spot.createdAt != null) 'Added ${_formatDate(spot.createdAt!)}',
      if (place.isNotEmpty) place,
    ].join(' · ');
    final name = spot.name.trim();
    return _LinkRow(
      title: name.isEmpty ? 'Unnamed spot' : name,
      titleMuted: name.isEmpty,
      onTap: () => context.push('/spot/${spot.id}'),
      badges: [
        if (spot.hidden) const _Badge(label: 'Hidden'),
        if (spot.duplicateOf != null) const _Badge(label: 'Duplicate'),
      ],
      subtitle: details.isEmpty
          ? null
          : Text(
              details,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
    );
  }
}

class _CreatedEventRow extends StatelessWidget {
  const _CreatedEventRow({required this.event});

  final ParkourEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final place = _joinPlace(event.effectiveCity, event.effectiveCountryCode);
    final details = [
      _formatDate(event.startAt),
      if (place.isNotEmpty) place,
    ].join(' · ');
    return _LinkRow(
      title: event.title,
      onTap: () => context.push('/event/${event.id}'),
      badges: [
        if (event.needsModeratorReview) const _Badge(label: 'In review'),
        if (event.duplicateOf != null) const _Badge(label: 'Duplicate'),
      ],
      subtitle: Text(
        details,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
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
      badges: [if (plan.contains(now)) const _Badge(label: 'Now', live: true)],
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
      badges: [
        if (checkIn.isActiveAt(now))
          const _Badge(label: 'Here now', live: true),
      ],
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
    final place = _joinPlace(event?.effectiveCity, event?.effectiveCountryCode);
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
    this.badges = const [],
    this.status,
  });

  final String title;
  final VoidCallback onTap;
  final Widget? subtitle;
  final IconData? icon;
  final bool titleMuted;

  /// Short state labels after the title, e.g. "Here now" or "Hidden".
  final List<_Badge> badges;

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
                      ...badges,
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

/// Small state label. [live] tints it for something happening now; the
/// default is neutral, for moderation states like Hidden or In review.
class _Badge extends StatelessWidget {
  const _Badge({required this.label, this.live = false});

  final String label;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: live ? scheme.primaryContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: live ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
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

/// Top-level heading for the Spots and Events groups.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.icon, required this.title, this.summary});

  final IconData icon;
  final String title;
  final Widget? summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 24, color: scheme.primary),
              const SizedBox(width: 10),
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (summary != null) ...[const SizedBox(height: 4), summary!],
          const SizedBox(height: 12),
          const Divider(height: 1),
        ],
      ),
    );
  }
}

class _SectionGap extends StatelessWidget {
  const _SectionGap();

  @override
  Widget build(BuildContext context) => const SizedBox(height: 28);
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
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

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
          label: const Text('Retry'),
        ),
      ],
    );
  }
}

String _spotTitle(String? name) =>
    _isBlank(name) ? 'Spot unavailable' : name!.trim();

bool _isBlank(String? value) => value == null || value.trim().isEmpty;

String _joinPlace(String? city, String? countryCode) => [city, countryCode]
    .whereType<String>()
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .join(', ');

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
