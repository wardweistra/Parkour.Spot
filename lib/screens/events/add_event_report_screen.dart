import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../config/app_config.dart';
import '../../models/event_draft.dart';
import '../../models/spot.dart';
import '../../models/spot_list.dart';
import '../../services/auth_service.dart';
import '../../services/event_draft_service.dart';
import '../../services/event_report_service.dart';
import '../../services/geocoding_service.dart';
import '../../services/search_state_service.dart';
import '../../services/spot_list_service.dart';
import '../../services/spot_service.dart';
import '../../utils/browser_timezone_utils.dart';
import '../../utils/event_location_utils.dart';
import '../../utils/event_schedule_utils.dart';
import '../../utils/image_preparation.dart';
import '../../utils/image_picker_utils.dart';
import '../../utils/ui_yield.dart';
import '../../utils/location_permission_utils.dart';
import '../../utils/map_recentering_mixin.dart';
import '../../utils/pointer_interceptor_picker.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/explore_entity_picker/explore_entity_picker_config.dart';
import '../../widgets/explore_entity_picker/explore_entity_picker_screen.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/leave_draft_dialog.dart';
import '../../widgets/draft_links.dart';
import '../../widgets/form_submit_bar.dart';
import '../../widgets/event_where_section.dart';
import '../../widgets/page_scaffold.dart';
import '../../widgets/spot_form/image_section.dart';
import '../../widgets/spot_list_selection_dialog.dart';

class AddEventReportScreen extends StatefulWidget {
  const AddEventReportScreen({
    super.key,
    this.initialLocation,
    this.initialLinkedSpot,
    this.initialSpotId,
    this.initialSpotName,
    this.initialSpotListId,
    this.initialSpotListName,
    this.initialSpotListSpots,
    this.draftId,
  });

  final LatLng? initialLocation;
  final Spot? initialLinkedSpot;
  final String? initialSpotId;
  final String? initialSpotName;
  final String? initialSpotListId;
  final String? initialSpotListName;
  final List<Spot>? initialSpotListSpots;

  /// Opens this saved draft instead of an empty form.
  final String? draftId;

  @override
  State<AddEventReportScreen> createState() => _AddEventReportScreenState();
}

