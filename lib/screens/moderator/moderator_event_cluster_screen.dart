import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/parkour_event.dart';
import '../../services/admin_events_service.dart';
import '../../services/auth_service.dart';
import '../../utils/event_duplicate_cluster.dart';
import '../../utils/event_duplicate_merge.dart';
import '../../utils/event_duplicate_review.dart';
import '../../utils/event_schedule_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/page_scaffold.dart';
import '../../widgets/resized_spot_image.dart';
import '../admin/admin_event_edit_screen.dart';

/// What applying a resolution will do.
enum _ApplyKind { markReviewed, createNative, updateNative, merge }

/// Resolve one review-queue event against its likely duplicates: pick which
/// events are the same, which values to keep, adjust the result, and write it
/// all in one go. Pops `true` after applying.
class ModeratorEventClusterScreen extends StatefulWidget {
  const ModeratorEventClusterScreen({super.key, required this.eventId});

  final String eventId;

  @override
  State<ModeratorEventClusterScreen> createState() =>
      _ModeratorEventClusterScreenState();
}

class _ModeratorEventClusterScreenState
    extends State<ModeratorEventClusterScreen> {
  ParkourEvent? _seed;
  List<EventClusterMatch> _matches = const [];
  bool _isLoading = true;
  bool _loadFailed = false;
  bool _isApplying = false;
  String? _applyError;

  final Set<String> _includedIds = <String>{};
  String? _baseId;
  Map<EventClusterField, String> _fieldSources = const {};
  final Set<String> _photoEventIds = <String>{};
  ParkourEvent? _editedResult;

  /// Set when the event is a duplicate with updates to work through: only it
  /// and this original are resolved.
  ParkourEvent? _original;
  List<ParkourEvent> _otherDuplicates = const [];

  bool get _isUpdateMode => _original != null;

  /// The duplicate as it was last reviewed.
  ParkourEvent? get _previous =>
      eventFromDuplicateReviewBaseline(_seed?.duplicateReviewBaseline);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool keepSelection = false}) async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });
    final service = context.read<AdminEventsService>();
    final seed = await service.getEventById(widget.eventId);
    if (!mounted) return;
    if (seed == null || seed.id == null) {
      setState(() {
        _isLoading = false;
        _loadFailed = true;
      });
      return;
    }

    if (seed.hasDuplicatePendingChanges) {
      await _loadUpdates(service, seed);
      return;
    }

    final candidates = await service.fetchEventDuplicateReportCandidates(
      excludeEventId: seed.id!,
      aroundStartAt: seed.startAt,
      aroundEndAt: seed.endAt,
      referenceCountryCode: seed.effectiveCountryCode,
    );
    // A seed already marked as a duplicate resolves against its native.
    final nativeId = seed.duplicateOf?.trim();
    ParkourEvent? native;
    if (nativeId != null &&
        nativeId.isNotEmpty &&
        !candidates.any((event) => event.id == nativeId)) {
      native = await service.getEventById(nativeId);
    }
    if (!mounted) return;

    final matches = rankEventClusterCandidates(
      seed: seed,
      candidates: [?native, ...candidates],
    );
    final previousIncluded = Set<String>.of(_includedIds);
    setState(() {
      _seed = seed;
      _original = null;
      _matches = matches;
      _includedIds
        ..clear()
        ..add(seed.id!);
      for (final match in matches) {
        final id = match.event.id!;
        final keep = keepSelection
            ? previousIncluded.contains(id)
            : (match.likely || id == nativeId);
        if (keep) _includedIds.add(id);
      }
      _isLoading = false;
      _resetChoices();
    });
  }

  Future<void> _loadUpdates(
    AdminEventsService service,
    ParkourEvent seed,
  ) async {
    final originalId = seed.duplicateOf!.trim();
    final original = await service.getEventById(originalId);
    if (!mounted) return;
    if (original == null || !original.isNativeEvent || original.isDuplicate) {
      setState(() {
        _isLoading = false;
        _loadFailed = true;
        _seed = null;
      });
      return;
    }
    final duplicates = await service.getEventsDuplicating(originalId);
    if (!mounted) return;
    setState(() {
      _seed = seed;
      _original = original;
      _otherDuplicates = [
        for (final event in duplicates)
          if (event.id != seed.id) event,
      ];
      _matches = [
        EventClusterMatch(event: original, likely: true, reasons: const []),
      ];
      _includedIds
        ..clear()
        ..addAll([seed.id!, originalId]);
      _editedResult = null;
      _isLoading = false;
      _resetChoices();
    });
  }

  List<ParkourEvent> get _allEvents => [
    ?_seed,
    for (final match in _matches) match.event,
  ];

  List<ParkourEvent> get _includedEvents => _allEvents
      .where((event) => _includedIds.contains(event.id))
      .toList(growable: false);

  List<ParkourEvent> get _includedNatives => _includedEvents
      .where((event) => event.isNativeEvent && !event.isDuplicate)
      .toList(growable: false);

  /// Recomputes base, field sources and photos from the included events.
  void _resetChoices() {
    final included = _includedEvents;
    if (included.isEmpty) return;
    final original = _original;
    if (original != null) {
      _baseId = original.id;
      _fieldSources = eventClusterUpdateFieldSources(
        original: original,
        duplicate: _seed!,
        previous: _previous,
      );
      _photoEventIds
        ..clear()
        ..addAll(
          eventClusterUpdatePhotoIds(
            original: original,
            duplicate: _seed!,
            previous: _previous,
          ),
        );
      return;
    }
    final natives = _includedNatives;
    if (_baseId == null || !natives.any((event) => event.id == _baseId)) {
      _baseId = pickEventClusterBaseId(included);
    }
    _fieldSources = defaultEventClusterFieldSources(
      events: included,
      baseId: _baseId,
    );
    _photoEventIds
      ..clear()
      ..addAll(
        included
            .where((event) => event.imageUrls.isNotEmpty)
            .map((event) => event.id!),
      );
  }

  void _setIncluded(String id, bool included) {
    if (id == _seed?.id) return;
    setState(() {
      if (included) {
        _includedIds.add(id);
      } else {
        _includedIds.remove(id);
      }
      _applyError = null;
      _resetChoices();
    });
  }

  ParkourEvent get _computedResult => buildEventClusterPreview(
    events: _includedEvents,
    baseId: _baseId,
    fieldSources: _fieldSources,
    photoEventIds: _photoEventIds,
  );

  ParkourEvent get _result => _editedResult ?? _computedResult;

  _ApplyKind get _applyKind {
    final single = _includedIds.length == 1;
    if (single && _editedResult == null) return _ApplyKind.markReviewed;
    if (single) {
      return _baseId == null
          ? _ApplyKind.createNative
          : _ApplyKind.updateNative;
    }
    return _ApplyKind.merge;
  }

  Future<void> _openEditor() async {
    final edited = await Navigator.of(context).push<ParkourEvent>(
      MaterialPageRoute(
        builder: (_) => AdminEventEditScreen.draft(draft: _result),
      ),
    );
    if (edited == null || !mounted) return;
    setState(() {
      _editedResult = edited;
      _applyError = null;
    });
  }

  Future<void> _apply() async {
    final seed = _seed;
    if (seed == null || _isApplying) return;
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<AdminEventsService>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final result = _result;
    setState(() {
      _isApplying = true;
      _applyError = null;
    });

    if (_applyKind == _ApplyKind.markReviewed) {
      final ok = await service.clearModeratorReviewFlag(seed.id!);
      if (!mounted) return;
      if (!ok) {
        setState(() {
          _isApplying = false;
          _applyError = service.error;
        });
        return;
      }
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.eventClusterDoneReviewed(seed.title))),
      );
      navigator.pop(true);
      return;
    }

    final orderedIds = [seed.id!, ..._includedIds.where((id) => id != seed.id)];
    try {
      final outcome = await service.resolveEventDuplicateCluster(
        seedEventId: seed.id!,
        eventIds: orderedIds,
        baseEventId: _baseId,
        result: eventClusterResultPayload(result),
      );
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            outcome.created
                ? l10n.eventClusterDoneCreated(result.title)
                : l10n.eventClusterDoneUpdated(result.title),
          ),
        ),
      );
      navigator.pop(true);
    } on EventClusterResolveException catch (e) {
      if (!mounted) return;
      if (e.isStale) {
        await _load(keepSelection: true);
        if (!mounted) return;
        setState(() {
          _isApplying = false;
          _applyError = l10n.eventClusterStale;
        });
        return;
      }
      setState(() {
        _isApplying = false;
        _applyError = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthService>();
    if (!(auth.isModerator || auth.isAdmin)) {
      return PageScaffold(
        title: l10n.eventClusterTitle,
        body: const Center(child: Text('Moderator access required')),
      );
    }
    if (_isLoading && _seed == null) {
      return PageScaffold(
        title: l10n.eventClusterTitle,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadFailed || _seed == null) {
      return PageScaffold(
        title: l10n.eventClusterTitle,
        body: Center(child: Text(l10n.eventClusterLoadError)),
      );
    }

    return PageScaffold(
      title: l10n.eventClusterTitle,
      scrollable: false,
      padding: EdgeInsets.zero,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (_isUpdateMode)
            _buildUpdateEvents(l10n)
          else
            _buildCandidates(l10n),
          if (_includedNatives.length >= 2) ...[
            const SizedBox(height: 40),
            _buildBaseChoice(l10n),
          ],
          if (_includedIds.length >= 2) ...[
            const SizedBox(height: 40),
            _buildFieldChoices(l10n),
          ],
          const SizedBox(height: 40),
          _buildPreview(l10n),
          const SizedBox(height: 24),
          _buildApplyPanel(l10n),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Candidates

  Widget _buildCandidates(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final likely = _matches.where((match) => match.likely).toList();
    final others = _matches.where((match) => !match.likely).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(l10n.eventClusterCandidatesHeading),
        const SizedBox(height: 4),
        Text(
          _matches.isEmpty
              ? l10n.eventClusterNoCandidates
              : l10n.eventClusterCandidatesHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        _OutlinedList(
          children: [
            _buildCandidateRow(l10n, _seed!, null, isSeed: true),
            for (final match in likely)
              _buildCandidateRow(l10n, match.event, match),
          ],
        ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l10n.eventClusterOtherEventsHeading,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          _OutlinedList(
            children: [
              for (final match in others)
                _buildCandidateRow(l10n, match.event, match),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildUpdateEvents(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(l10n.eventClusterCandidatesHeading),
        const SizedBox(height: 4),
        Text(
          l10n.eventClusterUpdateHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        _OutlinedList(
          children: [
            _buildCandidateRow(l10n, _original!, null, locked: true),
            _buildCandidateRow(l10n, _seed!, null, isSeed: true),
          ],
        ),
        if (_otherDuplicates.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l10n.eventClusterOtherDuplicatesHeading,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Opacity(
            opacity: 0.55,
            child: _OutlinedList(
              children: [
                for (final event in _otherDuplicates)
                  _buildCandidateRow(l10n, event, null, locked: true),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCandidateRow(
    AppLocalizations l10n,
    ParkourEvent event,
    EventClusterMatch? match, {
    bool isSeed = false,
    bool locked = false,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final id = event.id!;
    final included = _includedIds.contains(id);
    final enabled = !isSeed && !locked && !_isApplying;
    final badges = <Widget>[
      if (isSeed) _Badge(l10n.eventClusterThisEvent, emphasized: true),
      if (event.id == _original?.id)
        _Badge(l10n.eventClusterOriginalBadge, emphasized: true),
      _Badge(_sourceLabel(event, l10n)),
      if (!isSeed && _isUpdateMode && event.hasDuplicatePendingChanges)
        _Badge(l10n.eventClusterHasUpdatesBadge),
      if (event.hidden) _Badge(l10n.eventClusterHiddenBadge),
      if (eventClusterIsPast(event)) _Badge(l10n.eventClusterPastBadge),
    ];
    final reasons = <String>[
      for (final reason in match?.reasons ?? const <EventMatchReason>[])
        if (reason != EventMatchReason.nearby) _reasonLabel(reason, l10n),
      if (match?.distanceMeters != null)
        _distanceLabel(match!.distanceMeters!, l10n),
    ];

    return InkWell(
      onTap: enabled ? () => _setIncluded(id, !included) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: included,
              onChanged: enabled
                  ? (value) => _setIncluded(id, value ?? false)
                  : null,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 6, children: badges),
                    const SizedBox(height: 6),
                    _IconLine(
                      icon: Icons.event_outlined,
                      text: _scheduleText(event),
                    ),
                    const SizedBox(height: 2),
                    _IconLine(
                      icon: _whereIcon(event),
                      text: _whereText(event, l10n),
                    ),
                    if (reasons.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        reasons.join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: match!.likely
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Base and fields

  Widget _buildBaseChoice(AppLocalizations l10n) {
    final natives = _includedNatives;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(l10n.eventClusterBaseHeading),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: _baseId,
          onChanged: (value) {
            if (value == null || _isApplying) return;
            setState(() {
              _baseId = value;
              _fieldSources = defaultEventClusterFieldSources(
                events: _includedEvents,
                baseId: _baseId,
              );
            });
          },
          child: _OutlinedList(
            children: [
              for (final native in natives)
                RadioListTile<String>(
                  value: native.id!,
                  title: Text(native.title),
                  subtitle: Text(_scheduleText(native)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFieldChoices(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final locked = _editedResult != null || _isApplying;
    final events = _includedEvents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(l10n.eventClusterFieldsHeading),
        if (_editedResult != null) ...[
          const SizedBox(height: 4),
          Text(
            l10n.eventClusterFieldsLocked,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
        for (final field in EventClusterField.values) ...[
          _buildFieldChoice(l10n, field, events, locked: locked),
          const SizedBox(height: 20),
        ],
        _buildPhotoChoice(l10n, events, locked: locked),
      ],
    );
  }

  Widget _buildFieldChoice(
    AppLocalizations l10n,
    EventClusterField field,
    List<ParkourEvent> events, {
    required bool locked,
  }) {
    final theme = Theme.of(context);
    final options = eventClusterFieldOptions(events, field);
    final updated =
        _isUpdateMode &&
        eventClusterUpdatedFields(
          duplicate: _seed!,
          previous: _previous,
        ).contains(field);
    final label = _fieldHeading(
      l10n,
      _fieldLabel(field, l10n),
      updated: updated,
      previously: updated ? _previousValue(field, l10n) : null,
    );

    if (options.length == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label,
          const SizedBox(height: 6),
          _ValueText(_fieldValue(options.single.representative, field, l10n)),
          const SizedBox(height: 2),
          Text(
            l10n.eventClusterAllAgree(events.length),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    final selectedId = _fieldSources[field];
    final selectedKey = events
        .where((event) => event.id == selectedId)
        .map((event) => eventClusterFieldKey(event, field))
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label,
        const SizedBox(height: 6),
        RadioGroup<String>(
          groupValue: selectedKey,
          onChanged: (key) {
            if (key == null || locked) return;
            final option = options.firstWhere((option) => option.key == key);
            setState(() {
              _fieldSources = {
                ..._fieldSources,
                field: option.representative.id!,
              };
            });
          },
          child: _OutlinedList(
            children: [
              for (final option in options)
                RadioListTile<String>(
                  value: option.key,
                  enabled: !locked,
                  title: _ValueText(
                    _distinctValue(options, option, field, l10n),
                  ),
                  subtitle: Text(
                    option.events
                        .map((event) => _eventShortLabel(event, l10n))
                        .join(' · '),
                  ),
                  secondary:
                      updated &&
                          option.events.any((event) => event.id == _seed!.id)
                      ? _Badge(l10n.eventClusterUpdatedBadge, emphasized: true)
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoChoice(
    AppLocalizations l10n,
    List<ParkourEvent> events, {
    required bool locked,
  }) {
    final withPhotos = events
        .where((event) => event.imageUrls.isNotEmpty)
        .toList(growable: false);
    final photosUpdated =
        _isUpdateMode &&
        (_previous == null
            ? _seed!.duplicateChangedFields.contains('photos')
            : !listEquals(_previous!.imageUrls, _seed!.imageUrls));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldHeading(
          l10n,
          EventDuplicateFieldGroup.photos.label(l10n),
          updated: photosUpdated,
          previously: photosUpdated && _previous != null
              ? l10n.eventClusterPhotoCount(_previous!.imageUrls.length)
              : null,
        ),
        const SizedBox(height: 6),
        if (withPhotos.isEmpty)
          _ValueText(l10n.eventClusterNoPhotos)
        else
          _OutlinedList(
            children: [
              for (final event in withPhotos)
                CheckboxListTile(
                  value: _photoEventIds.contains(event.id),
                  enabled: !locked,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (value) => setState(() {
                    if (value == true) {
                      _photoEventIds.add(event.id!);
                    } else {
                      _photoEventIds.remove(event.id!);
                    }
                  }),
                  title: Text(
                    '${_eventShortLabel(event, l10n)} · '
                    '${l10n.eventClusterPhotoCount(event.imageUrls.length)}',
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _PhotoStrip(urls: event.imageUrls, size: 56),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Preview and apply

  Widget _buildPreview(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final result = _result;
    final description = result.description?.trim() ?? '';
    final website = result.websiteUrl?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _SectionHeading(l10n.eventClusterPreviewHeading)),
            if (_editedResult != null) ...[
              _Badge(l10n.eventClusterEditedBadge, emphasized: true),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _isApplying
                    ? null
                    : () => setState(() => _editedResult = null),
                child: Text(l10n.eventClusterDiscardEdits),
              ),
            ],
            const SizedBox(width: 4),
            OutlinedButton.icon(
              onPressed: _isApplying ? null : _openEditor,
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.eventClusterEdit),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                _IconLine(
                  icon: Icons.event_outlined,
                  text: _scheduleText(result),
                ),
                const SizedBox(height: 4),
                _IconLine(
                  icon: _whereIcon(result),
                  text: _whereText(result, l10n),
                ),
                if (website.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _IconLine(icon: Icons.link, text: website),
                ],
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SelectableText(
                    description,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                if (result.imageUrls.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _PhotoStrip(urls: result.imageUrls, size: 88),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildApplyPanel(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final kind = _applyKind;
    final result = _result;
    final base = _includedEvents
        .where((event) => event.id == _baseId)
        .firstOrNull;

    final lines = <String>[];
    if (kind == _ApplyKind.markReviewed) {
      lines.add(l10n.eventClusterPlanReviewOnly);
    } else if (_isUpdateMode) {
      lines.add(l10n.eventClusterPlanUpdate(base!.title));
      lines.add(l10n.eventClusterPlanClearUpdates);
      if (parkourScoreIdsMissingFromOriginal(
        original: _original!,
        duplicate: _seed!,
      ).isNotEmpty) {
        lines.add(l10n.eventClusterPlanScoreIds);
      }
    } else {
      lines.add(
        base != null
            ? l10n.eventClusterPlanUpdate(base.title)
            : l10n.eventClusterPlanCreate,
      );
      final duplicateCount = _includedIds.length - (base != null ? 1 : 0);
      if (duplicateCount > 0) {
        lines.add(l10n.eventClusterPlanDuplicates(duplicateCount));
      }
    }

    final hiddenBase =
        base?.hidden == true ||
        (kind == _ApplyKind.markReviewed && _seed!.hidden);
    final String notifyLine;
    final IconData notifyIcon;
    if (eventClusterIsPast(result) || hiddenBase) {
      notifyLine = l10n.eventClusterNotifyNone;
      notifyIcon = Icons.notifications_off_outlined;
    } else if (kind == _ApplyKind.markReviewed
        ? (_seed!.isDuplicate || eventLooksAnnounced(_seed!))
        : _includedEvents.any(eventLooksAnnounced)) {
      notifyLine = l10n.eventClusterNotifyAlready;
      notifyIcon = Icons.notifications_none;
    } else {
      notifyLine = l10n.eventClusterNotifyYes;
      notifyIcon = Icons.notifications_active_outlined;
    }

    final mergeLabel = _isUpdateMode
        ? l10n.eventClusterApplyUpdates
        : l10n.eventClusterApplyMerge(_includedIds.length);
    final label = switch (kind) {
      _ApplyKind.markReviewed => l10n.eventClusterApplyReviewed,
      _ApplyKind.createNative => l10n.eventClusterApplyCreate,
      _ApplyKind.updateNative => l10n.eventClusterApplyUpdate,
      _ApplyKind.merge => mergeLabel,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final line in lines) ...[
              Text(line, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 4),
            ],
            const SizedBox(height: 4),
            _IconLine(icon: notifyIcon, text: notifyLine),
            if (_applyError != null) ...[
              const SizedBox(height: 12),
              Text(
                _applyError!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.error,
                ),
              ),
            ],
            const SizedBox(height: 16),
            CustomButton(
              onPressed: _isApplying || _isLoading ? null : _apply,
              text: _isApplying ? l10n.eventClusterApplying : label,
              isLoading: _isApplying,
              icon: kind == _ApplyKind.merge
                  ? Icons.merge_type
                  : Icons.check_circle_outline,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Formatting

  String _sourceLabel(ParkourEvent event, AppLocalizations l10n) {
    if (event.isNativeEvent) return l10n.eventClusterNativeBadge;
    final name = event.eventSourceName?.trim();
    return name == null || name.isEmpty ? '—' : name;
  }

  String _eventShortLabel(ParkourEvent event, AppLocalizations l10n) {
    final source = _sourceLabel(event, l10n);
    if (event.id == _original?.id) {
      return '${l10n.eventClusterOriginalBadge} ($source)';
    }
    if (event.id == _seed?.id) return '${l10n.eventClusterThisEvent} ($source)';
    return source;
  }

  String _scheduleText(ParkourEvent event) {
    return EventScheduleUtils.formatSummaryLine(
      context,
      startAt: event.startAt,
      endAt: event.endAt,
      isDateOnly: event.isDateOnly,
      timeZone: event.timeZone,
    );
  }

  IconData _whereIcon(ParkourEvent event) {
    if (event.spotListIds.isNotEmpty) return Icons.format_list_bulleted;
    if (event.spotIds.isNotEmpty) return Icons.place;
    return Icons.location_on_outlined;
  }

  String _whereText(ParkourEvent event, AppLocalizations l10n) {
    final resolved = event.resolvedLocation;
    if (event.spotListIds.isNotEmpty) {
      final name = resolved?.spotListName;
      if (name != null && event.spotListIds.contains(resolved?.spotListId)) {
        return name;
      }
      return l10n.eventClusterWhereLists(event.spotListIds.length);
    }
    if (event.spotIds.isNotEmpty) {
      final name = resolved?.spotName;
      if (name != null && event.spotIds.contains(resolved?.spotId)) {
        final more = event.spotIds.length - 1;
        return more > 0 ? l10n.eventClusterWhereSpotsNamed(name, more) : name;
      }
      return l10n.eventClusterWhereSpots(event.spotIds.length);
    }
    final address = event.address?.trim();
    if (address != null && address.isNotEmpty) {
      final city = event.city?.trim();
      return city != null && city.isNotEmpty && !address.contains(city)
          ? '$address, $city'
          : address;
    }
    if (event.latitude != null && event.longitude != null) {
      return '${event.latitude!.toStringAsFixed(5)}, '
          '${event.longitude!.toStringAsFixed(5)}';
    }
    return l10n.eventDuplicateChangesNoValue;
  }

  String _fieldLabel(EventClusterField field, AppLocalizations l10n) {
    return switch (field) {
      EventClusterField.title => EventDuplicateFieldGroup.title.label(l10n),
      EventClusterField.description =>
        EventDuplicateFieldGroup.description.label(l10n),
      EventClusterField.schedule => EventDuplicateFieldGroup.schedule.label(
        l10n,
      ),
      EventClusterField.where => EventDuplicateFieldGroup.location.label(l10n),
      EventClusterField.website => EventDuplicateFieldGroup.website.label(l10n),
    };
  }

  String _fieldValue(
    ParkourEvent event,
    EventClusterField field,
    AppLocalizations l10n,
  ) {
    String orNone(String? value) {
      final trimmed = value?.trim() ?? '';
      return trimmed.isEmpty ? l10n.eventDuplicateChangesNoValue : trimmed;
    }

    return switch (field) {
      EventClusterField.title => orNone(event.title),
      EventClusterField.description => orNone(event.description),
      EventClusterField.schedule => _scheduleText(event),
      EventClusterField.where => _whereText(event, l10n),
      EventClusterField.website => orNone(event.websiteUrl),
    };
  }

  Widget _fieldHeading(
    AppLocalizations l10n,
    String text, {
    required bool updated,
    String? previously,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              text,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (updated)
              _Badge(l10n.eventClusterUpdatedBadge, emphasized: true),
          ],
        ),
        if (previously != null) ...[
          const SizedBox(height: 4),
          Text(
            l10n.eventClusterPreviously(previously),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  String? _previousValue(EventClusterField field, AppLocalizations l10n) {
    final previous = _previous;
    if (previous == null) return null;
    // The stored state has no spot or list names, so borrow them from an
    // event at the same place.
    final named = field != EventClusterField.where
        ? null
        : _includedEvents
              .where(
                (event) =>
                    eventClusterFieldKey(event, field) ==
                    eventClusterFieldKey(previous, field),
              )
              .firstOrNull;
    return _fieldValue(named ?? previous, field, l10n);
  }

  /// The option's value, plus coordinates when another option reads the
  /// same (two pins both labelled "Museumplein").
  String _distinctValue(
    List<EventClusterFieldOption> options,
    EventClusterFieldOption option,
    EventClusterField field,
    AppLocalizations l10n,
  ) {
    final text = _fieldValue(option.representative, field, l10n);
    if (field != EventClusterField.where) return text;
    final clash = options.any(
      (other) =>
          other != option &&
          _fieldValue(other.representative, field, l10n) == text,
    );
    final event = option.representative;
    if (!clash || event.latitude == null || event.longitude == null) {
      return text;
    }
    return '$text (${event.latitude!.toStringAsFixed(5)}, '
        '${event.longitude!.toStringAsFixed(5)})';
  }

  String _reasonLabel(EventMatchReason reason, AppLocalizations l10n) {
    return switch (reason) {
      EventMatchReason.sameStart => l10n.eventClusterReasonSameStart,
      EventMatchReason.overlappingDates =>
        l10n.eventClusterReasonOverlappingDates,
      EventMatchReason.nearby => '',
      EventMatchReason.sameSpot => l10n.eventClusterReasonSameSpot,
      EventMatchReason.sameList => l10n.eventClusterReasonSameList,
      EventMatchReason.sameWebsite => l10n.eventClusterReasonSameWebsite,
      EventMatchReason.sameParkourScore =>
        l10n.eventClusterReasonSameParkourScore,
      EventMatchReason.similarTitle => l10n.eventClusterReasonSimilarTitle,
    };
  }

  String _distanceLabel(double meters, AppLocalizations l10n) {
    if (meters < 1000) {
      return l10n.eventClusterDistanceM(meters.round().toString());
    }
    final km = meters / 1000;
    return l10n.eventClusterDistanceKm(
      km < 10 ? km.toStringAsFixed(1) : km.round().toString(),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

/// One bordered surface with hairline dividers between rows.
class _OutlinedList extends StatelessWidget {
  const _OutlinedList({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: colors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, color: colors.outlineVariant),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label, {this.emphasized = false});

  final String label;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: emphasized
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: emphasized
                ? colors.onPrimaryContainer
                : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            icon,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}

/// A full value, never truncated: moderators compare it word for word.
class _ValueText extends StatelessWidget {
  const _ValueText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.bodyLarge);
  }
}

class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({required this.urls, required this.size});

  final List<String> urls;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final url in urls)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: size,
              height: size,
              child: ResizedSpotImage(imageUrl: url, width: size, height: size),
            ),
          ),
      ],
    );
  }
}