class _AddEventReportScreenState extends State<AddEventReportScreen>
    with MapRecenteringMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _websiteController = TextEditingController();
  final _locationAddressController = TextEditingController();
  final _scheduleDisplayController = TextEditingController();

  bool _isSubmitting = false;
  bool _isDateOnly = true;
  // Used to prevent click-through interactions on the embedded Google Map while
  // the schedule pickers (date/time) are open.
  bool _isSchedulePickerOpen = false;
  DateTime _startAt = DateTime.now().toUtc().add(const Duration(hours: 1));
  DateTime? _endAt;
  late String _selectedTimeZone;
  late final String _browserTimeZone;
  late final List<String> _timeZoneOptions;
  bool _timeZoneManuallySet = false;
  int _timeZoneLookupGeneration = 0;

  LatLng? _pickedLocation;

  /// Last-known GPS. Kept after a pin/spots are chosen so clearing where
  /// can recenter like the first open of Add event.
  Position? _currentPosition;
  late LatLng _mapFallbackCenter;

  /// Prior where coordinates kept across a modality switch so the empty map
  /// and pickers stay near the previous selection instead of jumping to GPS.
  LatLng? _whereMapContinuityCenter;
  String? _address;
  String? _city;
  String? _countryCode;
  bool _isGeocoding = false;
  bool _isGettingLocation = false;
  bool _isSatelliteView = false;
  bool _isLocationPermissionDenied = false;
  String? _resolvedAddressInput;
  SearchStateService? _searchStateServiceRef;
  AuthService? _authServiceRef;

  List<Spot> _linkedSpots = [];
  List<Spot> _linkedSpotListSpots = [];
  final List<SpotList> _linkedLists = [];
  EventWhereUiMode _whereMode = EventWhereUiMode.spots;

  final List<PreparedImage?> _selectedImages = [];
  bool _isPreparingImages = false;
  bool _isUploadingImages = false;
  String? _imageProcessingMessage;
  bool _scheduleDisplayInitialized = false;

  /// Null until the form is saved as a draft for the first time.
  String? _draftId;
  bool _isDraftStored = false;
  bool _isLoadingDraft = false;
  bool _draftLoadFailed = false;
  bool _isSavingDraft = false;

  /// Whether the user picked a date, rather than the form's default.
  bool _isScheduleChosen = false;

  /// A draft saved without a date must get one: the default would go unnoticed.
  bool _needsScheduleChoice = false;

  /// Storage path of each photo that is already stored with the draft.
  final Map<PreparedImage, String> _draftPhotoPaths = Map.identity();

  /// Every stored photo this form has seen, also ones removed from it since.
  final Set<String> _knownPhotoPaths = {};

  /// Form contents when it was opened or last saved.
  late List<Object?> _savedContents;

  bool get _isBusy => _isSubmitting || _isSavingDraft;

  LatLng? get _gpsLatLng {
    final position = _currentPosition;
    if (position == null) return null;
    return LatLng(position.latitude, position.longitude);
  }

  bool get _hasSelectedWhere =>
      _pickedLocation != null ||
      _linkedSpots.isNotEmpty ||
      _linkedLists.isNotEmpty;

  String? get _linkedListsDisplayName =>
      linkedSpotListsDisplayName(_linkedLists);

  LatLng get _displayLocationForMap {
    return _pickedLocation ??
        resolveEventWhereEmptyMapCenter(
          continuity: _whereMapContinuityCenter,
          gps: _gpsLatLng,
          fallback: _mapFallbackCenter,
        );
  }

  bool _spotHasCoordinates(Spot spot) => spotHasCoordinates(spot);

  List<Spot> _readSpotList(List<Spot> Function() read) {
    try {
      return List<Spot>.from(read());
    } catch (_) {
      return const [];
    }
  }

  List<Spot> get _mapDisplaySpots {
    final seen = <String>{};
    final spots = <Spot>[];

    void addSpot(Spot spot) {
      final key = spot.id ?? '${spot.name}_${spot.latitude}_${spot.longitude}';
      if (seen.add(key)) spots.add(spot);
    }

    for (final spot in _readSpotList(() => _linkedSpots)) {
      addSpot(spot);
    }
    for (final spot in _readSpotList(() => _linkedSpotListSpots)) {
      addSpot(spot);
    }
    return spots;
  }

  List<LatLng> _mapMarkerLocations() {
    final locations = <LatLng>[];
    if (_pickedLocation != null) {
      locations.add(_pickedLocation!);
    }
    for (final spot in _mapDisplaySpots) {
      if (_spotHasCoordinates(spot)) {
        locations.add(LatLng(spot.latitude, spot.longitude));
      }
    }
    if (locations.isNotEmpty) return locations;
    return [
      resolveEventWhereEmptyMapCenter(
        continuity: _whereMapContinuityCenter,
        gps: _gpsLatLng,
        fallback: _mapFallbackCenter,
      ),
    ];
  }

  void _recenterMapForDisplay() {
    recenterMapForLocationsAfterBuild(_mapMarkerLocations());
  }

  @override
  void onMapControllerReady() {
    recenterMapForLocations(_mapMarkerLocations());
  }

  @override
  void initState() {
    super.initState();
    _browserTimeZone = detectIanaTimeZone();
    _selectedTimeZone = _browserTimeZone;
    _timeZoneOptions = EventScheduleUtils.availableTimeZoneIds();
    _pickedLocation = widget.initialLocation;
    if (widget.initialLinkedSpot != null) {
      _linkedSpots = [widget.initialLinkedSpot!];
    } else if (widget.initialSpotId != null) {
      _linkedSpots = [
        Spot(
          id: widget.initialSpotId,
          name: widget.initialSpotName ?? widget.initialSpotId!,
          description: '',
          latitude: widget.initialLocation?.latitude ?? 0,
          longitude: widget.initialLocation?.longitude ?? 0,
        ),
      ];
    }
    final initialListId = widget.initialSpotListId?.trim();
    if (initialListId != null && initialListId.isNotEmpty) {
      _linkedLists.add(
        placeholderSpotListForEvent(
          id: initialListId,
          name: widget.initialSpotListName,
        ),
      );
    }
    if (widget.initialSpotListSpots != null &&
        widget.initialSpotListSpots!.isNotEmpty) {
      _linkedSpotListSpots = List<Spot>.from(widget.initialSpotListSpots!);
    }
    final collapsed = collapseEventWhere(
      pin: _pickedLocation,
      spots: _linkedSpots,
      spotListIds: linkedSpotListIds(_linkedLists),
    );
    _pickedLocation = collapsed.pin;
    _linkedSpots = List<Spot>.from(collapsed.spots);
    if (collapsed.kind != EventWhereKind.list) {
      _linkedLists.clear();
      _linkedSpotListSpots = [];
    }
    _whereMode =
        eventWhereUiModeFromKind(collapsed.kind) ?? EventWhereUiMode.spots;
    _mapFallbackCenter = const LatLng(
      AppConfig.defaultMapCenterLat,
      AppConfig.defaultMapCenterLng,
    );
    final whereSpots = _mapDisplaySpots.where(_spotHasCoordinates);
    if (whereSpots.isNotEmpty) {
      _mapFallbackCenter = LatLng(
        whereSpots.first.latitude,
        whereSpots.first.longitude,
      );
    }
    _savedContents = _contents();
    _draftId = widget.draftId;
    if (_draftId != null) {
      _isLoadingDraft = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDraft());
    } else if (_pickedLocation != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _geocodeLocation(_pickedLocation!);
      });
    } else if (_mapDisplaySpots.isEmpty && _linkedLists.isEmpty) {
      _getCurrentLocation(setAsPickedPin: false);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchStateServiceRef = Provider.of<SearchStateService>(
        context,
        listen: false,
      );
      _searchStateServiceRef!.addListener(_onSearchStateChanged);
      setState(() => _isSatelliteView = _searchStateServiceRef!.isSatellite);

      _authServiceRef = Provider.of<AuthService>(context, listen: false);
      _authServiceRef!.addListener(_onAuthChanged);
    });
    _titleController.addListener(_onFormFieldChanged);
    _descriptionController.addListener(_onFormFieldChanged);
    _websiteController.addListener(_onFormFieldChanged);
    _locationAddressController.addListener(_onFormFieldChanged);
    if (_linkedLists.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_linkedSpotListSpots.isNotEmpty) {
          _recenterMapForDisplay();
          _syncTimeZoneFromLocation();
        }
        _loadLinkedSpotListSpots();
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncTimeZoneFromLocation();
    });
  }

  /// What the user entered. Values the form fills in by itself (the address of
  /// a pin, a time zone that follows the location) are left out, so they do not
  /// count as changes.
  List<Object?> _contents() => [
    _titleController.text.trim(),
    _descriptionController.text.trim(),
    _websiteController.text.trim(),
    _unresolvedAddress,
    _pickedLocation,
    for (final spot in _linkedSpots) spot.id,
    'lists',
    ...linkedSpotListIds(_linkedLists),
    if (_isScheduleChosen) ...[_startAt, _endAt],
    _isDateOnly,
    if (_timeZoneManuallySet) _selectedTimeZone,
    'photos',
    ..._selectedImages,
  ];

  bool get _hasUnsavedChanges =>
      !_isLoadingDraft &&
      !_draftLoadFailed &&
      !listEquals(_contents(), _savedContents);

  /// A form opened at a location can be saved right away, to keep just that.
  bool get _canSaveDraft =>
      _hasUnsavedChanges || (!_isDraftStored && _hasLocationOrLink);

  /// Typed address that was not looked up yet.
  String? get _unresolvedAddress {
    final typed = _locationAddressController.text.trim();
    return typed.isEmpty || typed == _resolvedAddressInput ? null : typed;
  }

  Future<void> _loadDraft() async {
    final userId = context.read<AuthService>().currentUser?.uid;
    final service = context.read<EventDraftService>();
    final spotService = context.read<SpotService>();
    setState(() {
      _isLoadingDraft = true;
      _draftLoadFailed = false;
    });
    try {
      if (userId == null) throw StateError('Not signed in');
      final draft = await service.getDraft(userId, _draftId!);
      if (!mounted) return;
      if (draft == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.draftNotFound)),
        );
        _leave();
        return;
      }
      final photos = await service.loadPhotos(draft);
      final spots = await Future.wait(
        draft.spotIds.map(
          (id) async =>
              await spotService.getSpotById(id) ??
              Spot(
                id: id,
                name: id,
                description: '',
                latitude: 0,
                longitude: 0,
              ),
        ),
      );
      if (!mounted) return;
      _showDraft(draft, photos, spots);
    } catch (e) {
      debugPrint('Failed to load event draft: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingDraft = false;
        _draftLoadFailed = true;
      });
    }
  }

  void _showDraft(EventDraft draft, List<DraftPhoto> photos, List<Spot> spots) {
    setState(() {
      _titleController.text = draft.title ?? '';
      _descriptionController.text = draft.description ?? '';
      _websiteController.text = draft.websiteUrl ?? '';
      _pickedLocation = draft.hasPin
          ? LatLng(draft.latitude!, draft.longitude!)
          : null;
      _address = draft.address;
      _city = draft.city;
      _countryCode = draft.countryCode;
      _resolvedAddressInput = draft.hasPin ? draft.address?.trim() : null;
      _locationAddressController.text =
          draft.addressQuery ?? draft.address ?? '';
      _linkedSpots = spots;
      _linkedLists
        ..clear()
        ..addAll([
          for (final id in draft.spotListIds)
            placeholderSpotListForEvent(id: id),
        ]);
      _whereMode = draft.hasPin || draft.addressQuery != null
          ? EventWhereUiMode.pin
          : draft.spotListIds.isNotEmpty
          ? EventWhereUiMode.lists
          : EventWhereUiMode.spots;
      final startAt = draft.startAt;
      // Outside the range of the date picker counts as not chosen yet.
      final hasUsableDate =
          startAt != null &&
          startAt.isAfter(DateTime.now().subtract(const Duration(days: 364))) &&
          startAt.isBefore(DateTime.now().add(const Duration(days: 3649)));
      _isScheduleChosen = hasUsableDate;
      _needsScheduleChoice = !hasUsableDate;
      if (hasUsableDate) {
        _startAt = startAt;
        _endAt = draft.endAt;
        _isDateOnly = draft.isDateOnly;
      }
      final timeZone = EventScheduleUtils.normalizeTimeZone(draft.timeZone);
      if (timeZone != null) {
        _selectedTimeZone = timeZone;
        _timeZoneManuallySet = true;
        if (!_timeZoneOptions.contains(timeZone)) {
          _timeZoneOptions.insert(0, timeZone);
        }
      }
      _selectedImages
        ..clear()
        ..addAll([for (final photo in photos) photo.image]);
      _draftPhotoPaths
        ..clear()
        ..addAll({for (final photo in photos) photo.image: photo.path!});
      _knownPhotoPaths
        ..clear()
        ..addAll(draft.photoPaths);
      _isDraftStored = true;
      _isLoadingDraft = false;
      _syncScheduleDisplayControllers();
      _savedContents = _contents();
    });
    if (_pickedLocation != null && draft.address == null) {
      _geocodeLocation(_pickedLocation!);
    }
    if (_linkedLists.isNotEmpty) _loadLinkedSpotListSpots();
    _recenterMapForDisplay();
    _syncTimeZoneFromLocation();
    _ensureGpsForEmptyWhere();
  }

  /// Stores the form as it is, however incomplete. True when nothing the user
  /// entered would be lost by leaving.
  Future<bool> _saveDraft() async {
    if (_isBusy || _isPreparingImages) return false;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final userId = context.read<AuthService>().currentUser?.uid;
    if (userId == null) {
      context.go('/login?redirectTo=${Uri.encodeComponent('/events/add')}');
      return false;
    }
    final service = context.read<EventDraftService>();
    final images = _selectedImages.whereType<PreparedImage>().toList();
    if (images.length > EventReportService.maxSuggestedPhotos) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.addEventMaxPhotos(EventReportService.maxSuggestedPhotos),
          ),
        ),
      );
      return false;
    }

    final id = _draftId ??= service.newDraftId(userId);
    final contents = _contents();
    final schedule = _normalizedSchedule();
    final pin = _pickedLocation;
    final draft = EventDraft(
      id: id,
      title: _titleController.text,
      description: _descriptionController.text,
      websiteUrl: _websiteController.text,
      startAt: _isScheduleChosen ? schedule.startAt : null,
      endAt: _isScheduleChosen ? schedule.endAt : null,
      isDateOnly: _isDateOnly,
      timeZone: _isScheduleChosen || _timeZoneManuallySet
          ? _selectedTimeZone
          : null,
      latitude: pin?.latitude,
      longitude: pin?.longitude,
      address: pin == null ? null : _address,
      city: pin == null ? null : _city,
      countryCode: pin == null ? null : _countryCode,
      addressQuery: _unresolvedAddress,
      spotIds: [for (final spot in _linkedSpots) ?spot.id],
      spotListIds: linkedSpotListIds(_linkedLists),
    );

    setState(() {
      _isSavingDraft = true;
      _imageProcessingMessage = null;
    });
    try {
      final result = await service.saveDraft(
        userId,
        draft,
        isNew: !_isDraftStored,
        photos: [
          for (final image in images)
            DraftPhoto(image, path: _draftPhotoPaths[image]),
        ],
        knownPhotoPaths: {..._knownPhotoPaths},
        onPhotoStored: (image, path) {
          _draftPhotoPaths[image] = path;
          _knownPhotoPaths.add(path);
        },
      );
      _isDraftStored = true;
      if (result == DraftSaveResult.photosFailed) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.draftPhotosSaveFailed),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
      if (result == DraftSaveResult.saved) {
        final removed = _knownPhotoPaths.difference({
          for (final image in images) ?_draftPhotoPaths[image],
        });
        _draftPhotoPaths.removeWhere((_, path) => removed.contains(path));
        _knownPhotoPaths.removeAll(removed);
        unawaited(service.deletePhotos(removed));
      }
      _savedContents = contents;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result == DraftSaveResult.savedOffline
                ? l10n.draftSavedOffline
                : l10n.draftSaved,
          ),
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Failed to save event draft: $e');
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.draftSaveFailed),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    } finally {
      if (mounted) setState(() => _isSavingDraft = false);
    }
  }

  Future<void> _saveDraftAndLeave() async {
    if (await _saveDraft() && mounted) _leave();
  }

  /// Back button and system back: asks first when something would be lost.
  Future<void> _handleBack() async {
    if (_isBusy || _isSchedulePickerOpen) return;
    if (!_hasUnsavedChanges) {
      _leave();
      return;
    }
    LeaveDraftChoice? choice;
    await _withSchedulePickerLock(() async {
      choice = await showLeaveDraftDialog(context);
    });
    if (!mounted) return;
    switch (choice) {
      case LeaveDraftChoice.save:
        await _saveDraftAndLeave();
      case LeaveDraftChoice.discard:
        _leave();
      case null:
        break;
    }
  }

  void _leave([bool? result]) {
    if (Navigator.canPop(context)) {
      Navigator.of(context).pop(result);
    } else {
      context.go('/explore?tab=add');
    }
  }

  void _onAuthChanged() {
    if (!mounted || _linkedLists.isEmpty) {
      return;
    }
    final authService = _authServiceRef;
    if (authService == null || !authService.isAuthenticated) return;
    _loadLinkedSpotListSpots();
  }

  Future<void> _loadLinkedSpotListSpots() async {
    if (_linkedLists.isEmpty) {
      if (_linkedSpotListSpots.isNotEmpty && mounted) {
        setState(() => _linkedSpotListSpots = []);
        _recenterMapForDisplay();
        _syncTimeZoneFromLocation();
      }
      return;
    }

    final expectedIds = linkedSpotListIds(_linkedLists).join(',');
    try {
      final spotListService = context.read<SpotListService>();
      final spotService = context.read<SpotService>();
      final hydrated = <SpotList>[];
      for (final existing in List<SpotList>.from(_linkedLists)) {
        final id = existing.id?.trim();
        if (id == null || id.isEmpty) continue;
        final list = await spotListService.getSpotListById(id);
        hydrated.add(list ?? existing);
        if (!mounted ||
            linkedSpotListIds(_linkedLists).join(',') != expectedIds) {
          return;
        }
      }

      final loadedSpots = <Spot>[];
      final seen = <String>{};
      for (final list in hydrated) {
        for (final spotId in list.effectiveSpotIds) {
          if (!seen.add(spotId)) continue;
          final spot = await spotService.getSpotById(spotId);
          if (spot != null) loadedSpots.add(spot);
          if (!mounted ||
              linkedSpotListIds(_linkedLists).join(',') != expectedIds) {
            return;
          }
        }
      }

      setState(() {
        _linkedLists
          ..clear()
          ..addAll(hydrated);
        _linkedSpotListSpots = loadedSpots;
      });
      _recenterMapForDisplay();
      _syncTimeZoneFromLocation();
    } catch (e) {
      debugPrint('Failed to load linked spot list spots: $e');
      if (!mounted ||
          linkedSpotListIds(_linkedLists).join(',') != expectedIds) {
        return;
      }
      _syncTimeZoneFromLocation();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_scheduleDisplayInitialized) {
      _scheduleDisplayInitialized = true;
      _syncScheduleDisplayControllers();
    }
    _recenterMapForDisplay();
  }

  @override
  void dispose() {
    _titleController.removeListener(_onFormFieldChanged);
    _descriptionController.removeListener(_onFormFieldChanged);
    _websiteController.removeListener(_onFormFieldChanged);
    _locationAddressController.removeListener(_onFormFieldChanged);
    _searchStateServiceRef?.removeListener(_onSearchStateChanged);
    _authServiceRef?.removeListener(_onAuthChanged);
    _titleController.dispose();
    _descriptionController.dispose();
    _websiteController.dispose();
    _locationAddressController.dispose();
    _scheduleDisplayController.dispose();
    super.dispose();
  }

  void _onSearchStateChanged() {
    if (!mounted) return;
    final searchState = _searchStateServiceRef;
    if (searchState == null) return;
    setState(() => _isSatelliteView = searchState.isSatellite);
  }

  void _syncScheduleDisplayControllers() {
    if (_needsScheduleChoice) {
      _scheduleDisplayController.clear();
      return;
    }
    _scheduleDisplayController.text = EventScheduleUtils.formatSummaryLine(
      context,
      startAt: _startAt,
      endAt: _endAt,
      isDateOnly: _isDateOnly,
      timeZone: _selectedTimeZone,
    );
  }

  Future<void> _withSchedulePickerLock(Future<void> Function() fn) async {
    setState(() => _isSchedulePickerOpen = true);
    // Let the map PointerInterceptor paint before a dialog opens above it.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    try {
      await fn();
    } finally {
      if (mounted) setState(() => _isSchedulePickerOpen = false);
    }
  }

  DateTime _endAfterStartUtc({required DateTime startAtUtc}) {
    if (_isDateOnly) {
      final startLocal = _displayInSelectedTimeZone(startAtUtc);
      final nextLocalDate = DateTime(
        startLocal.year,
        startLocal.month,
        startLocal.day,
      ).add(const Duration(days: 1));
      return EventScheduleUtils.dateEndToUtc(
        nextLocalDate,
        timeZone: _selectedTimeZone,
      );
    }

    return startAtUtc.add(const Duration(hours: 1));
  }

  Future<DateTime?> _pickStartSchedule(AppLocalizations l10n) async {
    if (_isDateOnly) {
      final initialDate = _displayInSelectedTimeZone(_startAt);
      final pickedDate = await showDatePicker(
        context: context,
        helpText: l10n.addEventSchedulePickStartDate,
        initialDate: DateTime(
          initialDate.year,
          initialDate.month,
          initialDate.day,
        ),
        firstDate: DateTime.now().subtract(const Duration(days: 365)),
        lastDate: DateTime.now().add(const Duration(days: 3650)),
        builder: interceptingPickerBuilder,
      );
      if (pickedDate == null || !mounted) return null;
      return EventScheduleUtils.dateStartToUtc(
        pickedDate,
        timeZone: _selectedTimeZone,
      );
    }

    return _pickDateTime(
      initial: _startAt,
      dateHelpText: l10n.addEventSchedulePickStartDate,
      timeHelpText: l10n.addEventSchedulePickStartTime,
    );
  }

  Future<({DateTime? value, bool cancelled})> _pickEndSchedule(
    AppLocalizations l10n, {
    required DateTime startAtUtc,
    DateTime? initialEndUtc,
  }) async {
    final initialEnd =
        initialEndUtc ?? _endAfterStartUtc(startAtUtc: startAtUtc);

    if (_isDateOnly) {
      final initialDate = _displayInSelectedTimeZone(initialEnd);
      final minDate = _displayInSelectedTimeZone(startAtUtc);
      final pickedDate = await showDatePicker(
        context: context,
        helpText: l10n.addEventSchedulePickEndDateOptional,
        cancelText: l10n.addEventScheduleSkipEnd,
        initialDate: DateTime(
          initialDate.year,
          initialDate.month,
          initialDate.day,
        ),
        firstDate: DateTime(minDate.year, minDate.month, minDate.day),
        lastDate: DateTime.now().add(const Duration(days: 3650)),
        builder: interceptingPickerBuilder,
      );
      if (pickedDate == null || !mounted) {
        return (value: null, cancelled: true);
      }
      return (
        value: EventScheduleUtils.dateEndToUtc(
          pickedDate,
          timeZone: _selectedTimeZone,
        ),
        cancelled: false,
      );
    }

    final picked = await _pickDateTime(
      initial: initialEnd,
      minUtc: startAtUtc,
      dateHelpText: l10n.addEventSchedulePickEndDateOptional,
      timeHelpText: l10n.addEventSchedulePickEndTimeOptional,
      dateCancelText: l10n.addEventScheduleSkipEnd,
      timeCancelText: l10n.addEventScheduleSkipEnd,
    );
    if (picked == null || !mounted) {
      return (value: null, cancelled: true);
    }

    final clamped = picked.isBefore(startAtUtc)
        ? _endAfterStartUtc(startAtUtc: startAtUtc)
        : picked;
    return (value: clamped, cancelled: false);
  }

  Future<void> _pickScheduleFromStart() async {
    await _withSchedulePickerLock(() async {
      final l10n = AppLocalizations.of(context)!;
      final newStart = await _pickStartSchedule(l10n);
      if (newStart == null || !mounted) return;

      final preservedEnd = _endAt != null && !_endAt!.isBefore(newStart)
          ? _endAt
          : null;
      final endResult = await _pickEndSchedule(
        l10n,
        startAtUtc: newStart,
        initialEndUtc: preservedEnd,
      );
      if (!mounted) return;

      setState(() {
        _startAt = newStart;
        _endAt = endResult.cancelled ? null : endResult.value;
        _isScheduleChosen = true;
        _needsScheduleChoice = false;
        _syncScheduleDisplayControllers();
      });
    });
  }

  void _onFormFieldChanged() {
    if (mounted) setState(() {});
  }

  bool get _hasTitle => _titleController.text.trim().isNotEmpty;

  bool get _hasLocationOrLink =>
      _linkedSpots.isNotEmpty ||
      _linkedLists.isNotEmpty ||
      _pickedLocation != null;

  bool get _canSubmit =>
      !_isBusy &&
      !_needsScheduleChoice &&
      !_isPreparingImages &&
      !_isUploadingImages &&
      _hasLocationOrLink &&
      !_typedAddressNeedsResolution() &&
      _hasTitle &&
      _hasValidWebsiteUrl();

  String? _submitBlockReason(AppLocalizations l10n) {
    if (_isBusy) return null;
    if (_isPreparingImages) {
      return l10n.publicProfileProcessingImage;
    }
    if (!_hasLocationOrLink) return l10n.addEventNeedLocationOrLink;
    if (_typedAddressNeedsResolution()) return l10n.addEventAddressNeedsResolve;
    if (!_hasTitle) return l10n.addEventTitleRequired;
    if (_needsScheduleChoice) return l10n.addEventDateRequired;
    if (!_hasValidWebsiteUrl()) return l10n.addEventWebsiteInvalid;
    return null;
  }

  String _submitLoadingText(AppLocalizations l10n) {
    return _imageProcessingMessage ?? l10n.addEventSubmitting;
  }

  InputDecoration _outlineFieldDecoration(
    ThemeData theme, {
    required String labelText,
    String? hintText,
  }) {
    final scheme = theme.colorScheme;
    final borderRadius = BorderRadius.circular(12);
    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      border: border(scheme.outline),
      enabledBorder: border(scheme.outline.withValues(alpha: 0.5)),
      focusedBorder: border(scheme.primary, width: 2),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, width: 2),
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.7)),
      hintStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.5)),
    );
  }

  Future<void> _getCurrentLocation({
    bool setAsPickedPin = true,
    bool updateMapCenter = true,
  }) async {
    if (_isSchedulePickerOpen) return;
    setState(() => _isGettingLocation = true);

    final permission = await LocationPermissionUtils.checkAndRequestPermission(
      context: context,
      showErrorMessages: setAsPickedPin,
    );
    final isPermissionGranted = LocationPermissionUtils.isPermissionGranted(
      permission,
    );

    if (mounted) {
      setState(() => _isLocationPermissionDenied = !isPermissionGranted);
    }

    if (!isPermissionGranted) {
      if (mounted) setState(() => _isGettingLocation = false);
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;
      final latLng = LatLng(position.latitude, position.longitude);
      setState(() {
        _currentPosition = position;
        if (updateMapCenter) {
          _whereMapContinuityCenter = null;
          _mapFallbackCenter = latLng;
        }
        if (setAsPickedPin) {
          _applyPinType(latLng, notify: false);
        }
        _isLocationPermissionDenied = false;
      });
      if (updateMapCenter) {
        _recenterMapForDisplay();
      }
      if (setAsPickedPin) {
        _syncTimeZoneFromLocation();
      }
      await _geocodeLocation(latLng, bindToForm: setAsPickedPin);
    } catch (e) {
      if (mounted && setAsPickedPin) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.exploreLocationError('$e'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  DateTime _displayInSelectedTimeZone(DateTime value) {
    return EventScheduleUtils.toDisplayDateTime(
      value,
      timeZone: _selectedTimeZone,
    );
  }

  String _timeZoneLabel(String value) {
    return EventScheduleUtils.formatTimeZoneLabel(
      value,
      referenceUtc: _startAt,
    );
  }

  String _timeZoneShortLabel(String value) {
    return EventScheduleUtils.formatTimeZoneShortLabel(
      value,
      referenceUtc: _startAt,
    );
  }

  Future<void> _geocodeLocation(
    LatLng location, {
    bool bindToForm = true,
  }) async {
    if (!mounted) return;
    if (!bindToForm) return;
    setState(() => _isGeocoding = true);
    try {
      final geocodingService = context.read<GeocodingService>();
      final result = await geocodingService.geocodeCoordinatesDetails(
        location.latitude,
        location.longitude,
      );
      if (!mounted) return;
      setState(() {
        _address = result['address'];
        _city = result['city'];
        _countryCode = result['countryCode'];
        final address = _address?.trim();
        if (address != null && address.isNotEmpty) {
          _locationAddressController.text = address;
          _resolvedAddressInput = address;
        } else {
          _locationAddressController.clear();
          _resolvedAddressInput = null;
        }
      });
    } catch (_) {
      // Best-effort reverse geocoding.
    } finally {
      if (mounted) {
        setState(() => _isGeocoding = false);
      }
    }
  }

  Future<void> _syncTimeZoneFromLocation() async {
    if (!mounted || _timeZoneManuallySet) return;

    final generation = ++_timeZoneLookupGeneration;
    final coordinates = resolveEventTimezoneCoordinates(
      pickedLocation: _pickedLocation,
      linkedSpots: _linkedSpots,
      linkedSpotListSpots: _linkedSpotListSpots,
    );

    if (coordinates == null) {
      if (!mounted || generation != _timeZoneLookupGeneration) return;
      setState(() {
        _selectedTimeZone = _browserTimeZone;
        _syncScheduleDisplayControllers();
      });
      return;
    }

    try {
      final geocodingService = context.read<GeocodingService>();
      final rawTimeZone = await geocodingService.lookupTimeZone(
        coordinates.latitude,
        coordinates.longitude,
      );
      final normalized = EventScheduleUtils.normalizeTimeZone(rawTimeZone);
      if (!mounted || generation != _timeZoneLookupGeneration) return;
      if (normalized == null) return;
      setState(() {
        _selectedTimeZone = normalized;
        if (!_timeZoneOptions.contains(normalized)) {
          _timeZoneOptions.insert(0, normalized);
        }
        _syncScheduleDisplayControllers();
      });
    } catch (_) {
      // Best-effort timezone lookup.
    }
  }

  void _clearPinFields({required bool notify}) {
    _pickedLocation = null;
    _address = null;
    _city = null;
    _countryCode = null;
    _resolvedAddressInput = null;
    _locationAddressController.clear();
    if (notify) setState(() {});
  }

  void _clearSpotFields() {
    _linkedSpots = [];
  }

  void _clearListFields() {
    _linkedLists.clear();
    _linkedSpotListSpots = [];
  }

  void _applyPinType(LatLng latLng, {bool notify = true}) {
    _pickedLocation = latLng;
    _whereMode = EventWhereUiMode.pin;
    _whereMapContinuityCenter = null;
    _clearSpotFields();
    _clearListFields();
    if (notify) setState(() {});
  }

  void _applySpotsType(List<Spot> spots) {
    _linkedSpots = List<Spot>.from(spots);
    _whereMode = EventWhereUiMode.spots;
    _whereMapContinuityCenter = null;
    _clearListFields();
    _clearPinFields(notify: false);
    setState(() {});
  }

  Future<void> _ensureGpsForEmptyWhere() async {
    if (_hasSelectedWhere) return;
    if (_currentPosition != null || _isLocationPermissionDenied) return;
    await _getCurrentLocation(
      setAsPickedPin: false,
      updateMapCenter: _whereMapContinuityCenter == null,
    );
  }

  void _restoreEmptyWhereMapCenter() {
    _recenterMapForDisplay();
    _syncTimeZoneFromLocation();
    _ensureGpsForEmptyWhere();
  }

  bool get _currentWhereModeHasSelection {
    return switch (_whereMode) {
      EventWhereUiMode.pin => _pickedLocation != null,
      EventWhereUiMode.spots => _linkedSpots.isNotEmpty,
      EventWhereUiMode.lists => _linkedLists.isNotEmpty,
    };
  }

  Future<void> _setWhereMode(EventWhereUiMode mode) async {
    if (_isBusy || _isSchedulePickerOpen) return;
    if (mode == _whereMode) return;

    if (_currentWhereModeHasSelection) {
      var confirmed = false;
      await _withSchedulePickerLock(() async {
        confirmed = await confirmClearEventWhereSelection(
          context,
          currentMode: _whereMode,
        );
      });
      if (!confirmed || !mounted) return;
    }

    final previousCenter = resolveEventTimezoneCoordinates(
      pickedLocation: _pickedLocation,
      linkedSpots: _linkedSpots,
      linkedSpotListSpots: _linkedSpotListSpots,
    );

    setState(() {
      _whereMode = mode;
      _whereMapContinuityCenter = previousCenter;
      if (mode != EventWhereUiMode.pin) {
        _clearPinFields(notify: false);
      }
      if (mode != EventWhereUiMode.spots) {
        _clearSpotFields();
      }
      if (mode != EventWhereUiMode.lists) {
        _clearListFields();
      }
    });
    _restoreEmptyWhereMapCenter();
  }

  Future<void> _openEventWherePicker() async {
    if (_isSchedulePickerOpen) return;
    if (_whereMode == EventWhereUiMode.lists) {
      await _addLinkedList();
      return;
    }
    await _ensureGpsForEmptyWhere();
    if (!mounted) return;
    final pickingSpots = _whereMode == EventWhereUiMode.spots;
    final result = await ExploreEntityPickerScreen.show(
      context,
      config: ExploreEntityPickerConfig(
        mode: pickingSpots
            ? ExploreEntityPickerMode.spotsOnly
            : ExploreEntityPickerMode.locationOnly,
        allowMultipleSpots: pickingSpots,
        initialLocation: pickingSpots ? null : _pickedLocation,
        initialSpots: pickingSpots
            ? List<Spot>.from(_linkedSpots)
            : const <Spot>[],
        initialCenter: resolveEventWherePickerCenter(
          pin: _pickedLocation,
          continuity: _whereMapContinuityCenter,
          gps: _gpsLatLng,
        ),
        usageTip: LocationPickerUsageTip.addEvent,
      ),
    );
    if (result == null || !mounted) return;
    if (pickingSpots) {
      final spots = result.spots.isNotEmpty
          ? result.spots
          : (result.spot != null ? [result.spot!] : const <Spot>[]);
      if (spots.isEmpty) return;
      _applySpotsType(spots);
      _recenterMapForDisplay();
      _syncTimeZoneFromLocation();
      return;
    }
    final latLng = result.location;
    if (latLng == null) return;
    _applyPinType(latLng);
    _recenterMapForDisplay();
    await _geocodeLocation(latLng);
    _syncTimeZoneFromLocation();
  }

  Future<void> _addLinkedList() async {
    if (_isSchedulePickerOpen) return;
    SpotList? selected;
    await _withSchedulePickerLock(() async {
      selected = await SpotListSelectionDialog.show(
        context,
        excludeListIds: linkedSpotListIds(_linkedLists).toSet(),
      );
    });
    if (selected == null || !mounted) return;
    final selectedListId = selected!.id;
    if (selectedListId == null ||
        _linkedLists.any((list) => list.id == selectedListId)) {
      return;
    }
    setState(() {
      _whereMode = EventWhereUiMode.lists;
      _whereMapContinuityCenter = null;
      _linkedLists.add(selected!);
      _clearSpotFields();
      _clearPinFields(notify: false);
    });
    await _loadLinkedSpotListSpots();
  }

  bool _typedAddressNeedsResolution() {
    if (_linkedSpots.isNotEmpty || _linkedLists.isNotEmpty) {
      return false;
    }
    final typed = _locationAddressController.text.trim();
    if (typed.isEmpty) return false;
    return typed != _resolvedAddressInput || _pickedLocation == null;
  }

  Future<bool> _resolveTypedAddress() async {
    final l10n = AppLocalizations.of(context)!;
    final typedAddress = _locationAddressController.text.trim();
    if (typedAddress.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.addEventAddressRequiredToResolve)),
      );
      return false;
    }

    setState(() => _isGeocoding = true);
    try {
      final geocodingService = context.read<GeocodingService>();
      final result = await geocodingService.reverseGeocodeAddress(typedAddress);
      if (!mounted) return false;
      if (result == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.addEventAddressNotFound)));
        return false;
      }
      final latitude = result['latitude'] as double?;
      final longitude = result['longitude'] as double?;
      if (latitude == null || longitude == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.addEventAddressNotFound)));
        return false;
      }

      final formattedAddress = (result['address'] as String?)?.trim();
      final acceptedAddress = typedAddress.isNotEmpty
          ? typedAddress
          : (formattedAddress?.isNotEmpty == true ? formattedAddress! : '');
      setState(() {
        _applyPinType(LatLng(latitude, longitude), notify: false);
        _pickedLocation = LatLng(latitude, longitude);
        _address = acceptedAddress;
        _city = result['city'] as String?;
        _countryCode = result['countryCode'] as String?;
        _locationAddressController.text = acceptedAddress;
        _resolvedAddressInput = acceptedAddress;
      });
      _recenterMapForDisplay();
      _syncTimeZoneFromLocation();
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.addEventAddressNotFound)));
      }
      return false;
    } finally {
      if (mounted) setState(() => _isGeocoding = false);
    }
  }

  void _clearLocation() {
    setState(() {
      _pickedLocation = null;
      _address = null;
      _city = null;
      _countryCode = null;
      _resolvedAddressInput = null;
      _whereMapContinuityCenter = null;
      _locationAddressController.clear();
    });
    _restoreEmptyWhereMapCenter();
  }

  Widget _buildLocationAddressSuffixIcon({
    required AppLocalizations l10n,
    required bool fieldsEnabled,
    required bool hasSelectedPin,
  }) {
    if (_isGeocoding) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final needsResolve = _typedAddressNeedsResolution();
    final showSearch = needsResolve || !hasSelectedPin;
    final showClear = hasSelectedPin;

    Widget searchButton() => IconButton(
      icon: const Icon(Icons.search),
      tooltip: l10n.addEventUseAddressButton,
      onPressed: fieldsEnabled ? _resolveTypedAddress : null,
    );

    Widget clearButton() => IconButton(
      icon: const Icon(Icons.clear),
      tooltip: l10n.addEventClearLocationTooltip,
      onPressed: fieldsEnabled ? _clearLocation : null,
    );

    if (showSearch && showClear) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [searchButton(), clearButton()],
      );
    }
    if (showSearch) return searchButton();
    return clearButton();
  }

  Future<DateTime?> _pickDateTime({
    required DateTime initial,
    DateTime? minUtc,
    String? dateHelpText,
    String? timeHelpText,
    String? dateCancelText,
    String? timeCancelText,
  }) async {
    final displayInitial = _displayInSelectedTimeZone(initial);
    final displayMin = minUtc == null
        ? null
        : _displayInSelectedTimeZone(minUtc);
    final pickedDate = await showDatePicker(
      context: context,
      helpText: dateHelpText,
      cancelText: dateCancelText,
      initialDate: displayInitial,
      firstDate: displayMin != null
          ? DateTime(displayMin.year, displayMin.month, displayMin.day)
          : DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: interceptingPickerBuilder,
    );
    if (pickedDate == null || !mounted) return null;

    final pickedTime = await showTimePicker(
      context: context,
      helpText: timeHelpText,
      cancelText: timeCancelText,
      initialTime: TimeOfDay.fromDateTime(displayInitial),
      builder: interceptingPickerBuilder,
    );
    if (pickedTime == null || !mounted) return null;

    return EventScheduleUtils.localDateTimeToUtc(
      DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ),
      timeZone: _selectedTimeZone,
    );
  }

  /// All-day events run from the start of the first day to the end of the last.
  ({DateTime startAt, DateTime? endAt}) _normalizedSchedule() {
    if (!_isDateOnly) return (startAt: _startAt, endAt: _endAt);
    return (
      startAt: EventScheduleUtils.dateStartToUtc(
        _displayInSelectedTimeZone(_startAt),
        timeZone: _selectedTimeZone,
      ),
      endAt: EventScheduleUtils.dateEndToUtc(
        _displayInSelectedTimeZone(_endAt ?? _startAt),
        timeZone: _selectedTimeZone,
      ),
    );
  }

  bool _hasValidWebsiteUrl() {
    final raw = _websiteController.text.trim();
    if (raw.isEmpty) return true;
    final uri = Uri.tryParse(raw);
    return uri != null &&
        uri.hasAuthority &&
        (uri.scheme == 'http' || uri.scheme == 'https');
  }

  String? _effectiveAddressForSubmission() {
    final trimmed = _address?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    if (_pickedLocation == null) return null;
    final l10n = AppLocalizations.of(context)!;
    return l10n.addEventApproxCoordinates(
      _pickedLocation!.latitude.toStringAsFixed(5),
      _pickedLocation!.longitude.toStringAsFixed(5),
    );
  }

  Future<void> _pickImagesFromGallery() async {
    final l10n = AppLocalizations.of(context)!;

    List<XFile> pickedFiles;
    try {
      pickedFiles = await pickImagesFromGallery();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.addSpotPickImagesFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (!mounted || pickedFiles.isEmpty) return;

    setState(() {
      _isPreparingImages = true;
      _imageProcessingMessage = l10n.publicProfileProcessingImage;
    });
    await yieldToUi();

    try {
      final preparedImages = await preparePickedFiles(
        pickedFiles,
        onProgress: ({required current, required total, required phase}) {
          if (!mounted) return;
          setState(() {
            _imageProcessingMessage =
                '${l10n.publicProfileProcessingImage} ${imagePickProgressLabel(current, total)}';
          });
        },
      );

      if (!mounted) return;

      if (preparedImages.isNotEmpty) {
        setState(() {
          for (final prepared in preparedImages) {
            _selectedImages.add(prepared);
          }
        });
      }
    } on ImagePreparationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is ImagePreparationException
                  ? e.message
                  : l10n.addSpotPickImagesFailed,
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPreparingImages = false;
          _imageProcessingMessage = null;
        });
      }
    }
  }

  Future<void> _takePhoto() async {
    final l10n = AppLocalizations.of(context)!;

    final pickedFile = await pickImage(source: ImageSource.camera);
    if (!mounted || pickedFile == null) return;

    setState(() {
      _isPreparingImages = true;
      _imageProcessingMessage = l10n.publicProfileProcessingImage;
    });
    await yieldToUi();

    try {
      final preparedImages = await preparePickedFiles([
        pickedFile,
      ], maxImages: 1);
      if (preparedImages.isNotEmpty && mounted) {
        setState(() => _selectedImages.add(preparedImages.first));
      }
    } on ImagePreparationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.addSpotTakePhotoFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPreparingImages = false;
          _imageProcessingMessage = null;
        });
      }
    }
  }

  void _removeImageAt(int index) {
    setState(() {
      if (index < _selectedImages.length) {
        _selectedImages.removeAt(index);
      }
    });
  }

  void _reorderSelectedImage(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _selectedImages.removeAt(oldIndex);
      _selectedImages.insert(newIndex, item);
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;

    if (_isPreparingImages || _isUploadingImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.publicProfileProcessingImage)),
      );
      return;
    }

    if (!_hasLocationOrLink) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.addEventNeedLocationOrLink)));
      return;
    }

    if (_typedAddressNeedsResolution() && !await _resolveTypedAddress()) {
      return;
    }
    if (!mounted) return;

    final (startAt: normalizedStartAt, endAt: normalizedEndAt) =
        _normalizedSchedule();

    if (normalizedEndAt != null &&
        normalizedEndAt.isBefore(normalizedStartAt)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.addEventEndBeforeStart)));
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (!_hasValidWebsiteUrl()) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.addEventWebsiteInvalid)));
      return;
    }

    final authService = context.read<AuthService>();
    final user = authService.currentUser;
    if (user == null) {
      context.go('/login?redirectTo=${Uri.encodeComponent('/events/add')}');
      return;
    }

    final preparedPhotos = _selectedImages.whereType<PreparedImage>().toList(
      growable: false,
    );
    setState(() {
      _isSubmitting = true;
      _isUploadingImages = preparedPhotos.isNotEmpty;
      _imageProcessingMessage = preparedPhotos.isNotEmpty
          ? l10n.publicProfileUploading
          : l10n.addEventSubmitting;
    });
    await yieldToUi();
    if (!mounted) return;
    try {
      final eventReportService = context.read<EventReportService>();
      final draftService = context.read<EventDraftService>();
      List<String> suggestedPhotoUrls = const <String>[];

      if (preparedPhotos.isNotEmpty) {
        if (preparedPhotos.length > EventReportService.maxSuggestedPhotos) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.addEventMaxPhotos(EventReportService.maxSuggestedPhotos),
              ),
            ),
          );
          return;
        }
        try {
          suggestedPhotoUrls = await eventReportService.uploadSuggestedEventPhotos(
            preparedPhotos,
            onProgress: (current, total) {
              if (!mounted) return;
              setState(() {
                _imageProcessingMessage =
                    '${l10n.publicProfileUploading} ${imagePickProgressLabel(current, total)}';
              });
            },
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                e is ImagePreparationException
                    ? e.message
                    : l10n.addEventUploadPhotosFailed,
              ),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      if (mounted) {
        setState(() {
          _isUploadingImages = false;
          _imageProcessingMessage = l10n.addEventSubmitting;
        });
      }

      final collapsed = collapseEventWhere(
        pin: _pickedLocation,
        spots: _linkedSpots,
        spotListIds: linkedSpotListIds(_linkedLists),
      );
      final isPin = collapsed.kind == EventWhereKind.pin;
      final isSpots = collapsed.kind == EventWhereKind.spots;
      final isList = collapsed.kind == EventWhereKind.list;
      final pin = collapsed.pin;

      final success = await eventReportService.submitEventReport(
        title: _titleController.text,
        description: _descriptionController.text,
        websiteUrl: _websiteController.text.trim().isEmpty
            ? null
            : _websiteController.text.trim(),
        startAt: normalizedStartAt,
        endAt: normalizedEndAt,
        isDateOnly: _isDateOnly,
        timeZone: _selectedTimeZone,
        latitude: isPin ? pin?.latitude : null,
        longitude: isPin ? pin?.longitude : null,
        address: isPin ? _effectiveAddressForSubmission() : null,
        city: isPin ? _city : null,
        countryCode: isPin ? _countryCode : null,
        spotIds: isSpots
            ? collapsed.spots
                  .map((spot) => spot.id)
                  .whereType<String>()
                  .toList()
            : const <String>[],
        spotListIds: isList ? collapsed.spotListIds : const <String>[],
        linkedSpotName: isSpots && collapsed.spots.isNotEmpty
            ? collapsed.spots.map((spot) => spot.name).join(', ')
            : null,
        linkedSpotListName: isList ? _linkedListsDisplayName : null,
        reporterUserId: user.uid,
        reporterName:
            authService.userProfile?.displayName ??
            user.displayName ??
            user.email,
        reporterEmail: user.email,
        suggestedPhotoUrls: suggestedPhotoUrls,
      );

      if (success && _isDraftStored) {
        try {
          await draftService.deleteDraft(user.uid, _draftId!);
        } catch (e) {
          // The event is submitted; the user can still delete the draft.
          debugPrint('Failed to delete submitted event draft: $e');
        }
      }

      if (!mounted) return;
      if (!success) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.addEventSubmitFailed)));
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.addEventSubmitSuccess),
          backgroundColor: Colors.green,
        ),
      );

      _leave(true);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isUploadingImages = false;
          _imageProcessingMessage = null;
        });
      }
    }
  }

  List<Uint8List?> get _selectedImageBytes =>
      _selectedImages.map((image) => image?.bytes).toList();

  Widget _buildWhereSection(AppLocalizations l10n, ThemeData theme) {
    final fieldsEnabled = !_isBusy && !_isGeocoding;
    final hasSelectedPin = _pickedLocation != null;

    return EventWhereSection(
      mode: _whereMode,
      onModeChanged: _setWhereMode,
      enabled: !_isBusy,
      showRequiredIndicator: true,
      mapDisplaySpots: _mapDisplaySpots,
      currentLocation: _displayLocationForMap,
      hasSelectedPin: hasSelectedPin,
      isGettingLocation: _isGettingLocation,
      isSatelliteView: _isSatelliteView,
      isLocationPermissionDenied: _isLocationPermissionDenied,
      blockMapPointers: _isSchedulePickerOpen,
      mapHeroTagPrefix: 'addEvent',
      onRefreshLocation: () => _getCurrentLocation(
        setAsPickedPin: _whereMode == EventWhereUiMode.pin,
      ),
      onPickOnMap: _openEventWherePicker,
      onToggleSatellite: (value) {
        if (_isSchedulePickerOpen) return;
        setState(() => _isSatelliteView = value);
        final searchState = Provider.of<SearchStateService>(
          context,
          listen: false,
        );
        searchState.setSatellite(value);
      },
      onMapCreated: onMapCreated,
      linkedSpots: _linkedSpots,
      linkedLists: _linkedLists,
      onRemoveSpot: (spot) {
        setState(() {
          _linkedSpots.removeWhere((s) => s.id == spot.id);
          if (_linkedSpots.isEmpty) {
            _whereMapContinuityCenter = null;
          }
        });
        _restoreEmptyWhereMapCenter();
      },
      onRemoveList: (list) async {
        setState(() {
          _linkedLists.removeWhere((existing) => existing.id == list.id);
          if (_linkedLists.isEmpty) {
            _whereMapContinuityCenter = null;
          }
        });
        await _loadLinkedSpotListSpots();
        if (!mounted) return;
        _restoreEmptyWhereMapCenter();
      },
      addressField: CustomTextField(
        controller: _locationAddressController,
        labelText: l10n.addEventAddressLabel,
        hintText: l10n.addEventAddressHint,
        prefixIcon: Icons.place_outlined,
        keyboardType: TextInputType.streetAddress,
        textInputAction: TextInputAction.search,
        enabled: fieldsEnabled,
        onChanged: (value) {
          setState(() {
            if (value.trim().isEmpty) {
              _address = null;
              _resolvedAddressInput = null;
            }
          });
        },
        onFieldSubmitted: (_) {
          if (fieldsEnabled) _resolveTypedAddress();
        },
        suffixIconWidget: _buildLocationAddressSuffixIcon(
          l10n: l10n,
          fieldsEnabled: fieldsEnabled,
          hasSelectedPin: hasSelectedPin,
        ),
      ),
    );
  }

  Widget _buildEventBasicsSection(AppLocalizations l10n, bool fieldsEnabled) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomTextField(
              controller: _titleController,
              labelText: l10n.addEventTitleLabel,
              prefixIcon: Icons.event_outlined,
              textCapitalization: TextCapitalization.words,
              enabled: fieldsEnabled,
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) return l10n.addEventTitleRequired;
                if (trimmed.length > 200) return l10n.addEventTitleTooLong;
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _descriptionController,
              labelText: l10n.addEventDescriptionLabel,
              prefixIcon: Icons.description_outlined,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              enabled: fieldsEnabled,
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.length > 2000) {
                  return l10n.addEventDescriptionTooLong;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _websiteController,
              labelText: l10n.addEventWebsiteLabel,
              hintText: l10n.addEventWebsiteHint,
              prefixIcon: Icons.link,
              keyboardType: TextInputType.url,
              enabled: fieldsEnabled,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhenSection(AppLocalizations l10n, ThemeData theme) {
    final fieldsEnabled = !_isBusy;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.addEventWhenSectionTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isDateOnly,
              title: Text(l10n.addEventAllDay),
              onChanged: fieldsEnabled
                  ? (value) {
                      setState(() {
                        _isDateOnly = value;
                        _syncScheduleDisplayControllers();
                      });
                    }
                  : null,
            ),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _scheduleDisplayController,
              labelText: l10n.addEventScheduleLabel,
              prefixIcon: Icons.date_range_outlined,
              readOnly: true,
              enabled: fieldsEnabled,
              onTap: fieldsEnabled ? _pickScheduleFromStart : null,
              suffixIcon: _endAt == null ? Icons.edit_calendar : null,
              suffixIconWidget: _endAt == null
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          tooltip: l10n.addEventClearEndTooltip,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                          onPressed: fieldsEnabled
                              ? () => setState(() {
                                  _endAt = null;
                                  _syncScheduleDisplayControllers();
                                })
                              : null,
                        ),
                        const Icon(Icons.edit_calendar),
                        const SizedBox(width: 8),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _selectedTimeZone,
              decoration: _outlineFieldDecoration(
                theme,
                labelText: l10n.addEventTimezoneLabel,
              ),
              selectedItemBuilder: (context) {
                return _timeZoneOptions
                    .map(
                      (value) => Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _timeZoneShortLabel(value),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    )
                    .toList();
              },
              items: _timeZoneOptions
                  .map(
                    (value) => DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        _timeZoneLabel(value),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: fieldsEnabled
                  ? (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedTimeZone = value;
                        _timeZoneManuallySet = true;
                        _syncScheduleDisplayControllers();
                      });
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final submitBlockReason = _submitBlockReason(l10n);
    final fieldsEnabled = !_isBusy;

    if (_isLoadingDraft || _draftLoadFailed) {
      return PageScaffold(
        title: l10n.draftEditTitle,
        onBack: _leave,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: _isLoadingDraft
                ? const CircularProgressIndicator()
                : Column(
                    children: [
                      Text(l10n.draftLoadFailed, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: _loadDraft,
                        child: Text(l10n.profileRetry),
                      ),
                    ],
                  ),
          ),
        ),
      );
    }

    final mustConfirmLeaving = _isBusy || _hasUnsavedChanges;
    return PopScope(
      canPop: !mustConfirmLeaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && mustConfirmLeaving) _handleBack();
      },
      child: PageScaffold(
        title: widget.draftId == null
            ? l10n.addEventTitle
            : l10n.draftEditTitle,
        onBack: _handleBack,
        handleSystemBack: !mustConfirmLeaving,
        body: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildWhereSection(l10n, theme),
              const SizedBox(height: 16),
              _buildEventBasicsSection(l10n, fieldsEnabled),
              const SizedBox(height: 16),
              _buildWhenSection(l10n, theme),
              const SizedBox(height: 16),
              SpotImageSection(
                selectedImageBytes: _selectedImageBytes,
                existingImageUrls: const <String>[],
                onPickFromGallery: _pickImagesFromGallery,
                onTakePhoto: _takePhoto,
                onRemoveSelectedAt: _removeImageAt,
                onRemoveExistingAt: (_) {},
                onReorderSelected: _reorderSelectedImage,
                sectionTitle: l10n.addEventPhotosSectionTitle,
                showRequiredIndicator: false,
                isProcessingImages: _isPreparingImages,
                processingMessage: _imageProcessingMessage,
              ),
              const SizedBox(height: 24),
              FormSubmitBar(
                onPressed: _canSubmit ? _submit : null,
                idleText: l10n.addEventSubmitButton,
                loadingText: _submitLoadingText(l10n),
                isLoading: _isSubmitting,
                blockReason: submitBlockReason,
                icon: Icons.send_outlined,
              ),
              SaveDraftLink(
                visible: _canSaveDraft,
                isSaving: _isSavingDraft,
                onPressed: _isBusy || _isPreparingImages
                    ? null
                    : _saveDraftAndLeave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
