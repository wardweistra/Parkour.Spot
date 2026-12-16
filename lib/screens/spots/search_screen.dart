import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, debugPrint, listEquals, mapEquals, setEquals;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:uuid/uuid.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../services/event_map_service.dart';
import '../../services/profile_link_service.dart';
import '../../services/admin_events_service.dart';
import '../../services/spot_service.dart';
import '../../models/event_map_pin.dart';
import '../../models/event_interest.dart';
import '../../services/event_interest_service.dart';
import '../../utils/event_interest_utils.dart';
import '../../utils/explore_events_utils.dart';
import '../../utils/explore_spots_utils.dart';
import '../../widgets/event_card.dart';
import '../../widgets/explore_bottom_sheet_header.dart';
import '../../widgets/reserved_regions.dart';
import '../../models/community_activity.dart';
import '../../models/community_activity_lens.dart';
import '../../services/community_activity_service.dart';
import '../../widgets/community_activity_kind_filter.dart';
import '../../widgets/community_activity_stream.dart';
import '../../widgets/spot_check_in_presence.dart'
    show navigateToUserProfileForCheckIn;
import '../../services/sync_source_service.dart';
import '../../services/search_state_service.dart';
import '../../services/url_service.dart';
import '../../services/geocoding_service.dart';
import '../../services/mobile_detection_service.dart';
import '../../services/auth_service.dart';
import '../../services/spot_list_service.dart';
import '../../services/user_locations_of_interest_service.dart';
import '../../models/spot.dart';
import '../../models/spot_list.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/spot_card.dart';
import '../../widgets/linked_upcoming_event_panel.dart';
import '../../widgets/map_orientation_reset_fab.dart';
import '../../widgets/source_details_dialog.dart';
import '../../config/app_config.dart';
import '../../utils/marker_icon_utils.dart';
import '../../utils/marker_tap_resolver.dart';
import '../../utils/spot_rating_utils.dart';
import '../../utils/map_bounds_utils.dart';
import '../../utils/map_button_layout.dart';
import '../../utils/map_camera_utils.dart';
import '../../utils/location_permission_utils.dart';
import '../../utils/upcoming_linked_events_utils.dart';
import '../../utils/explore_search_autocomplete.dart';
import '../../widgets/explore_entity_picker/explore_entity_picker_config.dart';
import '../../constants/spot_attributes.dart';
import '../../l10n/app_localizations.dart';

/// Stateful overlay for autocomplete suggestions; manages ScrollController lifecycle.
class _AutocompleteOverlayContent extends StatefulWidget {
  final List<Map<String, dynamic>> optionsList;
  final int? currentSelection;
  final void Function(Map<String, dynamic>) onSelected;
  final bool isLoading;

  const _AutocompleteOverlayContent({
    required this.optionsList,
    required this.currentSelection,
    required this.onSelected,
    this.isLoading = false,
  });

  @override
  State<_AutocompleteOverlayContent> createState() =>
      _AutocompleteOverlayContentState();
}

class _AutocompleteOverlayContentState
    extends State<_AutocompleteOverlayContent> {
  late ScrollController _scrollController;

  /// Last highlight index we scrolled to match. RawAutocomplete defaults highlight to 0; we must
  /// not re-sync scroll on every rebuild or [animateTo(0)] fights manual scrolling (web/desktop).
  int? _lastSyncedHighlightIndex;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool _optionsListMeaningfullyChanged(
    List<Map<String, dynamic>> oldList,
    List<Map<String, dynamic>> newList,
  ) {
    if (oldList.length != newList.length) return true;
    if (newList.isEmpty) return false;
    String descAt(List<Map<String, dynamic>> list, int i) =>
        list[i]['description'] as String? ?? '';
    return descAt(oldList, 0) != descAt(newList, 0) ||
        descAt(oldList, oldList.length - 1) !=
            descAt(newList, newList.length - 1);
  }

  @override
  void didUpdateWidget(_AutocompleteOverlayContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_optionsListMeaningfullyChanged(
      oldWidget.optionsList,
      widget.optionsList,
    )) {
      _lastSyncedHighlightIndex = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        _scrollController.jumpTo(0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final optionsList = widget.optionsList;
    final currentSelection = widget.currentSelection;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (currentSelection == null || currentSelection >= optionsList.length) {
        return;
      }
      if (currentSelection == _lastSyncedHighlightIndex) {
        return;
      }
      _lastSyncedHighlightIndex = currentSelection;
      const itemHeight = 48.0;
      final targetOffset = currentSelection * itemHeight;
      _scrollController.animateTo(
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      );
    });

    return TextFieldTapRegion(
      child: PointerInterceptor(
        child: Material(
          elevation: 4.0,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(4),
              shrinkWrap: true,
              itemCount: optionsList.length + (widget.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= optionsList.length) {
                  return const ListTile(
                    dense: true,
                    leading: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                final option = optionsList[index];
                final optionType = option['optionType'] as String? ?? 'place';
                final isSpotSuggestion = optionType == 'spot';
                final isEventSuggestion = optionType == 'event';
                final description = option['description'] as String? ?? '';
                final secondary = option['secondary'] as String?;
                final isSelected = currentSelection == index;
                final colorScheme = Theme.of(context).colorScheme;
                final leadingIcon = isSpotSuggestion
                    ? (isSelected ? Icons.place : Icons.place_outlined)
                    : isEventSuggestion
                    ? (isSelected ? Icons.event : Icons.event_outlined)
                    : (isSelected ? Icons.public : Icons.public_outlined);

                return ListTile(
                  leading: Icon(leadingIcon, color: colorScheme.primary),
                  dense: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  selected: isSelected,
                  selectedTileColor: colorScheme.primary.withValues(
                    alpha: 0.15,
                  ),
                  title: Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: isSelected
                        ? TextStyle(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          )
                        : null,
                  ),
                  subtitle: secondary != null
                      ? Text(
                          secondary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: isSelected
                              ? TextStyle(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.8,
                                  ),
                                )
                              : null,
                        )
                      : null,
                  onTap: () => widget.onSelected(option),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// Helper widget to ensure icons render properly on mobile web
class ReliableIcon extends StatelessWidget {
  final IconData icon;
  final double? size;
  final Color? color;

  const ReliableIcon({super.key, required this.icon, this.size, this.color});

  @override
  Widget build(BuildContext context) {
    // On mobile web, sometimes Material Icons don't render properly
    // This provides a fallback with better error handling
    if (kIsWeb) {
      // For web, use a more explicit approach to ensure icons load
      return Icon(
        icon,
        size: size,
        color: color,
        // Add explicit font family for web
        textDirection: TextDirection.ltr,
      );
    }

    return Icon(icon, size: size, color: color);
  }
}

/// Selected explore pins stack above latitude-ordered pins but below overlays.
const int _exploreSelectedMarkerZBase = 8000;

/// Signed-in user's own relation to a spot, shown on Explore pins.
enum _SpotTrackingStatus { wantToVisit, visited }

/// Event artwork replaces the spot pin, including when that spot is selected
/// and not in the active list.
bool _exploreSpotDrawnAsEventPin({
  required bool isSelected,
  required bool isHighlighted,
  required bool hasEvent,
}) {
  return (hasEvent && !isSelected && !isHighlighted) ||
      (isSelected && hasEvent && !isHighlighted);
}

class _PendingExploreMarker {
  const _PendingExploreMarker({
    required this.latitude,
    required this.isSelected,
    required this.build,
  });

  final double latitude;
  final bool isSelected;
  final Marker Function(int zIndex) build;
}

class SearchScreen extends StatefulWidget {
  final String? initialLocationQuery;
  final String? initialListId;

  const SearchScreen({
    super.key,
    this.initialLocationQuery,
    this.initialListId,
  });

  @override
  State<SearchScreen> createState() => SearchScreenState();
}

class SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  /// Keep the map (and its markers, camera and loaded data) alive while the
  /// user is on another Explore tab, instead of rebuilding it on return.
  @override
  bool get wantKeepAlive => true;

  GoogleMapController? _mapController;
  final MarkerTapResolver _markerTapResolver = MarkerTapResolver(
    pinHeightDp: MarkerIconUtils.mapPinBrowseLogicalHeight,
  );
  final Map<String, LatLng> _markerTapPositions = {};
  final Map<String, VoidCallback> _markerTapActions = {};
  final Completer<void> _mapReady = Completer<void>();

  /// True when the map was created while its tab was not yet activated (e.g.
  /// built during a swipe). The state is kept alive, so a map returning from
  /// another tab keeps its tiles and needs no refresh.
  bool _mapCreatedOffScreen = false;

  /// [onMapTabActivated] ran before the map existed, so it is created on-screen.
  bool _mapTabActivatedBeforeMapCreated = false;

  /// Bumped by every camera intent; a pending async camera move only applies
  /// if the generation it captured is still current.
  int _cameraIntentGeneration = 0;
  // Bumped on each map data load so a slower, older response (e.g. the
  // default location's spots) can't overwrite a newer view's results.
  int _mapDataLoadGeneration = 0;
  bool _isResolvingInitialLocation = false;
  bool _initialLocationApplied = false;
  bool _isGettingLocation = false;
  bool _isLocationPermissionDenied = false;
  bool _isSatelliteView = false;
  bool _isBottomSheetOpen = false; // Start collapsed by default

  /// Floor for the collapsed sheet so header chrome (logo, mode pills, chevron)
  /// always fits; 9% of short web viewports can dip below content height.
  static const double _collapsedBottomSheetMinHeight = 80;

  static const double _collapsedBottomSheetHeightFraction = 0.09;
  static const double _expandedBottomSheetHeightFraction = 0.75;
  Position? _currentPosition;
  BitmapDescriptor? _spotDefaultIcon;
  BitmapDescriptor? _spotSelectedIcon;
  BitmapDescriptor? _spotHighlightedIcon;
  BitmapDescriptor? _spotSelectedHighlightedIcon;
  BitmapDescriptor? _spotAboveAverageIcon;
  BitmapDescriptor? _spotWantToVisitIcon;
  BitmapDescriptor? _spotWantToVisitSelectedIcon;
  BitmapDescriptor? _spotVisitedIcon;
  BitmapDescriptor? _spotVisitedSelectedIcon;
  BitmapDescriptor? _spotListWantToVisitIcon;
  BitmapDescriptor? _spotListWantToVisitSelectedIcon;
  BitmapDescriptor? _spotListVisitedIcon;
  BitmapDescriptor? _spotListVisitedSelectedIcon;
  BitmapDescriptor? _addSpotPinIcon;
  AuthService? _authServiceRef;
  Set<String> _wantToVisitSpotIds = {};
  Set<String> _visitedSpotIds = {};
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late final ExploreAutocompleteSession _autocompleteSession;
  String _searchQuery = '';
  String? _placesSessionToken;
  List<Spot> _visibleSpots = [];
  List<Spot> _loadedSpots = []; // Spots loaded for the current map view
  Set<Marker> _markers = {};
  Spot? _selectedSpot;
  EventMapPin? _selectedEventPin;
  bool _isLoadingSpotsForView =
      false; // Loading state for spots within current view
  bool _isSearchingLocation = false; // Loading state for location search
  int? _totalSpotsInView; // Total unfiltered spots in current bounds
  int? _bestShownCount; // Number of ranked spots returned (up to 100)
  List<EventMapPin> _loadedEventPins = [];
  Map<String, EventMapPin> _eventPinBySpotId = {};
  bool _isLoadingEventsForView = false;
  CommunityActivityFeed _loadedCommunityFeed = CommunityActivityFeed.empty;
  bool _isLoadingCommunityForView = false;
  bool _isLoadingMoreCommunityPast = false;
  bool _isLoadingMoreCommunityUpcoming = false;
  double? _communityMinLat;
  double? _communityMaxLat;
  double? _communityMinLng;
  double? _communityMaxLng;

  /// True when the last community-stream load for this view failed; spots
  /// and events still load independently.
  bool _communityLoadFailed = false;

  /// False until the first map-data load for this screen finishes, so the
  /// header does not claim "0 spots" before anything has been fetched.
  bool _hasLoadedMapData = false;
  final ValueNotifier<String> _exploreListMode = ValueNotifier(
    ExploreBottomSheetHeader.modeSpots,
  );

  /// Kind lens for the activities stream (All / Events / Sessions / Contributions).
  CommunityActivityLens _communityLens = CommunityActivityLens.all;

  /// Bumped on each community reload so stale lens/map responses are ignored.
  int _communityLoadGeneration = 0;
  BitmapDescriptor? _eventIcon;
  BitmapDescriptor? _eventSelectedIcon;
  BitmapDescriptor? _eventGoingIcon;
  BitmapDescriptor? _eventGoingSelectedIcon;
  BitmapDescriptor? _eventInterestedIcon;
  BitmapDescriptor? _eventInterestedSelectedIcon;

  /// Signed-in user's RSVPs, so Going / Interested event pins stay live.
  StreamSubscription<List<EventInterest>>? _eventInterestSub;
  String? _eventInterestUserId;
  List<EventInterest> _myEventInterests = const [];

  /// RSVP'd event id → native event id (duplicates have no map pins).
  final Map<String, String> _interestNativeIdByEventId = {};
  final Set<String> _interestIdsResolving = {};
  Map<String, EventInterestStatus> _eventInterestByNativeId = const {};
  late AnimationController _bottomSheetAnimationController;
  late CurvedAnimation _bottomSheetAnimation;
  late PageController _imagePageController;
  double _dragStartY = 0.0;
  bool _isDragging = false;
  double _lastKnownZoom = 14.0;
  final ValueNotifier<CameraPosition?> _cameraPosition = ValueNotifier(null);
  // Filters
  bool _hasImagesOnly = false;
  String? _filterArea; // "amenities" | "source" | null (default = amenities)
  String? _selectedSpotSource; // null = all sources, "" = native only, string = specific source ID
  List<String> _spotAccess =
      []; // when amenities: ["public", "restricted", "paid"] for OR query
  bool? _spotFacilitiesCovered; // when amenities: true = "yes"
  bool? _spotFacilitiesLighting; // when amenities: true = "yes"
  bool? _spotFacilitiesWaterTap; // when amenities: true = "yes"
  bool? _spotFacilitiesToilet; // when amenities: true = "yes"
  bool? _spotFacilitiesParking; // when amenities: true = "yes"
  List<String> _goodFor = []; // when amenities: array-contains-any
  List<String> _spotFeatures = []; // when amenities: array-contains-any
  String _attributeFilterMode = 'goodFor'; // "goodFor" | "spotFeatures"
  bool _showFiltersDialog = false; // Controls filters dialog visibility
  bool _hasRequestedSyncSourcesForFilters = false;
  SpotService? _spotServiceRef; // To attach a listener for spot updates
  SyncSourceService?
  _syncSourceServiceRef; // To attach a listener for sync source updates
  SearchStateService?
  _searchStateServiceRef; // To attach a listener for search state updates
  LatLng? _longPressedLocation; // Location from long press on map
  Timer? _longPressTimer; // Timer for detecting long press on mobile web
  Offset? _longPressStartPosition; // Starting position for long press detection
  bool _longPressHandled =
      false; // Flag to track if long press was successfully handled
  String? _spotIdToLocate; // Spot ID to locate from query parameter
  String? _eventIdToLocate; // Event ID to locate from query parameter
  String? _locateSpotInFlight; // Prevents overlapping locate-by-id work
  Timer? _locationPollingTimer; // Timer for polling user location periodically
  // Spot list highlighting
  String? _selectedListId; // Currently selected spot list ID
  String? _selectedListName; // Name of the selected spot list
  SpotList? _selectedList; // Full spot list object for preview
  bool _showListPreview = false; // Whether to show the list preview card
  Future<LinkedSpotEvents>? _linkedSpotListEventsFuture;
  Set<String> _highlightedSpotIds = {}; // Spot IDs from selected list
  DateTime? _lastAutocompleteSpotSelection; // Guard against mobile tap-through

  void _onSpotsChanged() {
    if (mounted) {
      _updateVisibleSpots();
    }
  }

  void _onSyncSourcesChanged() {
    // Sync sources changed - no action needed for single source selection
  }

  void _onSearchStateChanged() {
    if (!mounted) return;
    final searchState = _searchStateServiceRef;
    if (searchState == null) return;

    // Update local state from SearchStateService
    final newHasImagesOnly = searchState.hasImagesOnly;
    final newFilterArea = searchState.filterArea;
    final newSelectedSpotSource = searchState.selectedSpotSource;
    final newSpotAccess = List<String>.from(searchState.spotAccess);
    final newSpotFacilitiesCovered = searchState.spotFacilitiesCovered;
    final newSpotFacilitiesLighting = searchState.spotFacilitiesLighting;
    final newSpotFacilitiesWaterTap = searchState.spotFacilitiesWaterTap;
    final newSpotFacilitiesToilet = searchState.spotFacilitiesToilet;
    final newSpotFacilitiesParking = searchState.spotFacilitiesParking;
    final newGoodFor = List<String>.from(searchState.goodFor);
    final newSpotFeatures = List<String>.from(searchState.spotFeatures);
    final newAttributeFilterMode = searchState.attributeFilterMode;
    final newIsSatelliteView = searchState.isSatellite;
    final newSelectedListId = searchState.selectedListId;

    final filterChanged =
        _hasImagesOnly != newHasImagesOnly ||
        _filterArea != newFilterArea ||
        _selectedSpotSource != newSelectedSpotSource ||
        !listEquals(_spotAccess, newSpotAccess) ||
        _spotFacilitiesCovered != newSpotFacilitiesCovered ||
        _spotFacilitiesLighting != newSpotFacilitiesLighting ||
        _spotFacilitiesWaterTap != newSpotFacilitiesWaterTap ||
        _spotFacilitiesToilet != newSpotFacilitiesToilet ||
        _spotFacilitiesParking != newSpotFacilitiesParking ||
        !listEquals(_goodFor, newGoodFor) ||
        !listEquals(_spotFeatures, newSpotFeatures) ||
        _attributeFilterMode != newAttributeFilterMode;
    final listIdChanged = _selectedListId != newSelectedListId;

    setState(() {
      _isSatelliteView = newIsSatelliteView;
      _hasImagesOnly = newHasImagesOnly;
      _filterArea = newFilterArea;
      _selectedSpotSource = newSelectedSpotSource;
      _spotAccess = newSpotAccess;
      _spotFacilitiesCovered = newSpotFacilitiesCovered;
      _spotFacilitiesLighting = newSpotFacilitiesLighting;
      _spotFacilitiesWaterTap = newSpotFacilitiesWaterTap;
      _spotFacilitiesToilet = newSpotFacilitiesToilet;
      _spotFacilitiesParking = newSpotFacilitiesParking;
      _goodFor = newGoodFor;
      _spotFeatures = newSpotFeatures;
      _attributeFilterMode = newAttributeFilterMode;
      _selectedListId = newSelectedListId;
    });

    if (listIdChanged) {
      if (newSelectedListId != null) {
        _loadSpotList(newSelectedListId);
      } else {
        setState(() {
          _selectedList = null;
          _selectedListName = null;
          _showListPreview = false;
          _linkedSpotListEventsFuture = null;
          _highlightedSpotIds.clear();
          _markers = _rebuildMarkers();
        });
        if (_mapController != null) {
          _loadMapDataForCurrentView();
        }
      }
    }

    if (filterChanged && _mapController != null) {
      _loadMapDataForCurrentView();
    } else if (filterChanged) {
      _updateVisibleSpots();
    }
  }

  bool _hasActiveFilters() {
    final searchState = _searchStateServiceRef;
    // Match _buildFilters / spot queries: null means default amenities, not "source".
    if ((_filterArea ?? 'amenities') == 'amenities') {
      return _hasImagesOnly ||
          _spotAccess.isNotEmpty ||
          _spotFacilitiesCovered == true ||
          _spotFacilitiesLighting == true ||
          _spotFacilitiesWaterTap == true ||
          _spotFacilitiesToilet == true ||
          _spotFacilitiesParking == true ||
          _goodFor.isNotEmpty ||
          _spotFeatures.isNotEmpty;
    }
    final hasFolderFilter =
        _selectedSpotSource != null &&
        _selectedSpotSource!.isNotEmpty &&
        searchState != null &&
        searchState
            .getSelectedFoldersForSource(_selectedSpotSource!)
            .isNotEmpty;
    return _selectedSpotSource != null || hasFolderFilter;
  }

  @override
  void initState() {
    super.initState();
    // Removed automatic location fetching - now user-controlled
    _autocompleteSession = ExploreAutocompleteSession(
      config: const ExploreEntityPickerConfig(
        mode: ExploreEntityPickerMode.spotsAndEvents,
      ),
      fetchPlaces: ({required query, sessionToken, mapCenter}) {
        return Provider.of<GeocodingService>(
          context,
          listen: false,
        ).placesAutocomplete(
          input: query,
          sessionToken: sessionToken,
          biasLat: mapCenter?.latitude,
          biasLng: mapCenter?.longitude,
          radiusMeters: 50000,
        );
      },
      fetchSpots: ({required query}) {
        return Provider.of<SpotService>(
          context,
          listen: false,
        ).searchSpotsByTitle(query: query, limit: 6);
      },
      fetchEvents: ({required query}) {
        return Provider.of<AdminEventsService>(
          context,
          listen: false,
        ).searchEventsByTitle(query: query, limit: 6);
      },
      mapCenterProvider: _mapCenterFromSearchState,
      placesSessionTokenProvider: () {
        _placesSessionToken ??= const Uuid().v4();
        return _placesSessionToken;
      },
    );
    _autocompleteSession.addListener(_onAutocompleteSessionChanged);
    _searchFocusNode.addListener(_onSearchFocusChanged);
    if (widget.initialLocationQuery != null &&
        widget.initialLocationQuery!.isNotEmpty) {
      _searchQuery = widget.initialLocationQuery!;
      _searchController.text = widget.initialLocationQuery!;
      _isResolvingInitialLocation = true;
      unawaited(_resolveInitialLocation());
    }
    _searchController.addListener(_onSearchChanged);

    // Check permission status on initialization to show correct icon
    _checkLocationPermission();

    // Set initial list ID - prioritize URL parameter, then fall back to stored value
    // Will be set from SearchStateService in post-frame callback if not provided via URL

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadSpotIcons();
      }
    });

    // Initialize bottom sheet animation (0 = collapsed, 1 = expanded).
    // Absolute heights are resolved at layout time so collapsed keeps a min size.
    _bottomSheetAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _bottomSheetAnimation = CurvedAnimation(
      parent: _bottomSheetAnimationController,
      curve: Curves.easeInOut,
    );

    // Initialize image page controller
    _imagePageController = PageController();

    // Initialize provider references and listeners.
    // Safe to call with listen: false in initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Listen to SearchStateService changes to update filters when storage loads
      _searchStateServiceRef = Provider.of<SearchStateService>(
        context,
        listen: false,
      );
      _searchStateServiceRef!.addListener(_onSearchStateChanged);

      // Initial state load (will be updated when storage finishes loading via listener)
      // Prioritize URL parameter over stored value
      final listIdFromUrl = widget.initialListId;
      final listIdFromStorage = _searchStateServiceRef!.selectedListId;
      final initialListId = listIdFromUrl ?? listIdFromStorage;

      // If URL has a listId, save it to storage
      if (listIdFromUrl != null && listIdFromUrl != listIdFromStorage) {
        _searchStateServiceRef!.setSelectedListId(listIdFromUrl);
      }

      setState(() {
        _isSatelliteView = _searchStateServiceRef!.isSatellite;
        _hasImagesOnly = _searchStateServiceRef!.hasImagesOnly;
        _filterArea = _searchStateServiceRef!.filterArea;
        _selectedSpotSource = _searchStateServiceRef!.selectedSpotSource;
        _spotAccess = List<String>.from(_searchStateServiceRef!.spotAccess);
        _spotFacilitiesCovered = _searchStateServiceRef!.spotFacilitiesCovered;
        _spotFacilitiesLighting =
            _searchStateServiceRef!.spotFacilitiesLighting;
        _spotFacilitiesWaterTap =
            _searchStateServiceRef!.spotFacilitiesWaterTap;
        _spotFacilitiesToilet = _searchStateServiceRef!.spotFacilitiesToilet;
        _spotFacilitiesParking = _searchStateServiceRef!.spotFacilitiesParking;
        _goodFor = List<String>.from(_searchStateServiceRef!.goodFor);
        _spotFeatures = List<String>.from(_searchStateServiceRef!.spotFeatures);
        _attributeFilterMode = _searchStateServiceRef!.attributeFilterMode;
        _selectedListId = initialListId;
      });

      // If we have a list ID (from URL or storage), load it
      if (initialListId != null) {
        _loadSpotList(initialListId);
        // If listId came from URL (not storage), we'll open the preview card
        // after the map is ready (handled in onMapCreated)
      }

      // Listen to SpotService changes to refresh visible spots when data updates
      _spotServiceRef = Provider.of<SpotService>(context, listen: false);
      _spotServiceRef!.addListener(_onSpotsChanged);

      // Listen to SyncSourceService changes to update selected sources
      _syncSourceServiceRef = Provider.of<SyncSourceService>(
        context,
        listen: false,
      );
      _syncSourceServiceRef!.addListener(_onSyncSourcesChanged);

      // Listen to AuthService so want-to-visit / visited pins follow the
      // signed-in user's profile (sign-in, sign-out, marking a spot).
      _authServiceRef = Provider.of<AuthService>(context, listen: false);
      _authServiceRef!.addListener(_onSpotTrackingChanged);
      _onSpotTrackingChanged();

      unawaited(
        warmupExploreAutocomplete(
          geocoding: Provider.of<GeocodingService>(context, listen: false),
          spotService: _spotServiceRef!,
          eventsService: Provider.of<AdminEventsService>(
            context,
            listen: false,
          ),
        ),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check for locateSpotId / locateEventId query parameters (only if not already set)
    if (_spotIdToLocate == null || _eventIdToLocate == null) {
      try {
        final routerState = GoRouterState.of(context);
        if (_spotIdToLocate == null) {
          final locateSpotId = routerState.uri.queryParameters['locateSpotId'];
          if (locateSpotId != null && locateSpotId.isNotEmpty) {
            _spotIdToLocate = locateSpotId;
          }
        }
        if (_eventIdToLocate == null) {
          final locateEventId =
              routerState.uri.queryParameters['locateEventId'];
          if (locateEventId != null && locateEventId.isNotEmpty) {
            _eventIdToLocate = locateEventId;
          }
        }
      } catch (e) {
        // Ignore errors when accessing router state
      }
    }
  }

  /// Called when the map tab becomes visible. Processes locateSpotId/locateEventId/listId from
  /// the URL and refreshes map tiles (fixes "one tile" issue when map was built off-screen).
  void onMapTabActivated() {
    if (!mounted) return;

    String? locateSpotId;
    String? locateEventId;
    String? listIdFromUrl;
    try {
      final state = GoRouterState.of(context);
      locateSpotId = state.uri.queryParameters['locateSpotId'];
      locateEventId = state.uri.queryParameters['locateEventId'];
      listIdFromUrl = state.uri.queryParameters['listId'];
    } catch (_) {}

    final listId = listIdFromUrl ?? widget.initialListId;
    final hasPendingInitialLocation =
        (widget.initialLocationQuery?.isNotEmpty ?? false) &&
        !_initialLocationApplied;
    final hasFocusIntent =
        (locateSpotId != null && locateSpotId.isNotEmpty) ||
        (locateEventId != null && locateEventId.isNotEmpty) ||
        (listId != null && listId.isNotEmpty) ||
        hasPendingInitialLocation;

    // Zoom nudge forces tile refresh when map was built off-screen. Skip when
    // we have list/locate - the subsequent camera move will achieve the same -
    // and when the kept-alive map was already shown (the nudge moves the camera,
    // which would refetch spots and events for an unchanged view).
    final mapBuiltOffScreen = _mapCreatedOffScreen;
    _mapCreatedOffScreen = false;
    if (_mapController == null) _mapTabActivatedBeforeMapCreated = true;
    if (_mapController != null && mapBuiltOffScreen && !hasFocusIntent) {
      _mapController!.getZoomLevel().then((zoom) async {
        if (!mounted || _mapController == null) return;
        await _mapController!.animateCamera(CameraUpdate.zoomTo(zoom + 0.01));
        if (mounted && _mapController != null) {
          await _mapController!.animateCamera(CameraUpdate.zoomTo(zoom));
        }
      });
    }

    if (listId != null && listId.isNotEmpty) {
      _searchStateServiceRef?.setSelectedListId(listId);
      setState(() => _selectedListId = listId);
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && _mapController != null) {
          _openSpotListPreview(listId);
        }
      });
    }

    if (locateSpotId != null && locateSpotId.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _locateSpotById(locateSpotId!);
      });
    }

    if (locateEventId != null && locateEventId.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _locateEventById(locateEventId!);
      });
    }
  }

  /// Called when another Explore tab is shown. The kept-alive search field
  /// would otherwise keep focus (and the keyboard) while hidden.
  void onMapTabDeactivated() {
    _searchFocusNode.unfocus();
  }

  @override
  void dispose() {
    _cameraMoveDebounce?.cancel();
    _longPressTimer?.cancel();
    _locationPollingTimer?.cancel();
    _mapController = null;
    _cameraPosition.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchFocusNode.removeListener(_onSearchFocusChanged);
    _autocompleteSession.removeListener(_onAutocompleteSessionChanged);
    _autocompleteSession.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _bottomSheetAnimation.dispose();
    _bottomSheetAnimationController.dispose();
    _imagePageController.dispose();
    _exploreListMode.dispose();
    // Remove listeners
    _spotServiceRef?.removeListener(_onSpotsChanged);
    _syncSourceServiceRef?.removeListener(_onSyncSourcesChanged);
    _searchStateServiceRef?.removeListener(_onSearchStateChanged);
    _authServiceRef?.removeListener(_onSpotTrackingChanged);
    _eventInterestSub?.cancel();
    super.dispose();
  }

  /// Syncs the signed-in user's tracked spot IDs and rebuilds markers only
  /// when they actually changed (AuthService notifies for many reasons).
  void _onSpotTrackingChanged() {
    if (!mounted) return;
    _syncEventInterestSubscription();
    final profile = _authServiceRef?.isAuthenticated == true
        ? _authServiceRef?.userProfile
        : null;
    final wantToVisit = (profile?.wantToVisit ?? const <String>[]).toSet();
    final visited = (profile?.visited ?? const <String>[]).toSet();
    if (setEquals(wantToVisit, _wantToVisitSpotIds) &&
        setEquals(visited, _visitedSpotIds)) {
      return;
    }
    setState(() {
      _wantToVisitSpotIds = wantToVisit;
      _visitedSpotIds = visited;
      _markers = _rebuildMarkers();
    });
  }

  /// (Re)subscribes to the user's RSVPs when the signed-in user changes.
  void _syncEventInterestSubscription() {
    final String? userId = _authServiceRef?.isAuthenticated == true
        ? _authServiceRef?.currentUser?.uid
        : null;
    if (userId == _eventInterestUserId && _eventInterestSub != null) return;
    _eventInterestUserId = userId;
    _eventInterestSub?.cancel();
    _eventInterestSub = null;
    if (userId == null) {
      _applyEventInterests(const []);
      return;
    }
    _eventInterestSub = context
        .read<EventInterestService>()
        .watchMyInterests()
        .listen(
          _applyEventInterests,
          onError: (Object e, StackTrace st) {
            debugPrint('Explore event interests stream failed: $e\n$st');
          },
        );
  }

  void _applyEventInterests(List<EventInterest> interests) {
    if (!mounted) return;
    _myEventInterests = interests;
    _recomputeEventInterestStatuses();
    unawaited(_resolveInterestNativeIds());
  }

  void _recomputeEventInterestStatuses() {
    final next = eventInterestStatusByNativeEventId(
      _myEventInterests,
      _interestNativeIdByEventId,
    );
    if (mapEquals(next, _eventInterestByNativeId)) return;
    setState(() {
      _eventInterestByNativeId = next;
      _markers = _rebuildMarkers();
    });
  }

  /// Looks up RSVP'd events not already known to be native, so RSVPs on a
  /// duplicate listing light up the native event's pin. Cached per session.
  Future<void> _resolveInterestNativeIds() async {
    final pinEventIds = _loadedEventPins.map((p) => p.eventId).toSet();
    final unknown = _myEventInterests
        .map((i) => i.eventId.trim())
        .where(
          (id) =>
              id.isNotEmpty &&
              !pinEventIds.contains(id) &&
              !_interestNativeIdByEventId.containsKey(id) &&
              !_interestIdsResolving.contains(id),
        )
        .toSet();
    if (unknown.isEmpty) return;
    _interestIdsResolving.addAll(unknown);
    try {
      final events = await context.read<EventInterestService>().getEventsByIds(
        unknown,
      );
      for (final id in unknown) {
        final event = events[id];
        _interestNativeIdByEventId[id] = event == null
            ? id
            : (canonicalEventInterestEventId(event) ?? id);
      }
    } catch (e, st) {
      debugPrint('Explore could not resolve RSVP event ids: $e\n$st');
    } finally {
      _interestIdsResolving.removeAll(unknown);
    }
    if (mounted) _recomputeEventInterestStatuses();
  }

  /// Event pin artwork, swapped for Going / Interested when the user RSVP'd.
  BitmapDescriptor _eventMarkerIcon(
    String eventId, {
    required bool isSelected,
  }) {
    switch (_eventInterestByNativeId[eventId]) {
      case EventInterestStatus.going:
        final icon = isSelected ? _eventGoingSelectedIcon : _eventGoingIcon;
        if (icon != null) return icon;
      case EventInterestStatus.interested:
        final icon = isSelected
            ? _eventInterestedSelectedIcon
            : _eventInterestedIcon;
        if (icon != null) return icon;
      case null:
        break;
    }
    return (isSelected ? (_eventSelectedIcon ?? _eventIcon) : _eventIcon) ??
        BitmapDescriptor.defaultMarker;
  }

  _SpotTrackingStatus? _trackingStatusFor(String? spotId) {
    if (spotId == null) return null;
    if (_visitedSpotIds.contains(spotId)) return _SpotTrackingStatus.visited;
    if (_wantToVisitSpotIds.contains(spotId)) {
      return _SpotTrackingStatus.wantToVisit;
    }
    return null;
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
    if (_searchFocusNode.hasFocus) {
      _autocompleteSession.onQueryChanged(_searchController.text);
    }
  }

  void _onSearchFocusChanged() {
    if (_searchFocusNode.hasFocus) {
      final query = _searchController.text.trim();
      if (query.isNotEmpty) {
        _autocompleteSession.onQueryChanged(query);
      }
    } else {
      _autocompleteSession.clear();
    }
    if (mounted) setState(() {});
  }

  void _onAutocompleteSessionChanged() {
    if (mounted) setState(() {});
  }

  LatLng? _mapCenterFromSearchState() {
    final lat = _searchStateServiceRef?.centerLat;
    final lng = _searchStateServiceRef?.centerLng;
    if (lat == null || lng == null) return null;
    return LatLng(lat, lng);
  }

  void _toggleFiltersDialog() {
    final shouldOpen = !_showFiltersDialog;
    if (shouldOpen) {
      // Collapse suggestions before showing filters.
      if (_searchFocusNode.hasFocus) {
        _searchFocusNode.unfocus();
      }
      _autocompleteSession.clear();
    }
    setState(() {
      _showFiltersDialog = shouldOpen;
    });

    // Let the dialog paint first, then load source metadata in the background.
    if (shouldOpen && (_filterArea ?? 'amenities') == 'source') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ensureSyncSourcesLoaded();
      });
    }
  }

  void _showSourceDetailsDialog(String sourceId) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => SourceDetailsDialog(sourceId: sourceId),
    );
  }

  void _ensureSyncSourcesLoaded({bool force = false}) {
    final syncService =
        _syncSourceServiceRef ??
        Provider.of<SyncSourceService>(context, listen: false);

    if (syncService.isLoadingSummaries) return;
    if (!force) {
      if (syncService.sourceSummaries.isNotEmpty) return;
      if (_hasRequestedSyncSourcesForFilters &&
          syncService.summariesError == null) {
        return;
      }
    }

    _hasRequestedSyncSourcesForFilters = true;
    unawaited(
      syncService.fetchSyncSourceSummaries(includeInactive: false).whenComplete(
        () {
          if (syncService.summariesError != null) {
            _hasRequestedSyncSourcesForFilters = false;
          }
        },
      ),
    );
  }

  // Removed debounce-based suggestion fetching; Autocomplete.optionsBuilder now fetches live

  double _getZoomLevelForPlace(Map<String, dynamic> details) {
    // Get place types from the place details
    final types = details['types'] as List<dynamic>? ?? [];

    // Country level - zoom out significantly
    if (types.contains('country')) {
      return 6.0;
    }

    // Administrative area level 1 (state/province) - moderate zoom
    if (types.contains('administrative_area_level_1')) {
      return 8.0;
    }

    // Administrative area level 2 (county) - closer zoom
    if (types.contains('administrative_area_level_2')) {
      return 10.0;
    }

    // City level - closer zoom
    if (types.contains('locality') ||
        types.contains('administrative_area_level_3')) {
      return 12.0;
    }

    // Neighborhood level - close zoom
    if (types.contains('sublocality') || types.contains('neighborhood')) {
      return 13.0;
    }

    // Specific places (restaurants, businesses, etc.) - very close zoom
    if (types.contains('establishment') ||
        types.contains('point_of_interest')) {
      return 15.0;
    }

    // Default zoom level for other types
    return 13.5;
  }

  /// Fetches place details and resets the Places session token, as Google
  /// requires after a selection.
  Future<Map<String, dynamic>?> _fetchPlaceDetails(String placeId) async {
    final geocoding = Provider.of<GeocodingService>(context, listen: false);
    final details = await geocoding.placeDetails(
      placeId: placeId,
      sessionToken: _placesSessionToken,
    );
    _placesSessionToken = null;
    return details;
  }

  /// Frames a place from [GeocodingService.placeDetails] in a single camera
  /// update. On web, `newCameraPosition` is applied as a separate zoom and
  /// `panTo`, which an in-flight map animation can cut short; `fitBounds` is
  /// one operation.
  CameraUpdate? _cameraUpdateForPlace(Map<String, dynamic> details) {
    final bounds = latLngBoundsFromPlaceViewport(details['viewport']);
    if (bounds != null) {
      return CameraUpdate.newLatLngBounds(bounds, 32);
    }
    final double? lat = (details['latitude'] as num?)?.toDouble();
    final double? lng = (details['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    return CameraUpdate.newCameraPosition(
      CameraPosition(
        target: LatLng(lat, lng),
        zoom: _getZoomLevelForPlace(details),
      ),
    );
  }

  /// Moves the camera to [details] and shows its address in the search field.
  Future<void> _applyPlaceDetails(
    Map<String, dynamic> details, {
    required String fallbackText,
    bool clearLoadingState = true,
  }) async {
    final update = _cameraUpdateForPlace(details);
    if (update != null && _mapController != null) {
      await _mapController!.animateCamera(update);
    }
    if (!mounted) return;

    final String? formatted =
        details['formattedAddress'] as String? ??
        details['formatted_address'] as String?;
    final newText = formatted ?? fallbackText;
    setState(() {
      _searchController.text = newText;
      _searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: _searchController.text.length),
      );
      _searchQuery = newText; // Keep _searchQuery in sync
      // Guard against mobile tap-through: ignore map taps briefly after any autocomplete selection
      _lastAutocompleteSpotSelection = DateTime.now();
      if (clearLoadingState) {
        _isSearchingLocation = false;
      }
    });
    // Unfocus the text field to collapse autocomplete suggestions
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }
    // Trigger a refresh of visible spots for new area
    _updateVisibleSpots();
  }

  Future<void> _selectPlaceSuggestion(
    Map<String, dynamic> suggestion, {
    bool manageLoadingState = true,
  }) async {
    final generation = ++_cameraIntentGeneration;
    if (manageLoadingState) {
      setState(() {
        _isSearchingLocation = true;
      });
    }

    try {
      final placeId = suggestion['placeId'] as String?;
      final details = placeId == null
          ? null
          : await _fetchPlaceDetails(placeId);
      if (!mounted) return;
      if (details == null || generation != _cameraIntentGeneration) {
        if (manageLoadingState) {
          setState(() {
            _isSearchingLocation = false;
          });
        }
        return;
      }
      await _applyPlaceDetails(
        details,
        fallbackText: suggestion['description'] as String? ?? '',
        clearLoadingState: manageLoadingState,
      );
    } catch (e) {
      // Log errors for debugging
      debugPrint('Error selecting place: $e');
      if (manageLoadingState && mounted) {
        setState(() {
          _isSearchingLocation = false;
        });
      }
      // No-op: suggestions list is now built live by optionsBuilder
    }
  }

  /// Resolves [SearchScreen.initialLocationQuery] (country and city URLs) and
  /// frames it once the map exists. Any later camera intent supersedes it.
  Future<void> _resolveInitialLocation() async {
    final query = widget.initialLocationQuery!.trim();
    final generation = ++_cameraIntentGeneration;
    bool isCurrent() =>
        mounted &&
        generation == _cameraIntentGeneration &&
        _searchQuery == widget.initialLocationQuery;

    try {
      final geocoding = Provider.of<GeocodingService>(context, listen: false);
      Map<String, dynamic>? details;
      // Country/city pages are crawled heavily, so they use the backend's
      // cached lookup instead of Places Autocomplete + Place Details (which
      // billed one Place Details call per page load).
      // A second attempt covers Cloud Function cold starts on fresh page loads.
      for (var attempt = 0; attempt < 2 && details == null; attempt++) {
        if (attempt > 0) {
          await Future<void>.delayed(const Duration(milliseconds: 1500));
        }
        if (!isCurrent()) return;
        details = await geocoding.resolveLocationQuery(query: query);
        if (!isCurrent()) return;
      }
      if (details == null) {
        debugPrint('Could not resolve initial location "$query"');
        return;
      }

      await _mapReady.future;
      if (!isCurrent()) return;
      await _applyPlaceDetails(
        details,
        fallbackText: query,
        clearLoadingState: false,
      );
    } catch (e) {
      debugPrint('Error resolving initial location "$query": $e');
    } finally {
      _initialLocationApplied = true;
      if (mounted) {
        setState(() {
          _isResolvingInitialLocation = false;
        });
      }
    }
  }

  Future<void> _selectSpotSuggestion(Map<String, dynamic> suggestion) async {
    final spot = suggestion['spot'];
    if (spot is! Spot) return;

    final controllerToUpdate = _searchController;
    final newText = spot.name;
    setState(() {
      controllerToUpdate.text = newText;
      controllerToUpdate.selection = TextSelection.fromPosition(
        TextPosition(offset: controllerToUpdate.text.length),
      );
      _searchQuery = newText;
      _isSearchingLocation = false;
    });

    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }

    _lastAutocompleteSpotSelection = DateTime.now();
    await _locateSpot(spot);
    if (spot.id != null) {
      _loadFullSpotInBackground(spot.id!);
    }
  }

  Future<void> _selectEventSuggestion(Map<String, dynamic> suggestion) async {
    final eventId = suggestion['eventId'] as String?;
    if (eventId == null || eventId.isEmpty) return;

    final description = suggestion['description'] as String? ?? '';
    final controllerToUpdate = _searchController;
    setState(() {
      controllerToUpdate.text = description;
      controllerToUpdate.selection = TextSelection.fromPosition(
        TextPosition(offset: controllerToUpdate.text.length),
      );
      _searchQuery = description;
      _isSearchingLocation = false;
    });

    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }

    _lastAutocompleteSpotSelection = DateTime.now();
    await _locateEventById(eventId);
  }

  /// Load full spot details in background and update the card when available.
  void _loadFullSpotInBackground(String spotId) {
    _spotServiceRef ??= Provider.of<SpotService>(context, listen: false);
    _spotServiceRef!.getSpotById(spotId).then((fullSpot) {
      if (fullSpot != null && mounted && _selectedSpot?.id == spotId) {
        setState(() {
          _selectedSpot = fullSpot;
          _markers = _rebuildMarkers();
        });
      }
    });
  }

  Future<void> _selectAutocompleteOption(Map<String, dynamic> option) async {
    final optionType = option['optionType'] as String? ?? 'place';
    if (optionType == 'spot') {
      await _selectSpotSuggestion(option);
      return;
    }
    if (optionType == 'event') {
      await _selectEventSuggestion(option);
      return;
    }
    await _selectPlaceSuggestion(option);
  }

  /// Search for location using current search text and navigate to the first result
  Future<void> _searchAndNavigateToLocation() async {
    final query = _searchQuery.trim();
    if (query.isEmpty) return;

    final generation = ++_cameraIntentGeneration;
    setState(() {
      _isSearchingLocation = true;
    });

    try {
      final geocoding = Provider.of<GeocodingService>(context, listen: false);

      // Ensure session token
      _placesSessionToken ??= const Uuid().v4();

      final center = _mapCenterFromSearchState();

      // Get autocomplete suggestions
      final results = await geocoding.placesAutocomplete(
        input: query,
        sessionToken: _placesSessionToken,
        biasLat: center?.latitude,
        biasLng: center?.longitude,
        radiusMeters: 50000,
      );

      if (!mounted) return;

      // If we have results, select the first one
      if (results.isNotEmpty && generation == _cameraIntentGeneration) {
        // Don't let _selectPlaceSuggestion manage loading state since we're managing it here
        await _selectPlaceSuggestion(results.first, manageLoadingState: false);
      }
      if (mounted) {
        setState(() {
          _isSearchingLocation = false;
        });
      }
    } catch (e) {
      debugPrint('Error searching and navigating to location: $e');
      if (mounted) {
        setState(() {
          _isSearchingLocation = false;
        });
      }
    }
  }

  Future<void> _checkLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    // Only show as denied if it's permanently denied, not if it's just not asked yet
    final isDenied = permission == LocationPermission.deniedForever;
    final isGranted = LocationPermissionUtils.isPermissionGranted(permission);

    if (mounted) {
      setState(() {
        _isLocationPermissionDenied = isDenied;
      });

      // Start or stop location polling based on permission status
      if (isGranted) {
        // Start location polling - it will get the current position
        // The cached location (if available) is used elsewhere (e.g., centering the map)
        _startLocationPolling();
      } else {
        _stopLocationPolling();
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    _cameraIntentGeneration++;
    setState(() {
      _isGettingLocation = true;
    });

    // Check permission status
    final permission = await LocationPermissionUtils.checkAndRequestPermission(
      context: context,
      showErrorMessages: true,
    );

    final isPermissionGranted = LocationPermissionUtils.isPermissionGranted(
      permission,
    );

    if (mounted) {
      setState(() {
        _isLocationPermissionDenied = !isPermissionGranted;
      });

      // Start or stop location polling based on permission status
      if (isPermissionGranted) {
        _startLocationPolling();
      } else {
        _stopLocationPolling();
      }
    }

    if (!isPermissionGranted) {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
      return;
    }

    // First, center on cached location if available
    if (!mounted) return;
    final searchState = Provider.of<SearchStateService>(context, listen: false);
    final cachedLat = searchState.lastKnownUserLat;
    final cachedLng = searchState.lastKnownUserLng;

    if (cachedLat != null && cachedLng != null && _mapController != null) {
      // Center on cached location immediately
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(cachedLat, cachedLng), zoom: 13.5),
        ),
      );
      _lastKnownZoom = 13.5;
    }

    try {
      // Then get fresh location and center again
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (mounted) {
        setState(() {
          _currentPosition = position;
          _isLocationPermissionDenied = false;
        });

        // Save to cache
        await searchState.saveLastKnownUserLocation(
          position.latitude,
          position.longitude,
        );
        await _syncLastKnownLocationForAlerts(position);

        // Move camera to fresh user location if map is ready
        if (_mapController != null) {
          _mapController!.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: LatLng(position.latitude, position.longitude),
                zoom: 13.5,
              ),
            ),
          );
          _lastKnownZoom = 13.5;
        }
        // Refresh markers to include current location
        _updateVisibleSpots();
      }
    } catch (e) {
      if (mounted) {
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
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  /// Updates the user's location without centering the map
  Future<void> _updateLocationWithoutCentering() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (mounted) {
        setState(() {
          _currentPosition = position;
        });

        // Save to cache
        final searchState = Provider.of<SearchStateService>(
          context,
          listen: false,
        );
        await searchState.saveLastKnownUserLocation(
          position.latitude,
          position.longitude,
        );
        await _syncLastKnownLocationForAlerts(position);

        // Refresh markers to update location marker position
        _updateVisibleSpots();
      }
    } catch (e) {
      // Silently fail for polling updates - don't show errors to user
      debugPrint('Error updating location during polling: $e');
    }
  }

  Future<void> _syncLastKnownLocationForAlerts(Position position) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (!authService.isAuthenticated ||
        authService.userProfile?.shareLastKnownLocationForAlerts != true) {
      return;
    }
    final locationsService = Provider.of<UserLocationsOfInterestService>(
      context,
      listen: false,
    );
    await locationsService.upsertLastKnownLocation(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  /// Starts polling for user location periodically
  void _startLocationPolling() {
    // Cancel existing timer if any
    _stopLocationPolling();

    // Poll immediately first
    if (mounted) {
      _updateLocationWithoutCentering();
    }

    // Then poll every 5 seconds
    _locationPollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        _updateLocationWithoutCentering();
      } else {
        timer.cancel();
      }
    });
  }

  /// Stops polling for user location
  void _stopLocationPolling() {
    _locationPollingTimer?.cancel();
    _locationPollingTimer = null;
  }

  // Load spots and event pins for the current map view.
  Future<void> _loadMapDataForCurrentView() async {
    if (_mapController == null || !mounted) {
      return;
    }

    final generation = ++_mapDataLoadGeneration;
    bool isCurrent() => mounted && generation == _mapDataLoadGeneration;

    setState(() {
      _isLoadingSpotsForView = true;
      _isLoadingEventsForView = true;
      _isLoadingCommunityForView = true;
    });

    try {
      final bounds = await _mapController!.getVisibleRegion();

      if (!mounted) return;
      final spotService = Provider.of<SpotService>(context, listen: false);
      final eventMapService = Provider.of<EventMapService>(
        context,
        listen: false,
      );
      final communityService = Provider.of<CommunityActivityService>(
        context,
        listen: false,
      );
      final searchState = Provider.of<SearchStateService>(
        context,
        listen: false,
      );

      List<String> selectedFolders = [];
      if (_selectedSpotSource != null && _selectedSpotSource!.isNotEmpty) {
        selectedFolders = searchState.getSelectedFoldersForSource(
          _selectedSpotSource!,
        );
      }

      final minLat = bounds.southwest.latitude;
      final maxLat = bounds.northeast.latitude;
      final minLng = bounds.southwest.longitude;
      final maxLng = bounds.northeast.longitude;
      final communityGeneration = ++_communityLoadGeneration;

      final results = await Future.wait([
        spotService.getTopRankedSpotsInBounds(
          minLat,
          maxLat,
          minLng,
          maxLng,
          limit: 100,
          hasImages:
              (_filterArea ?? 'amenities') == 'amenities' && _hasImagesOnly,
          filterArea: _filterArea ?? 'amenities',
          spotSource: (_filterArea ?? 'amenities') == 'amenities'
              ? null
              : _selectedSpotSource,
          folders: selectedFolders.isEmpty ? null : selectedFolders,
          spotAccess: _spotAccess.isEmpty ? null : _spotAccess,
          spotFacilitiesCovered: _spotFacilitiesCovered,
          spotFacilitiesLighting: _spotFacilitiesLighting,
          spotFacilitiesWaterTap: _spotFacilitiesWaterTap,
          spotFacilitiesToilet: _spotFacilitiesToilet,
          spotFacilitiesParking: _spotFacilitiesParking,
          goodFor: _goodFor.isEmpty ? null : _goodFor,
          spotFeatures: _spotFeatures.isEmpty ? null : _spotFeatures,
        ),
        eventMapService.getEventsInBounds(
          minLat,
          maxLat,
          minLng,
          maxLng,
          limit: 100,
        ),
        _loadCommunityFeed(communityService, minLat, maxLat, minLng, maxLng),
      ]);

      if (!isCurrent()) return;
      final ranked = results[0] as Map<String, dynamic>;
      final eventsResult = results[1] as EventsInBoundsResult;
      final communityFeed = results[2] as CommunityActivityFeed?;
      _communityMinLat = minLat;
      _communityMaxLat = maxLat;
      _communityMinLng = minLng;
      _communityMaxLng = maxLng;
      if (communityGeneration == _communityLoadGeneration) {
        _loadedCommunityFeed = communityFeed ?? CommunityActivityFeed.empty;
        _communityLoadFailed = communityFeed == null;
        _isLoadingMoreCommunityPast = false;
        _isLoadingMoreCommunityUpcoming = false;
      }

      final mergedSpots = await _mergeActiveSpotListSpots(
        (ranked['spots'] as List<Spot>?) ?? <Spot>[],
      );
      if (!isCurrent()) return;
      _loadedSpots = mergedSpots;
      _totalSpotsInView = ranked['totalCount'] as int?;
      _bestShownCount = ranked['shownCount'] as int?;

      _loadedEventPins = eventsResult.pins;
      _eventPinBySpotId = eventPinsBySpotId(_loadedEventPins);

      if (!mounted) return;
      _updateVisibleSpots();
    } catch (e) {
      if (!mounted) return;
      debugPrint('Error loading map data for current view: $e');
    } finally {
      // Only the newest load clears the loading state; superseded loads
      // leave it to the load that replaced them.
      if (isCurrent()) {
        setState(() {
          _isLoadingSpotsForView = false;
          _isLoadingEventsForView = false;
          _isLoadingCommunityForView = false;
          _hasLoadedMapData = true;
        });
      }
    }
  }

  /// Community stream load that never throws, so a failing callable cannot
  /// take the spots and events lists down with it. `null` means failure.
  Future<CommunityActivityFeed?> _loadCommunityFeed(
    CommunityActivityService service,
    double minLat,
    double maxLat,
    double minLng,
    double maxLng, {
    CommunityActivityLens? lens,
  }) async {
    final activeLens = lens ?? _communityLens;
    try {
      return await service.getCommunityActivityInBounds(
        minLat,
        maxLat,
        minLng,
        maxLng,
        pastLimit: CommunityActivityService.pastInitialLimit,
        upcomingPageSize: CommunityActivityService.upcomingPageSize,
        kinds: activeLens.firestoreKinds,
        includeEvents: activeLens.includeUpcomingEvents,
      );
    } catch (e) {
      debugPrint('Error loading community activity for current view: $e');
      return null;
    }
  }

  /// Refetch the stream for the current lens without reloading spots/events.
  Future<void> _reloadCommunityFeedForLens() async {
    if (_communityMinLat == null ||
        _communityMaxLat == null ||
        _communityMinLng == null ||
        _communityMaxLng == null) {
      return;
    }
    final generation = ++_communityLoadGeneration;
    final lens = _communityLens;
    setState(() {
      _isLoadingCommunityForView = true;
      _isLoadingMoreCommunityPast = false;
      _isLoadingMoreCommunityUpcoming = false;
    });
    try {
      final service = Provider.of<CommunityActivityService>(
        context,
        listen: false,
      );
      final feed = await _loadCommunityFeed(
        service,
        _communityMinLat!,
        _communityMaxLat!,
        _communityMinLng!,
        _communityMaxLng!,
        lens: lens,
      );
      if (!mounted || generation != _communityLoadGeneration) return;
      setState(() {
        _loadedCommunityFeed = feed ?? CommunityActivityFeed.empty;
        _communityLoadFailed = feed == null;
      });
    } finally {
      if (mounted && generation == _communityLoadGeneration) {
        setState(() => _isLoadingCommunityForView = false);
      }
    }
  }

  Future<void> _loadMoreCommunityPast() async {
    if (_isLoadingMoreCommunityPast ||
        !_loadedCommunityFeed.hasMorePast ||
        _communityMinLat == null ||
        _communityMaxLat == null ||
        _communityMinLng == null ||
        _communityMaxLng == null) {
      return;
    }
    final generation = _communityLoadGeneration;
    final lens = _communityLens;
    setState(() => _isLoadingMoreCommunityPast = true);
    try {
      final service = Provider.of<CommunityActivityService>(
        context,
        listen: false,
      );
      final page = await service.loadMorePast(
        _loadedCommunityFeed,
        _communityMinLat!,
        _communityMaxLat!,
        _communityMinLng!,
        _communityMaxLng!,
        kinds: lens.firestoreKinds,
        includeEvents: lens.includeUpcomingEvents,
      );
      if (!mounted || generation != _communityLoadGeneration) return;
      setState(() {
        _loadedCommunityFeed = _loadedCommunityFeed.appendingPast(page);
      });
    } catch (e) {
      debugPrint('Error loading more past community activity: $e');
    } finally {
      if (mounted && generation == _communityLoadGeneration) {
        setState(() => _isLoadingMoreCommunityPast = false);
      }
    }
  }

  Future<void> _loadMoreCommunityUpcoming() async {
    if (_isLoadingMoreCommunityUpcoming ||
        !_loadedCommunityFeed.hasMoreUpcoming ||
        _communityMinLat == null ||
        _communityMaxLat == null ||
        _communityMinLng == null ||
        _communityMaxLng == null) {
      return;
    }
    final generation = _communityLoadGeneration;
    final lens = _communityLens;
    setState(() => _isLoadingMoreCommunityUpcoming = true);
    try {
      final service = Provider.of<CommunityActivityService>(
        context,
        listen: false,
      );
      final page = await service.loadMoreUpcoming(
        _loadedCommunityFeed,
        _communityMinLat!,
        _communityMaxLat!,
        _communityMinLng!,
        _communityMaxLng!,
        kinds: lens.firestoreKinds,
        includeEvents: lens.includeUpcomingEvents,
      );
      if (!mounted || generation != _communityLoadGeneration) return;
      setState(() {
        _loadedCommunityFeed = _loadedCommunityFeed.appendingUpcoming(page);
      });
    } catch (e) {
      debugPrint('Error loading more upcoming community activity: $e');
    } finally {
      if (mounted && generation == _communityLoadGeneration) {
        setState(() => _isLoadingMoreCommunityUpcoming = false);
      }
    }
  }

  void _updateVisibleSpots() {
    if (!mounted) return;
    setState(() {
      _visibleSpots = _loadedSpots;
      _markers = _rebuildMarkers();
    });
  }

  /// Ensures every spot from the active list is included alongside ranked map spots.
  Future<List<Spot>> _mergeActiveSpotListSpots(List<Spot> loadedSpots) async {
    if (_highlightedSpotIds.isEmpty || !mounted) return loadedSpots;

    final loadedIds = loadedSpots.map((s) => s.id).whereType<String>().toSet();
    final missingIds = _highlightedSpotIds
        .where((id) => !loadedIds.contains(id))
        .toList();
    if (missingIds.isEmpty) return loadedSpots;

    final spotService = Provider.of<SpotService>(context, listen: false);
    final fetched = await Future.wait(missingIds.map(spotService.getSpotById));
    final extraSpots = fetched.whereType<Spot>().toList();
    if (extraSpots.isEmpty) return loadedSpots;

    return mergeSpotsById(loadedSpots, extraSpots);
  }

  bool get _isLoadingMapData =>
      _isLoadingSpotsForView || _isLoadingEventsForView;

  Widget _buildFilters() {
    final l10n = AppLocalizations.of(context)!;
    final selectedFilterArea = _filterArea ?? 'amenities';
    // Full width keeps tabs left-aligned while Sources is still loading
    // (otherwise the column shrink-wraps and the scroll view centers it).
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exploreFilterBy,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String?>(
            segments: [
              ButtonSegment(
                value: 'amenities',
                label: Text(l10n.exploreFilterAmenities),
                icon: const Icon(Icons.workspace_premium),
              ),
              ButtonSegment(
                value: 'source',
                label: Text(l10n.exploreFilterSources),
                icon: const Icon(Icons.folder),
              ),
            ],
            selected: {selectedFilterArea},
            onSelectionChanged: (Set<String?> selected) {
              final value = selected.first;
              Provider.of<SearchStateService>(
                context,
                listen: false,
              ).setFilterArea(value);
              setState(() {
                _filterArea = value;
              });
              if (value == 'source') {
                _ensureSyncSourcesLoaded();
              }
              // Defer spot reload so the tab switch paints immediately
              if (_mapController != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _mapController != null) {
                    _loadMapDataForCurrentView();
                  }
                });
              }
            },
          ),
          const SizedBox(height: 16),
          if (selectedFilterArea == 'amenities')
            _buildAmenitiesFilters()
          else
            Consumer<SyncSourceService>(
              builder: (context, syncService, child) {
                final summaries = List<SyncSourceSummary>.from(
                  syncService.sourceSummaries,
                )..sort((a, b) => a.name.compareTo(b.name));
                return _buildSourceFilters(syncService, summaries);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesFilters() {
    return Consumer<SearchStateService>(
      builder: (context, searchState, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPhotosFilterCard(searchState),
            const SizedBox(height: 12),
            _buildAccessFilterCard(searchState),
            const SizedBox(height: 12),
            _buildFacilitiesFilterCard(searchState),
            const SizedBox(height: 12),
            _buildAttributesFilterCard(searchState),
          ],
        );
      },
    );
  }

  Widget _buildPhotosFilterCard(SearchStateService searchState) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.exploreSpotPhotosTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.exploreFilterHasImages),
              value: _hasImagesOnly,
              onChanged: (value) {
                searchState.setHasImagesOnly(value);
                setState(() => _hasImagesOnly = value);
                if (_mapController != null) {
                  _loadMapDataForCurrentView();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessFilterCard(SearchStateService searchState) {
    final l10n = AppLocalizations.of(context)!;
    final keys = SpotAttributes.getKeys('access');
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.exploreSpotAccessTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: keys.map((key) {
                final label = SpotAttributes.getLabel('access', key);
                final icon = SpotAttributes.getIcon('access', key);
                final description = SpotAttributes.getFilterDescription(
                  'access',
                  key,
                );
                final selected = _spotAccess.contains(key);
                Color? selectedColor;
                Color? selectedForeground;
                switch (key) {
                  case 'public':
                    selectedColor = Colors.green.withValues(alpha: 0.18);
                    selectedForeground = Colors.green.shade800;
                    break;
                  case 'restricted':
                    selectedColor = Colors.orange.withValues(alpha: 0.18);
                    selectedForeground = Colors.orange.shade800;
                    break;
                  case 'paid':
                    selectedColor = Colors.blue.withValues(alpha: 0.18);
                    selectedForeground = Colors.blue.shade800;
                    break;
                  default:
                    selectedColor = scheme.primaryContainer;
                    selectedForeground = scheme.onPrimaryContainer;
                }
                return _buildExploreFilterChip(
                  label: label,
                  icon: icon,
                  tooltip: description,
                  selected: selected,
                  selectedColor: selectedColor,
                  selectedForeground: selectedForeground,
                  onSelected: (_) {
                    searchState.toggleSpotAccess(key);
                    setState(() {
                      if (selected) {
                        _spotAccess = List<String>.from(_spotAccess)
                          ..remove(key);
                      } else {
                        _spotAccess = List<String>.from(_spotAccess)..add(key);
                      }
                    });
                    if (_mapController != null) {
                      _loadMapDataForCurrentView();
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFacilitiesFilterCard(SearchStateService searchState) {
    final l10n = AppLocalizations.of(context)!;
    final facilityKeys = [
      'covered',
      'lighting',
      'water_tap',
      'toilet',
      'parking',
    ];
    bool getFacility(String key) {
      switch (key) {
        case 'covered':
          return _spotFacilitiesCovered == true;
        case 'lighting':
          return _spotFacilitiesLighting == true;
        case 'water_tap':
          return _spotFacilitiesWaterTap == true;
        case 'toilet':
          return _spotFacilitiesToilet == true;
        case 'parking':
          return _spotFacilitiesParking == true;
        default:
          return false;
      }
    }

    void setFacility(String key, bool value) {
      final v = value ? true : null;
      switch (key) {
        case 'covered':
          searchState.setSpotFacilitiesCovered(v);
          setState(() => _spotFacilitiesCovered = v);
          break;
        case 'lighting':
          searchState.setSpotFacilitiesLighting(v);
          setState(() => _spotFacilitiesLighting = v);
          break;
        case 'water_tap':
          searchState.setSpotFacilitiesWaterTap(v);
          setState(() => _spotFacilitiesWaterTap = v);
          break;
        case 'toilet':
          searchState.setSpotFacilitiesToilet(v);
          setState(() => _spotFacilitiesToilet = v);
          break;
        case 'parking':
          searchState.setSpotFacilitiesParking(v);
          setState(() => _spotFacilitiesParking = v);
          break;
      }
      if (_mapController != null) _loadMapDataForCurrentView();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.exploreSpotFacilitiesTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.exploreFacilitiesMatchAllHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: facilityKeys.map((key) {
                final label = SpotAttributes.getLabel('facilities', key);
                final icon = SpotAttributes.getIcon('facilities', key);
                final description = SpotAttributes.getFilterDescription(
                  'facilities',
                  key,
                );
                final selected = getFacility(key);
                return _buildExploreFilterChip(
                  label: label,
                  icon: icon,
                  tooltip: description,
                  selected: selected,
                  onSelected: (value) => setFacility(key, value),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Shared FilterChip styling for Explore amenity filters (matches Sources).
  Widget _buildExploreFilterChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
    IconData? icon,
    String? tooltip,
    Color? selectedColor,
    Color? selectedForeground,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final selectedBg = selectedColor ?? scheme.primaryContainer;
    final selectedFg = selectedForeground ?? scheme.onPrimaryContainer;
    return FilterChip(
      avatar: icon == null
          ? null
          : Icon(icon, size: 18, color: selected ? selectedFg : null),
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      tooltip: tooltip,
      showCheckmark: icon == null,
      selectedColor: selectedBg,
      checkmarkColor: selectedFg,
      labelStyle: TextStyle(color: selected ? selectedFg : null),
    );
  }

  Widget _buildAttributesFilterCard(SearchStateService searchState) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'goodFor',
                  label: Text(l10n.exploreGoodForSegment),
                ),
                ButtonSegment(
                  value: 'spotFeatures',
                  label: Text(l10n.exploreSpotFeaturesSegment),
                ),
              ],
              selected: {_attributeFilterMode},
              onSelectionChanged: (Set<String> selected) {
                final mode = selected.first;
                searchState.setAttributeFilterMode(mode);
                setState(() {
                  _attributeFilterMode = mode;
                  if (mode == 'goodFor') {
                    _spotFeatures = [];
                  } else {
                    _goodFor = [];
                  }
                });
                if (_mapController != null) _loadMapDataForCurrentView();
              },
            ),
            const SizedBox(height: 8),
            Text(
              l10n.exploreAttributesMatchAnyHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 12),
            if (_attributeFilterMode == 'spotFeatures')
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SpotAttributes.getKeys('features').map((key) {
                  final label = SpotAttributes.getLabel('features', key);
                  final icon = SpotAttributes.getIcon('features', key);
                  final description = SpotAttributes.getFilterDescription(
                    'features',
                    key,
                  );
                  final selected = _spotFeatures.contains(key);
                  return _buildExploreFilterChip(
                    label: label,
                    icon: icon,
                    tooltip: description,
                    selected: selected,
                    onSelected: (_) {
                      searchState.toggleSpotFeatures(key);
                      setState(() {
                        if (selected) {
                          _spotFeatures = List<String>.from(_spotFeatures)
                            ..remove(key);
                        } else {
                          _spotFeatures = List<String>.from(_spotFeatures)
                            ..add(key);
                        }
                      });
                      if (_mapController != null) {
                        _loadMapDataForCurrentView();
                      }
                    },
                  );
                }).toList(),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SpotAttributes.getKeys('goodFor').map((key) {
                  final label = SpotAttributes.getLabel('goodFor', key);
                  final icon = SpotAttributes.getIcon('goodFor', key);
                  final description = SpotAttributes.getFilterDescription(
                    'goodFor',
                    key,
                  );
                  final selected = _goodFor.contains(key);
                  return _buildExploreFilterChip(
                    label: label,
                    icon: icon,
                    tooltip: description,
                    selected: selected,
                    onSelected: (_) {
                      searchState.toggleGoodFor(key);
                      setState(() {
                        if (selected) {
                          _goodFor = List<String>.from(_goodFor)..remove(key);
                        } else {
                          _goodFor = List<String>.from(_goodFor)..add(key);
                        }
                      });
                      if (_mapController != null) {
                        _loadMapDataForCurrentView();
                      }
                    },
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceFilters(
    SyncSourceService syncService,
    List<SyncSourceSummary> summaries,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.exploreSpotSourceLabel,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 8),
        if (syncService.isLoadingSummaries && summaries.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else if (syncService.summariesError != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.exploreSourcesLoadError,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.error),
                  ),
                ),
                TextButton(
                  onPressed: () => _ensureSyncSourcesLoaded(force: true),
                  child: Text(l10n.profileRetry),
                ),
              ],
            ),
          )
        else
          Consumer<SearchStateService>(
            builder: (context, searchState, child) {
              return RadioGroup<String?>(
                groupValue: _selectedSpotSource,
                onChanged: (String? value) {
                  setState(() {
                    _selectedSpotSource = value;
                  });
                  Provider.of<SearchStateService>(
                    context,
                    listen: false,
                  ).setSelectedSpotSource(value);
                  // Reload spots with new filter
                  _loadMapDataForCurrentView();
                },
                child: SizedBox(
                  height: (MediaQuery.of(context).size.height * 0.5).clamp(
                    200.0,
                    450.0,
                  ),
                  child: ListView.builder(
                    itemCount: 2 + summaries.length,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return RadioListTile<String?>(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.exploreAllSources),
                          value: null,
                        );
                      }
                      if (index == 1) {
                        return RadioListTile<String?>(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.exploreParkourSpotNative),
                          value: "",
                        );
                      }
                      final summary = summaries[index - 2];
                      final isWideScreen =
                          MediaQuery.of(context).size.width > 600;
                      final isSelected = _selectedSpotSource == summary.id;
                      final hasFolders =
                          summary.allFolders != null &&
                          summary.allFolders!.isNotEmpty;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String?>(
                            contentPadding: EdgeInsets.zero,
                            title: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isWideScreen)
                                  Text(summary.name)
                                else
                                  Expanded(child: Text(summary.name)),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  onTap: () =>
                                      _showSourceDetailsDialog(summary.id),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.info_outline,
                                      size: 16,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            value: summary.id,
                          ),
                          if (isSelected && hasFolders)
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 40,
                                top: 8,
                                bottom: 8,
                              ),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Builder(
                                    builder: (context) {
                                      final selectedFolders = searchState
                                          .getSelectedFoldersForSource(
                                            summary.id,
                                          );
                                      final isAllSelected =
                                          selectedFolders.isEmpty;
                                      return FilterChip(
                                        label: Text(l10n.exploreAllFolders),
                                        selected: isAllSelected,
                                        onSelected: (selected) {
                                          if (selected && !isAllSelected) {
                                            searchState.clearFoldersForSource(
                                              summary.id,
                                            );
                                            if (_mapController != null) {
                                              _loadMapDataForCurrentView();
                                            }
                                          }
                                        },
                                        selectedColor: Theme.of(context)
                                            .colorScheme
                                            .primaryContainer,
                                        checkmarkColor: Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer,
                                        labelStyle: TextStyle(
                                          color: isAllSelected
                                              ? Theme.of(context)
                                                    .colorScheme
                                                    .onPrimaryContainer
                                              : null,
                                        ),
                                      );
                                    },
                                  ),
                                  ...(summary.allFolders ?? []).map((folder) {
                                    final isFolderSelected = searchState
                                        .isFolderSelectedForSource(
                                          summary.id,
                                          folder,
                                        );
                                    return FilterChip(
                                      label: Text(folder),
                                      selected: isFolderSelected,
                                      onSelected: (selected) {
                                        searchState.toggleFolderForSource(
                                          summary.id,
                                          folder,
                                        );
                                        if (_mapController != null) {
                                          _loadMapDataForCurrentView();
                                        }
                                      },
                                      selectedColor: Theme.of(context)
                                          .colorScheme
                                          .primaryContainer,
                                      checkmarkColor: Theme.of(context)
                                          .colorScheme
                                          .onPrimaryContainer,
                                      labelStyle: TextStyle(
                                        color: isFolderSelected
                                            ? Theme.of(context)
                                                  .colorScheme
                                                  .onPrimaryContainer
                                            : null,
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  BitmapDescriptor _exploreSpotMarkerIcon({
    required bool aboveAverage,
    required bool isSelected,
    required bool isHighlighted,
    required bool hasEvent,
    String? eventId,
    _SpotTrackingStatus? trackingStatus,
  }) {
    if (_exploreSpotDrawnAsEventPin(
      isSelected: isSelected,
      isHighlighted: isHighlighted,
      hasEvent: hasEvent,
    )) {
      if (eventId != null) {
        return _eventMarkerIcon(eventId, isSelected: isSelected);
      }
      return (isSelected ? _eventSelectedIcon : _eventIcon) ??
          BitmapDescriptor.defaultMarker;
    }
    if (isHighlighted) {
      switch (trackingStatus) {
        case _SpotTrackingStatus.visited:
          final icon = isSelected
              ? _spotListVisitedSelectedIcon
              : _spotListVisitedIcon;
          if (icon != null) return icon;
        case _SpotTrackingStatus.wantToVisit:
          final icon = isSelected
              ? _spotListWantToVisitSelectedIcon
              : _spotListWantToVisitIcon;
          if (icon != null) return icon;
        case null:
          break;
      }
      return (isSelected
              ? _spotSelectedHighlightedIcon
              : _spotHighlightedIcon) ??
          BitmapDescriptor.defaultMarker;
    }
    // The user's own status outranks the community rating star.
    switch (trackingStatus) {
      case _SpotTrackingStatus.visited:
        final icon = isSelected ? _spotVisitedSelectedIcon : _spotVisitedIcon;
        if (icon != null) return icon;
      case _SpotTrackingStatus.wantToVisit:
        final icon = isSelected
            ? _spotWantToVisitSelectedIcon
            : _spotWantToVisitIcon;
        if (icon != null) return icon;
      case null:
        break;
    }
    if (isSelected) {
      return _spotSelectedIcon ?? BitmapDescriptor.defaultMarker;
    }
    if (aboveAverage) {
      return _spotAboveAverageIcon ??
          _spotDefaultIcon ??
          BitmapDescriptor.defaultMarker;
    }
    return _spotDefaultIcon ?? BitmapDescriptor.defaultMarker;
  }

  /// Explore spot/event marker tap. On Android the SDK's oversized hit boxes
  /// often report a neighbouring pin, so re-pick the pin nearest the finger.
  Future<void> _onExploreMarkerTap(String tappedId) async {
    if (_isBottomSheetOpen || _showFiltersDialog) return;
    var id = tappedId;
    final controller = _mapController;
    if (controller != null && MarkerTapResolver.isNeeded) {
      final dpr = MediaQuery.devicePixelRatioOf(context);
      id = await _markerTapResolver.resolve(
        tappedId: tappedId,
        positions: Map.of(_markerTapPositions),
        controller: controller,
        devicePixelRatio: dpr,
      );
      if (!mounted || _isBottomSheetOpen || _showFiltersDialog) return;
    }
    if (!_markerTapActions.containsKey(id)) id = tappedId;
    _markerTapActions[id]?.call();
    // Preserve the SDK's default "centre the tapped marker" on Android, which
    // consumeTapEvents turned off, but for the pin we actually selected.
    final target = _markerTapPositions[id];
    if (controller != null && target != null && MarkerTapResolver.isNeeded) {
      controller.animateCamera(CameraUpdate.newLatLng(target));
    }
  }

  Set<Marker> _rebuildMarkers() {
    final markers = <Marker>{};
    final visibleSpotIds = _visibleSpots
        .map((s) => s.id)
        .whereType<String>()
        .toSet();
    final upgradedSpotIds = <String>{};
    final pending = <_PendingExploreMarker>[];

    for (final spot in _visibleSpots) {
      final bool isSelected = _selectedSpot?.id != null
          ? _selectedSpot!.id == spot.id
          : _selectedSpot?.name == spot.name;
      final bool isHighlighted =
          spot.id != null && _highlightedSpotIds.contains(spot.id);
      final eventPin = spot.id != null ? _eventPinBySpotId[spot.id!] : null;
      final bool hasEvent = eventPin != null;
      final bool aboveAverage = isAboveAverageRanking(spot.ranking);
      final BitmapDescriptor icon = _exploreSpotMarkerIcon(
        aboveAverage: aboveAverage,
        isSelected: isSelected,
        isHighlighted: isHighlighted,
        hasEvent: hasEvent,
        eventId: eventPin?.eventId,
        trackingStatus: _trackingStatusFor(spot.id),
      );

      if (hasEvent && spot.id != null) {
        upgradedSpotIds.add(spot.id!);
      }

      pending.add(
        _PendingExploreMarker(
          latitude: spot.latitude,
          isSelected: isSelected,
          build: (zIndex) {
            final id = spot.id ?? spot.name;
            final position = LatLng(spot.latitude, spot.longitude);
            _markerTapPositions[id] = position;
            _markerTapActions[id] = () {
              setState(() {
                _selectedSpot = spot;
                _selectedEventPin = null;
                _showListPreview = false;
                _markers = _rebuildMarkers();
              });
            };
            return Marker(
              markerId: MarkerId(id),
              position: position,
              icon: icon,
              anchor: const Offset(0.5, 1.0),
              zIndexInt: zIndex,
              // Android: we pan to the resolved pin ourselves instead of
              // letting the SDK centre the (possibly wrong) hit marker.
              consumeTapEvents: MarkerTapResolver.isNeeded,
              onTap: () => _onExploreMarkerTap(id),
            );
          },
        ),
      );
    }

    for (final pin in _loadedEventPins) {
      if (pin.kind == EventMapPinKind.spot &&
          pin.spotId != null &&
          visibleSpotIds.contains(pin.spotId) &&
          upgradedSpotIds.contains(pin.spotId)) {
        continue;
      }

      final markerId = pin.kind == EventMapPinKind.venue
          ? 'event_venue_${pin.eventId}'
          : 'event_spot_${pin.id}';
      final isSelected = _selectedEventPin?.id == pin.id;
      final icon = _eventMarkerIcon(pin.eventId, isSelected: isSelected);

      pending.add(
        _PendingExploreMarker(
          latitude: pin.latitude,
          isSelected: isSelected,
          build: (zIndex) {
            final position = LatLng(pin.latitude, pin.longitude);
            _markerTapPositions[markerId] = position;
            _markerTapActions[markerId] = () =>
                _selectEventPin(pin, focusMap: false);
            return Marker(
              markerId: MarkerId(markerId),
              position: position,
              icon: icon,
              anchor: const Offset(0.5, 1.0),
              zIndexInt: zIndex,
              consumeTapEvents: MarkerTapResolver.isNeeded,
              onTap: () => _onExploreMarkerTap(markerId),
            );
          },
        ),
      );
    }

    _markerTapPositions.clear();
    _markerTapActions.clear();
    final ordered = MarkerIconUtils.sortByLatitudeNorthFirst(
      pending,
      (item) => item.latitude,
    );
    for (var i = 0; i < ordered.length; i++) {
      final item = ordered[i];
      final zIndex = item.isSelected ? _exploreSelectedMarkerZBase + i : i;
      markers.add(item.build(zIndex));
    }

    if (_longPressedLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('long_pressed_location'),
          position: _longPressedLocation!,
          icon: _addSpotPinIcon ?? BitmapDescriptor.defaultMarker,
          anchor: const Offset(0.5, 1.0),
          zIndexInt: 10000,
        ),
      );
    }

    return markers;
  }

  Future<void> _loadSpotIcons() async {
    try {
      final double browsePinHeight = MarkerIconUtils.mapPinBrowseLogicalHeight;
      final BitmapDescriptor normalPin = await MarkerIconUtils.loadMapPinPng(
        MarkerIconUtils.mapPinNormalAsset,
        fallbackFill: MarkerIconUtils.mapPinNormalFallbackFill,
        logicalHeight: browsePinHeight,
      );
      final BitmapDescriptor listPin = await MarkerIconUtils.loadMapPinPng(
        MarkerIconUtils.mapPinListAsset,
        fallbackFill: MarkerIconUtils.mapPinListFallbackFill,
        logicalHeight: browsePinHeight,
      );
      final BitmapDescriptor normalSelectedPin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinNormalSelectedAsset,
            fallbackFill: MarkerIconUtils.mapPinNormalFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor listSelectedPin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinListSelectedAsset,
            fallbackFill: MarkerIconUtils.mapPinListFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor aboveAveragePin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinAboveAverageAsset,
            fallbackFill: MarkerIconUtils.mapPinNormalFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor wantToVisitPin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinWantToVisitAsset,
            fallbackFill: MarkerIconUtils.mapPinNormalFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor wantToVisitSelectedPin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinWantToVisitSelectedAsset,
            fallbackFill: MarkerIconUtils.mapPinNormalFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor visitedPin = await MarkerIconUtils.loadMapPinPng(
        MarkerIconUtils.mapPinBeenAsset,
        fallbackFill: MarkerIconUtils.mapPinNormalFallbackFill,
        logicalHeight: browsePinHeight,
      );
      final BitmapDescriptor visitedSelectedPin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinBeenSelectedAsset,
            fallbackFill: MarkerIconUtils.mapPinNormalFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor listWantToVisitPin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinListWantToVisitAsset,
            fallbackFill: MarkerIconUtils.mapPinListFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor listWantToVisitSelectedPin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinListWantToVisitSelectedAsset,
            fallbackFill: MarkerIconUtils.mapPinListFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor listVisitedPin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinListBeenAsset,
            fallbackFill: MarkerIconUtils.mapPinListFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor listVisitedSelectedPin =
          await MarkerIconUtils.loadMapPinPng(
            MarkerIconUtils.mapPinListBeenSelectedAsset,
            fallbackFill: MarkerIconUtils.mapPinListFallbackFill,
            logicalHeight: browsePinHeight,
          );
      final BitmapDescriptor addPin = await MarkerIconUtils.loadMapPinPng(
        MarkerIconUtils.mapPinAddAsset,
        fallbackFill: MarkerIconUtils.mapPinAddFallbackFill,
        logicalHeight: browsePinHeight,
      );
      final BitmapDescriptor eventPin = await MarkerIconUtils.loadEventMapPin(
        logicalHeight: browsePinHeight,
      );
      final BitmapDescriptor eventSelectedPin =
          await MarkerIconUtils.loadEventSelectedMapPin(
            logicalHeight: browsePinHeight,
          );
      final List<BitmapDescriptor> rsvpPins = await Future.wait(
        [
          MarkerIconUtils.mapPinEventGoingAsset,
          MarkerIconUtils.mapPinEventGoingSelectedAsset,
          MarkerIconUtils.mapPinEventInterestedAsset,
          MarkerIconUtils.mapPinEventInterestedSelectedAsset,
        ].map(
          (asset) => MarkerIconUtils.loadMapPinPng(
            asset,
            fallbackFill: MarkerIconUtils.mapPinEventFallbackFill,
            logicalHeight: browsePinHeight,
          ),
        ),
      );
      if (mounted) {
        setState(() {
          _eventGoingIcon = rsvpPins[0];
          _eventGoingSelectedIcon = rsvpPins[1];
          _eventInterestedIcon = rsvpPins[2];
          _eventInterestedSelectedIcon = rsvpPins[3];
          _spotDefaultIcon = normalPin;
          _spotSelectedIcon = normalSelectedPin;
          _spotHighlightedIcon = listPin;
          _spotSelectedHighlightedIcon = listSelectedPin;
          _spotAboveAverageIcon = aboveAveragePin;
          _spotWantToVisitIcon = wantToVisitPin;
          _spotWantToVisitSelectedIcon = wantToVisitSelectedPin;
          _spotVisitedIcon = visitedPin;
          _spotVisitedSelectedIcon = visitedSelectedPin;
          _spotListWantToVisitIcon = listWantToVisitPin;
          _spotListWantToVisitSelectedIcon = listWantToVisitSelectedPin;
          _spotListVisitedIcon = listVisitedPin;
          _spotListVisitedSelectedIcon = listVisitedSelectedPin;
          _addSpotPinIcon = addPin;
          _eventIcon = eventPin;
          _eventSelectedIcon = eventSelectedPin;
        });
      }
    } catch (_) {
      // Ignore icon errors silently
    }
  }

  Future<void> _loadSpotList(String listId) async {
    try {
      final spotListService = Provider.of<SpotListService>(
        context,
        listen: false,
      );
      final list = await spotListService.getSpotListById(listId);

      if (!mounted) return;

      if (list == null) {
        setState(() {
          _selectedList = null;
          _selectedListName = null;
          _showListPreview = false;
          _linkedSpotListEventsFuture = null;
          _highlightedSpotIds.clear();
          _markers = _rebuildMarkers();
        });

        if (_selectedListId == listId) {
          _searchStateServiceRef?.setSelectedListId(null);
        }
        return;
      }

      final eventsService = Provider.of<AdminEventsService>(
        context,
        listen: false,
      );
      final linkedEventsFuture = eventsService
          .getEventsForSpotList(listId)
          .then(
            (events) => partitionLinkedEvents(
              upcomingLinkedEventsFromParkourEvents(events),
            ),
          );

      setState(() {
        _selectedList = list;
        _selectedListName = list.name;
        _linkedSpotListEventsFuture = linkedEventsFuture;
        _highlightedSpotIds = list.effectiveSpotIds.toSet();
        // Rebuild markers to reflect highlighting
        _markers = _rebuildMarkers();
      });

      if (_loadedSpots.isNotEmpty) {
        final merged = await _mergeActiveSpotListSpots(_loadedSpots);
        if (!mounted) return;
        setState(() {
          _loadedSpots = merged;
          _visibleSpots = merged;
          _markers = _rebuildMarkers();
        });
      } else if (_mapController != null) {
        await _loadMapDataForCurrentView();
      }
    } catch (e) {
      debugPrint('Error loading spot list: $e');
    }
  }

  /// Open the spot list preview card for a given list ID
  Future<void> _openSpotListPreview(String listId) async {
    _cameraIntentGeneration++;
    // Load the list if not already loaded
    if (_selectedListId != listId || _selectedList == null) {
      await _loadSpotList(listId);
    }

    if (!mounted || _selectedList == null) return;

    // Collapse bottom sheet if open
    if (_isBottomSheetOpen) {
      _toggleBottomSheet();
    }

    setState(() {
      _showListPreview = true;
      // Close spot/event detail if open
      _selectedSpot = null;
      _selectedEventPin = null;
    });

    // Fit map to show all spots in the list
    if (_selectedList != null && _selectedList!.effectiveSpotIds.isNotEmpty) {
      await _fitMapToSpotList(_selectedList!.effectiveSpotIds);
    }
  }

  /// Fit the map to show all spots in a list with 5% padding
  Future<void> _fitMapToSpotList(List<String> spotIds) async {
    if (spotIds.isEmpty || _mapController == null) return;

    try {
      // Fetch all spots by their IDs
      final spotService = Provider.of<SpotService>(context, listen: false);
      final spots = await Future.wait(
        spotIds.map((id) => spotService.getSpotById(id)),
      );

      // Filter out null spots (spots that don't exist)
      final validSpots = spots.whereType<Spot>().toList();

      if (validSpots.isEmpty) return;

      // Calculate bounds with 5% padding
      final bounds = calculateBoundsForSpots(validSpots);
      if (bounds == null) return;

      // Fit the map to the bounds with padding
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 50.0), // 50px padding
      );
    } catch (e) {
      debugPrint('Error fitting map to spot list: $e');
    }
  }

  void _clearSpotListSelection() {
    setState(() {
      _selectedList = null;
      _selectedListId = null;
      _selectedListName = null;
      _showListPreview = false;
      _linkedSpotListEventsFuture = null;
      _highlightedSpotIds.clear();
      _markers = _rebuildMarkers();
    });

    // Update SearchStateService to persist the change
    final searchState = _searchStateServiceRef;
    if (searchState != null) {
      searchState.setSelectedListId(null);
    }

    if (_mapController != null) {
      _loadMapDataForCurrentView();
    }

    // Update URL query parameter, preserving existing params
    try {
      final routerState = GoRouterState.of(context);
      final currentUri = routerState.uri;
      final queryParams = Map<String, String>.from(currentUri.queryParameters);
      queryParams.remove('listId');

      // Build new URL with updated query params
      final queryString = queryParams.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
          )
          .join('&');
      final newPath = queryString.isNotEmpty
          ? '${currentUri.path}?$queryString'
          : currentUri.path;

      context.go(newPath);
    } catch (e) {
      // Fallback: simple URL update
      context.go('/explore');
    }
  }

  void _toggleBottomSheet() {
    if (_isBottomSheetOpen) {
      _bottomSheetAnimationController.reverse();
    } else {
      _bottomSheetAnimationController.forward();
    }
    setState(() {
      _isBottomSheetOpen = !_isBottomSheetOpen;
      // Clear selected spot/event when opening bottom sheet
      if (_isBottomSheetOpen) {
        _selectedSpot = null;
        _selectedEventPin = null;
      }
    });
  }

  double _collapsedBottomSheetHeight(double screenHeight) {
    return math.max(
      screenHeight * _collapsedBottomSheetHeightFraction,
      _collapsedBottomSheetMinHeight,
    );
  }

  double _bottomSheetHeight(double screenHeight, double t) {
    final collapsed = _collapsedBottomSheetHeight(screenHeight);
    final expanded = screenHeight * _expandedBottomSheetHeightFraction;
    return lerpDouble(collapsed, expanded, t)!;
  }

  // Public API to check if bottom sheet is open
  bool get isBottomSheetOpen => _isBottomSheetOpen;

  // Public API so parent can collapse on Explore tab re-tap
  void collapseBottomSheetIfOpen() {
    if (_isBottomSheetOpen) {
      _toggleBottomSheet();
    }
  }

  // Public API so parent can open bottom sheet if closed
  void openBottomSheetIfClosed() {
    if (!_isBottomSheetOpen) {
      _toggleBottomSheet();
    }
  }

  /// Android system back: dismisses the topmost overlay on the map (filters,
  /// expanded sheet, selected pin card, list preview, long-press marker).
  /// Returns false when nothing was open, so the caller can leave the app.
  bool handleSystemBack() {
    if (_showFiltersDialog) {
      _closeFiltersDialog();
      return true;
    }
    if (_isBottomSheetOpen) {
      _toggleBottomSheet();
      return true;
    }
    if (_selectedSpot != null ||
        _selectedEventPin != null ||
        _showListPreview ||
        _longPressedLocation != null) {
      setState(() {
        _selectedSpot = null;
        _selectedEventPin = null;
        _showListPreview = false;
        _longPressedLocation = null;
        _longPressHandled = false;
        _markers = _rebuildMarkers();
      });
      return true;
    }
    return false;
  }

  // Public API to check if spot detail is open
  bool get isSpotDetailOpen => _selectedSpot != null;

  // Public API so parent can close spot detail if open
  void closeSpotDetailIfOpen() {
    if (_selectedSpot != null && !_isBottomSheetOpen) {
      setState(() {
        _selectedSpot = null;
        _markers = _rebuildMarkers();
      });
    }
  }

  // Public API to close spot detail regardless of bottom sheet state
  void closeSpotDetail() {
    if (_selectedSpot != null) {
      setState(() {
        _selectedSpot = null;
        _markers = _rebuildMarkers();
      });
    }
  }

  // Public API to check if event detail card is open
  bool get isEventDetailOpen => _selectedEventPin != null;

  // Public API so parent can close event detail if open
  void closeEventDetail() {
    if (_selectedEventPin != null) {
      setState(() {
        _selectedEventPin = null;
        _markers = _rebuildMarkers();
      });
    }
  }

  Timer? _cameraMoveDebounce;

  void _onMapCameraMove(CameraPosition position) {
    if (!mounted) return;
    _cameraPosition.value = position;

    // Persist camera position
    final searchState = Provider.of<SearchStateService>(context, listen: false);
    searchState.saveMapCamera(
      position.target.latitude,
      position.target.longitude,
      position.zoom,
    );
    _lastKnownZoom = position.zoom;

    // Debounce loading spots to avoid too many requests while user is panning
    _cameraMoveDebounce?.cancel();
    _cameraMoveDebounce = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        _loadMapDataForCurrentView();
      }
    });
  }

  // Removed: _nextImage and _previousImage – image paging handled inside SpotCard

  void _handleDragStart(DragStartDetails details) {
    _dragStartY = details.globalPosition.dy;
    _isDragging = true;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;

    final currentY = details.globalPosition.dy;
    final deltaY = currentY - _dragStartY;
    final sensitivity = 2.0; // Higher sensitivity for better responsiveness

    // Only trigger if drag distance is significant
    if (deltaY.abs() > 20) {
      if (deltaY < -sensitivity && !_isBottomSheetOpen) {
        // Dragging up - expand
        _toggleBottomSheet();
        _isDragging = false;
      } else if (deltaY > sensitivity && _isBottomSheetOpen) {
        // Dragging down - collapse
        _toggleBottomSheet();
        _isDragging = false;
      }
    }
  }

  void _handleDragEnd(DragEndDetails details) {
    _isDragging = false;
  }

  Future<void> _handleLongPress(LatLng position) async {
    // Don't show add spot button if filter dialog is open
    if (_showFiltersDialog) {
      _longPressHandled = false; // Reset if we're not going to handle it
      return;
    }
    // Note: _longPressHandled is already set to true in the timer callback
    // before this async function is called, so onPointerUp won't interfere

    // Collapse bottom sheet if open (similar to when spot detail card is shown)
    if (_isBottomSheetOpen) {
      await _bottomSheetAnimationController.reverse();
      if (!mounted) {
        _longPressHandled = false; // Reset if unmounted
        return;
      }
      setState(() {
        _isBottomSheetOpen = false;
      });
    }
    // Set the long pressed location to show the add spot button
    if (mounted) {
      setState(() {
        _longPressedLocation = position;
        // Rebuild markers to include the long-pressed location marker
        _markers = _rebuildMarkers();
      });
    }
  }

  Future<void> _locateSpot(Spot spot) async {
    _cameraIntentGeneration++;
    final viewport = MediaQuery.sizeOf(context);

    // Collapse bottom sheet if open
    if (_isBottomSheetOpen) {
      await _bottomSheetAnimationController.reverse();
      if (mounted) {
        setState(() {
          _isBottomSheetOpen = false;
        });
      }
    }

    // Focus the spot with zoom-in (no zoom-out). On small screens the spot
    // lands above the detail card. One update: chained ones cancel on Android.
    if (_mapController != null) {
      await _mapController!.animateCamera(
        selectedSpotCameraUpdate(
          target: LatLng(spot.latitude, spot.longitude),
          currentZoom: _lastKnownZoom,
          viewportWidth: viewport.width,
          viewportHeight: viewport.height,
        ),
      );
    }

    // Select the spot and refresh markers to show detail card overlay
    if (mounted) {
      setState(() {
        _selectedSpot = spot;
        _selectedEventPin = null;
        _markers = _rebuildMarkers();
      });
    }
  }

  Future<void> _selectEventPin(EventMapPin pin, {bool focusMap = true}) async {
    if (focusMap) _cameraIntentGeneration++;
    if (_isBottomSheetOpen) {
      await _bottomSheetAnimationController.reverse();
      if (mounted) {
        setState(() {
          _isBottomSheetOpen = false;
        });
      }
    }

    if (focusMap && _mapController != null) {
      await _mapController!.animateCamera(
        focusCameraUpdate(
          target: LatLng(pin.latitude, pin.longitude),
          currentZoom: _lastKnownZoom,
        ),
      );
    }

    if (mounted) {
      setState(() {
        _selectedEventPin = pin;
        _selectedSpot = null;
        _showListPreview = false;
        _markers = _rebuildMarkers();
      });
    }
  }

  Future<void> _locateSpotById(String spotId) async {
    if (_locateSpotInFlight == spotId) return;
    _locateSpotInFlight = spotId;

    // Wait for spot service to be available
    _spotServiceRef ??= Provider.of<SpotService>(context, listen: false);

    if (_spotServiceRef == null) {
      _locateSpotInFlight = null;
      return;
    }

    try {
      final spot = await _spotServiceRef!.getSpotById(spotId);
      if (spot != null && mounted) {
        await _locateSpot(spot);
        // Clear the query parameter from URL after successful location
        if (mounted &&
            GoRouterState.of(context).uri.queryParameters['locateSpotId'] !=
                null) {
          context.go('/explore');
        }
      }
    } catch (e) {
      // Ignore errors - spot might not be found or service not ready
      if (mounted) {
        debugPrint('Failed to locate spot $spotId: $e');
      }
    } finally {
      if (_locateSpotInFlight == spotId) {
        _locateSpotInFlight = null;
      }
    }
  }

  Future<void> _locateEventById(String eventId) async {
    try {
      final admin = Provider.of<AdminEventsService>(context, listen: false);
      final event = await admin.getEventById(eventId);
      if (event == null || !mounted) return;

      final eventMapService = Provider.of<EventMapService>(
        context,
        listen: false,
      );
      final target = await eventMapService.resolveLocateTargetForEvent(event);
      if (target == null || !mounted) return;

      if (target.isSpotList) {
        await _locateSpotListById(target.spotListId!);
        if (mounted) {
          context.go('/explore');
        }
        return;
      }

      final pin = target.pin!;
      EventMapPin? loadedPin;
      for (final candidate in _loadedEventPins) {
        if (candidate.eventId == eventId) {
          loadedPin = candidate;
          break;
        }
      }

      await _selectEventPin(loadedPin ?? pin, focusMap: true);
      if (mounted) {
        context.go('/explore');
      }
    } catch (e) {
      if (mounted) {
        debugPrint('Failed to locate event $eventId: $e');
      }
    }
  }

  Future<void> _locateSpotListById(String listId) async {
    _searchStateServiceRef?.setSelectedListId(listId);
    if (mounted) {
      setState(() => _selectedListId = listId);
    }
    await _openSpotListPreview(listId);
  }

  Future<void> _clearExploreFilters() async {
    final searchState = Provider.of<SearchStateService>(context, listen: false);
    await searchState.clearAllFilters();
  }

  void _navigateToAddSpotFromExplore() {
    _navigateToExploreAddPath('/spots/add');
  }

  void _navigateToAddEventFromExplore() {
    _navigateToExploreAddPath('/events/add');
  }

  void _navigateToExploreAddPath(String path) {
    final center = _mapCenterFromSearchState();
    final queryParameters = <String, String>{};
    if (center != null) {
      queryParameters['lat'] = center.latitude.toString();
      queryParameters['lng'] = center.longitude.toString();
    }
    final addUri = Uri(
      path: path,
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
    final authService = Provider.of<AuthService>(context, listen: false);

    if (!authService.isAuthenticated) {
      context.go('/login?redirectTo=${Uri.encodeComponent(addUri.toString())}');
    } else if (!authService.isProfileReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.exploreLoadingProfile),
        ),
      );
    } else {
      context.go(addUri.toString());
    }
  }

  Widget _buildAddSpotSuggestion({required bool compact}) {
    final l10n = AppLocalizations.of(context)!;
    return _buildExploreAddSuggestion(
      compact: compact,
      message: l10n.exploreNoSpotsAddSuggestion,
      buttonLabel: l10n.exploreAddSpotTitle,
      icon: Icons.add_location_alt_outlined,
      onPressed: _navigateToAddSpotFromExplore,
    );
  }

  Widget _buildAddEventSuggestion({required bool compact}) {
    final l10n = AppLocalizations.of(context)!;
    return _buildExploreAddSuggestion(
      compact: compact,
      message: l10n.exploreNoEventsAddSuggestion,
      buttonLabel: l10n.addHubEventButton,
      icon: Icons.event_available_outlined,
      onPressed: _navigateToAddEventFromExplore,
    );
  }

  Widget _buildExploreAddSuggestion({
    required bool compact,
    required String message,
    required String buttonLabel,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 0 : 16,
        compact ? 16 : 8,
        compact ? 0 : 16,
        compact ? 8 : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          SizedBox(height: compact ? 12 : 16),
          OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(buttonLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildExploreSpotsEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasFilters = _hasActiveFilters();
    final hasSearch = _searchQuery.isNotEmpty;

    final IconData icon;
    if (hasFilters) {
      icon = Icons.filter_alt_off_outlined;
    } else if (hasSearch) {
      icon = Icons.search_off;
    } else {
      icon = Icons.location_off;
    }

    final title = hasSearch
        ? l10n.exploreNoSpotsSearch
        : l10n.exploreNoSpotsArea;
    final hint = hasFilters
        ? l10n.exploreNoSpotsFiltersHint
        : l10n.exploreNoSpotsMapHint;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 64,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                if (hasFilters) ...[
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () async {
                      await _clearExploreFilters();
                    },
                    child: Text(l10n.exploreClearFiltersAction),
                  ),
                ],
                _buildAddSpotSuggestion(compact: true),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVisibleSpotCard(Spot spot, int index) {
    final bool isHighlighted =
        spot.id != null && _highlightedSpotIds.contains(spot.id);
    return SpotCard(
      key: ValueKey(spot.id ?? 'spot-$index'),
      spot: spot,
      showCheckInPresence: true,
      upcomingEventPin: _upcomingEventPinForSpot(spot),
      spotListId: isHighlighted ? _selectedListId : null,
      spotListName: isHighlighted ? _selectedListName : null,
      onSpotListTap: isHighlighted && _selectedListId != null
          ? () => _openSpotListPreview(_selectedListId!)
          : null,
      onTapWithImageIndex: (imageIndex) {
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(LatLng(spot.latitude, spot.longitude)),
        );
        final baseUrl = UrlService.generateNavigationUrl(
          spot.id!,
          countryCode: spot.countryCode,
          city: spot.city,
        );
        final navigationUrl = imageIndex > 0
            ? '$baseUrl?imageIndex=$imageIndex'
            : baseUrl;
        context.push(navigationUrl);
      },
      onLocate: () => _locateSpot(spot),
    );
  }

  Widget _buildSpotsList() {
    final screenWidth = MediaQuery.of(context).size.width;
    final useGrid = screenWidth >= 600; // Use grid layout on wider screens

    if (useGrid) {
      const maxCrossAxisExtent = 480.0;
      const spacing = 12.0;

      return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                // A card's photo is 16:9, so it grows with the column: size
                // the row for the photo plus the text below it. A fixed 440
                // fit narrow columns but cut off cards in wide ones (iPad or
                // iPhone Duo in landscape).
                final width = constraints.crossAxisExtent;
                final columns = (width / (maxCrossAxisExtent + spacing))
                    .ceil()
                    .clamp(1, 99);
                final columnWidth = (width - spacing * (columns - 1)) / columns;
                final rowHeight = math.max(440.0, columnWidth * 9 / 16 + 256);
                return SliverGrid(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: maxCrossAxisExtent,
                    mainAxisExtent: rowHeight,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return _buildVisibleSpotCard(_visibleSpots[index], index);
                  }, childCount: _visibleSpots.length),
                );
              },
            ),
          ),
          SliverToBoxAdapter(child: _buildAddSpotSuggestion(compact: false)),
        ],
      );
    }

    // Use list layout on narrower screens
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildVisibleSpotCard(_visibleSpots[index], index),
              );
            }, childCount: _visibleSpots.length),
          ),
        ),
        SliverToBoxAdapter(child: _buildAddSpotSuggestion(compact: false)),
      ],
    );
  }

  EventMapPin? _upcomingEventPinForSpot(Spot spot) {
    final id = spot.id;
    if (id == null) return null;
    return _eventPinBySpotId[id];
  }

  Widget _buildEventOverlayCard({required double maxWidth}) {
    final pin = _selectedEventPin!;
    return EventCard(
      pin: pin,
      variant: EventCardVariant.overlay,
      maxWidth: maxWidth,
      onTapWithImageIndex: (imageIndex) {
        final path = '/event/${pin.eventId}';
        final navigationUrl = imageIndex > 0
            ? '$path?imageIndex=$imageIndex'
            : path;
        context.push(navigationUrl);
      },
      onClose: () {
        setState(() {
          _selectedEventPin = null;
          _markers = _rebuildMarkers();
        });
      },
    );
  }

  Widget _buildCommunityStream(ProfileLinkService profileLinks) {
    // Key by loaded bounds so a map-move reload remounts the stream and
    // re-centers on "now"; "Show earlier" keeps the same bounds/key.
    // Include lens so switching filters remounts and re-centers cleanly.
    return CommunityActivityStream(
      key: ValueKey(
        'community-stream_'
        '${_communityMinLat}_${_communityMaxLat}_'
        '${_communityMinLng}_${_communityMaxLng}_'
        '${_communityLens.name}_'
        '$_communityLoadGeneration',
      ),
      feed: _loadedCommunityFeed,
      loadingMorePast: _isLoadingMoreCommunityPast,
      loadingMoreUpcoming: _isLoadingMoreCommunityUpcoming,
      onLoadMorePast: _loadMoreCommunityPast,
      onLoadMoreUpcoming: _loadMoreCommunityUpcoming,
      onAddEvent: _navigateToAddEventFromExplore,
      lens: _communityLens,
      onLensChanged: _onCommunityLensChanged,
      onOpenSpot: (item) {
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(LatLng(item.latitude, item.longitude)),
        );
        context.push(
          UrlService.generateNavigationUrl(
            item.spotId,
            countryCode: item.countryCode,
            city: item.city,
          ),
        );
      },
      onOpenEvent: (pin) {
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(LatLng(pin.latitude, pin.longitude)),
        );
        context.push('/event/${pin.eventId}');
      },
      onLocateSpot: (item) => _locateSpotById(item.spotId),
      onLocateEvent: (pin) => _selectEventPin(pin, focusMap: true),
      onOpenActor: (userId) => navigateToUserProfileForCheckIn(context, userId),
      canOpenActor: profileLinks.canOpen,
    );
  }

  void _onCommunityLensChanged(CommunityActivityLens lens) {
    if (lens == _communityLens) return;
    setState(() {
      _communityLens = lens;
      _loadedCommunityFeed = CommunityActivityFeed.empty;
    });
    _reloadCommunityFeedForLens();
  }

  Widget _buildExploreCommunityBody(BuildContext context) {
    if (_isLoadingCommunityForView && _loadedCommunityFeed.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadedCommunityFeed.isEmpty) {
      // Area totals stay unfiltered; a positive total with an empty page means
      // this lens has nothing in the viewport (vs no activity at all).
      if (!_communityLoadFailed &&
          _communityLens != CommunityActivityLens.all &&
          _loadedCommunityFeed.totalCount > 0) {
        return _buildExploreCommunityLensEmptyState(context);
      }
      return _buildExploreCommunityEmptyState(context);
    }
    // Only the stream rebuilds when profile lookups finish.
    return Consumer<ProfileLinkService>(
      builder: (context, profileLinks, _) =>
          _buildCommunityStream(profileLinks),
    );
  }

  /// Full-bleed scroll so the scrollbar hugs the sheet; content stays at the
  /// same measure as [CommunityActivityStream] cards.
  Widget _buildExploreCommunityScrollBody({
    required BoxConstraints constraints,
    required Widget child,
  }) {
    final sideGutter = math.max(
      0.0,
      (constraints.maxWidth - CommunityActivityStream.maxContentWidth) / 2,
    );
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24 + sideGutter,
            16,
            24 + sideGutter,
            16,
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildExploreCommunityEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final failed = _communityLoadFailed;
    return LayoutBuilder(
      builder: (context, constraints) {
        return _buildExploreCommunityScrollBody(
          constraints: constraints,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                failed ? Icons.cloud_off_outlined : Icons.timeline_outlined,
                size: 64,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                failed
                    ? l10n.communityStreamLoadFailed
                    : l10n.exploreNoCommunityArea,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              if (failed)
                TextButton.icon(
                  onPressed: _isLoadingCommunityForView
                      ? null
                      : _loadMapDataForCurrentView,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.communityStreamRetry),
                )
              else ...[
                Text(
                  l10n.exploreNoCommunityAreaHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                _buildAddEventSuggestion(compact: true),
              ],
            ],
          ),
        );
      },
    );
  }

  String _communityLensEmptyTitle(AppLocalizations l10n) {
    switch (_communityLens) {
      case CommunityActivityLens.all:
        return l10n.exploreNoCommunityArea;
      case CommunityActivityLens.events:
        return l10n.communityStreamFilterEmptyEvents;
      case CommunityActivityLens.sessions:
        return l10n.communityStreamFilterEmptySessions;
      case CommunityActivityLens.contributions:
        return l10n.communityStreamFilterEmptyContributions;
    }
  }

  Widget _buildExploreCommunityLensEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final feed = _loadedCommunityFeed;
    final showEarlier = feed.hasMorePast;
    final showMoreUpcoming = feed.hasMoreUpcoming;
    final suggestAddEvent =
        _communityLens == CommunityActivityLens.events && !showMoreUpcoming;

    return LayoutBuilder(
      builder: (context, constraints) {
        return _buildExploreCommunityScrollBody(
          constraints: constraints,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CommunityActivityKindFilter(
                value: _communityLens,
                onChanged: _onCommunityLensChanged,
              ),
              const SizedBox(height: 16),
              Icon(
                Icons.filter_list_off_outlined,
                size: 64,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                _communityLensEmptyTitle(l10n),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.communityStreamFilterEmptyHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              if (showEarlier || showMoreUpcoming) ...[
                const SizedBox(height: 16),
                if (showEarlier)
                  TextButton(
                    onPressed: _isLoadingMoreCommunityPast
                        ? null
                        : _loadMoreCommunityPast,
                    child: Text(
                      _isLoadingMoreCommunityPast
                          ? l10n.communityStreamShowEarlierGeneric
                          : (feed.pastTotal > feed.loadedPastCount
                                ? l10n.communityStreamShowEarlier(
                                    feed.pastTotal - feed.loadedPastCount,
                                  )
                                : l10n.communityStreamShowEarlierGeneric),
                    ),
                  ),
                if (showMoreUpcoming)
                  TextButton(
                    onPressed: _isLoadingMoreCommunityUpcoming
                        ? null
                        : _loadMoreCommunityUpcoming,
                    child: Text(
                      feed.upcomingTotal > feed.loadedUpcomingCount
                          ? l10n.communityStreamShowMoreUpcoming(
                              feed.upcomingTotal - feed.loadedUpcomingCount,
                            )
                          : l10n.communityStreamShowMoreUpcomingGeneric,
                    ),
                  ),
              ],
              if (suggestAddEvent) _buildAddEventSuggestion(compact: true),
            ],
          ),
        );
      },
    );
  }

  int _exploreSpotCountForHeader() => _totalSpotsInView ?? _visibleSpots.length;

  int _exploreCommunityCountForHeader() => _loadedCommunityFeed.totalCount;

  String _exploreFiltersDoneLabel(AppLocalizations l10n) {
    if (_isLoadingMapData) {
      return l10n.exploreDoneFilters;
    }
    return l10n.exploreDoneFiltersWithCount(_exploreSpotCountForHeader());
  }

  void _closeFiltersDialog() {
    if (!_showFiltersDialog) return;
    setState(() {
      _showFiltersDialog = false;
    });
  }

  String? _exploreSpotsSegmentSuffix(AppLocalizations l10n) {
    if (_totalSpotsInView != null &&
        _bestShownCount != null &&
        _bestShownCount! < _totalSpotsInView!) {
      return l10n.exploreMapBestShownParenthetical(_bestShownCount!).trim();
    }
    return null;
  }

  Widget _buildSpotListPreviewCard({required double maxWidth}) {
    if (_selectedList == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final spotCount = _selectedList!.effectiveSpotIds.length;
    final spotCountText = l10n.exploreSpotCountShort(spotCount);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: PointerInterceptor(
        child: InkWell(
          onTap: _selectedListId != null
              ? () {
                  // Navigate to full spot list detail page
                  context.push('/list/$_selectedListId');
                }
              : null,
          borderRadius: BorderRadius.circular(12),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with close button
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.list,
                              color: Theme.of(context).colorScheme.primary,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedList!.name,
                                style: Theme.of(context).textTheme.titleLarge,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            _showListPreview = false;
                          });
                        },
                        tooltip: AppLocalizations.of(context)!
                            .exploreCloseTooltip,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Description if available
                  if (_selectedList!.description != null &&
                      _selectedList!.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _selectedList!.description!,
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  LinkedUpcomingEventPanel(
                    eventsFuture: _linkedSpotListEventsFuture,
                    margin: const EdgeInsets.only(bottom: 12),
                    compact: true,
                  ),
                  // Spot count
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 18,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        spotCountText,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      // On mobile, don't resize when keyboard opens - the search bar is at top and would be
      // pushed out of view when the bottom sheet is expanded. Let the keyboard overlay instead.
      resizeToAvoidBottomInset: !MobileDetectionService.isMobileDevice,
      body: Stack(
        children: [
          // Determine initial camera position - use persisted state, user location, or default
          Consumer<SearchStateService>(
            builder: (context, searchState, child) {
              LatLng initialTarget = const LatLng(
                AppConfig.defaultMapCenterLat,
                AppConfig.defaultMapCenterLng,
              ); // Default center location
              double initialZoom = 14;

              // Use persisted camera position if available
              if (searchState.centerLat != null &&
                  searchState.centerLng != null &&
                  searchState.zoom != null) {
                initialTarget = LatLng(
                  searchState.centerLat!,
                  searchState.centerLng!,
                );
                initialZoom = searchState.zoom!;
              }
              // Otherwise try to use current user location
              else if (_currentPosition != null) {
                initialTarget = LatLng(
                  _currentPosition!.latitude,
                  _currentPosition!.longitude,
                );
                initialZoom = 15;
              }

              final CameraPosition initialCameraPosition = CameraPosition(
                target: initialTarget,
                zoom: initialZoom,
              );

              return Stack(
                children: [
                  // Map View
                  GoogleMap(
                    initialCameraPosition: initialCameraPosition,
                    mapType: _isSatelliteView ? MapType.hybrid : MapType.normal,
                    markers: _markers,
                    myLocationEnabled: true,
                    // The map has its own locate button; hide the SDK one.
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    zoomGesturesEnabled:
                        !_isBottomSheetOpen &&
                        !_showFiltersDialog &&
                        ((_selectedSpot == null &&
                                _selectedEventPin == null &&
                                !_showListPreview) ||
                            !MobileDetectionService.isMobileDevice),
                    scrollGesturesEnabled:
                        !_isBottomSheetOpen &&
                        !_showFiltersDialog &&
                        ((_selectedSpot == null &&
                                _selectedEventPin == null &&
                                !_showListPreview) ||
                            !MobileDetectionService.isMobileDevice),
                    rotateGesturesEnabled:
                        !_isBottomSheetOpen &&
                        !_showFiltersDialog &&
                        ((_selectedSpot == null &&
                                _selectedEventPin == null &&
                                !_showListPreview) ||
                            !MobileDetectionService.isMobileDevice),
                    tiltGesturesEnabled:
                        !_isBottomSheetOpen &&
                        !_showFiltersDialog &&
                        ((_selectedSpot == null &&
                                _selectedEventPin == null &&
                                !_showListPreview) ||
                            !MobileDetectionService.isMobileDevice),
                    liteModeEnabled: kIsWeb,
                    compassEnabled: false,
                    onMapCreated: (GoogleMapController controller) {
                      _mapController = controller;
                      _cameraPosition.value = null;
                      _mapCreatedOffScreen = !_mapTabActivatedBeforeMapCreated;
                      _mapTabActivatedBeforeMapCreated = false;
                      _lastKnownZoom = initialCameraPosition.zoom;
                      if (!_mapReady.isCompleted) _mapReady.complete();

                      // Open spot list preview if listId came from URL
                      if (widget.initialListId != null &&
                          _selectedListId == widget.initialListId) {
                        // Wait a bit for the map to be fully ready
                        Future.delayed(const Duration(milliseconds: 500), () {
                          if (mounted &&
                              _mapController != null &&
                              _selectedListId != null) {
                            _openSpotListPreview(_selectedListId!);
                          }
                        });
                      }

                      // Check for locateSpotId / locateEventId query parameters if not already set
                      if (_spotIdToLocate == null || _eventIdToLocate == null) {
                        try {
                          final routerState = GoRouterState.of(context);
                          if (_spotIdToLocate == null) {
                            final locateSpotId =
                                routerState.uri.queryParameters['locateSpotId'];
                            if (locateSpotId != null &&
                                locateSpotId.isNotEmpty) {
                              _spotIdToLocate = locateSpotId;
                            }
                          }
                          if (_eventIdToLocate == null) {
                            final locateEventId = routerState
                                .uri
                                .queryParameters['locateEventId'];
                            if (locateEventId != null &&
                                locateEventId.isNotEmpty) {
                              _eventIdToLocate = locateEventId;
                            }
                          }
                        } catch (e) {
                          // Ignore errors when accessing router state
                        }
                      }

                      // Load spots for the current view after a short delay to ensure map is ready
                      Future.delayed(const Duration(milliseconds: 500), () {
                        if (!mounted || _mapController == null) return;
                        _loadMapDataForCurrentView();

                        // If we have a spot ID to locate, locate it after spots are loaded
                        if (_spotIdToLocate != null) {
                          final spotId = _spotIdToLocate!;
                          _spotIdToLocate =
                              null; // Clear before attempting to locate
                          Future.delayed(const Duration(milliseconds: 300), () {
                            if (mounted) _locateSpotById(spotId);
                          });
                        }

                        if (_eventIdToLocate != null) {
                          final eventId = _eventIdToLocate!;
                          _eventIdToLocate =
                              null; // Clear before attempting to locate
                          Future.delayed(const Duration(milliseconds: 300), () {
                            if (mounted) _locateEventById(eventId);
                          });
                        }
                      });

                      // A city/country URL owns the initial camera
                      // (_resolveInitialLocation); restoring the persisted
                      // camera or centering on the user would compete with it.
                      if (widget.initialLocationQuery?.isNotEmpty ?? false) {
                        return;
                      }

                      // Restore persisted camera after map is ready (in case state loaded late)
                      final state = Provider.of<SearchStateService>(
                        context,
                        listen: false,
                      );
                      if (state.centerLat != null &&
                          state.centerLng != null &&
                          state.zoom != null) {
                        controller.moveCamera(
                          CameraUpdate.newCameraPosition(
                            CameraPosition(
                              target: LatLng(
                                state.centerLat!,
                                state.centerLng!,
                              ),
                              zoom: state.zoom!,
                            ),
                          ),
                        );
                      } else {
                        // No persisted camera: try to center on the user's current location
                        _getCurrentLocation();
                      }
                    },
                    onCameraMove: (CameraPosition position) {
                      _onMapCameraMove(position);
                    },
                    onTap: (LatLng position) {
                      // On mobile web, tap on autocomplete can pass through when overlay dismisses.
                      // Ignore map taps for a short window after selecting a spot from autocomplete.
                      if (kIsWeb &&
                          MobileDetectionService.isMobileDevice &&
                          _lastAutocompleteSpotSelection != null &&
                          DateTime.now()
                                  .difference(_lastAutocompleteSpotSelection!)
                                  .inMilliseconds <
                              400) {
                        _lastAutocompleteSpotSelection = null;
                        return;
                      }
                      // Dismiss map cards or list preview when map is tapped (but not when markers are tapped)
                      if ((_selectedSpot != null ||
                              _selectedEventPin != null ||
                              _showListPreview) &&
                          !_isBottomSheetOpen) {
                        setState(() {
                          _selectedSpot = null;
                          _selectedEventPin = null;
                          _showListPreview = false;
                          // Rebuild markers to clear selection color
                          _markers = _rebuildMarkers();
                        });
                      }
                      // Clear long press location on regular tap
                      // The overlay handles most dismissals, but this is a safety net
                      if (_longPressedLocation != null && !_longPressHandled) {
                        setState(() {
                          _longPressedLocation = null;
                          _longPressHandled = false;
                          // Rebuild markers to remove the long-pressed location marker
                          _markers = _rebuildMarkers();
                        });
                      }
                    },
                    onLongPress: (LatLng position) async {
                      // This works on desktop web (right click) but not on mobile web
                      // Mobile web uses the GestureDetector overlay below
                      if (kIsWeb && MobileDetectionService.isMobileDevice) {
                        return; // Let the overlay handle it on mobile web
                      }
                      await _handleLongPress(position);
                    },
                  ),

                  // Remembers where the finger lands so marker taps can be
                  // resolved to the nearest pin (Android); never consumes.
                  if (MarkerTapResolver.isNeeded)
                    Positioned.fill(
                      child: Listener(
                        behavior: HitTestBehavior.translucent,
                        onPointerDown: (PointerDownEvent e) =>
                            _markerTapResolver.recordPointerDown(
                              e.localPosition,
                            ),
                      ),
                    ),

                  // Map clickable overlay when bottom sheet is expanded
                  if (_isBottomSheetOpen)
                    Positioned.fill(
                      child: PointerInterceptor(
                        child: GestureDetector(
                          onTap: _toggleBottomSheet, // Collapse sheet when map is tapped
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                    ),

                  // Long press detection overlay for mobile web (Google Maps doesn't support onLongPress on mobile web)
                  // Uses Listener to detect pointer events without blocking map gestures
                  if (kIsWeb &&
                      MobileDetectionService.isMobileDevice &&
                      !_isBottomSheetOpen &&
                      !_showFiltersDialog &&
                      _selectedSpot == null &&
                      _selectedEventPin == null &&
                      !_showListPreview &&
                      _longPressedLocation == null)
                    Positioned.fill(
                      child: Listener(
                        behavior: HitTestBehavior.translucent,
                        onPointerDown: (PointerDownEvent event) {
                          // Reset handled flag for new press
                          _longPressHandled = false;

                          // Cancel any existing timer
                          _longPressTimer?.cancel();

                          // Store the start position
                          _longPressStartPosition = event.localPosition;

                          // Start a timer to detect long press (500ms)
                          _longPressTimer = Timer(
                            const Duration(milliseconds: 500),
                            () async {
                              if (_mapController == null ||
                                  _longPressStartPosition == null ||
                                  !mounted) {
                                return;
                              }

                              // Mark as handled IMMEDIATELY before any async operations
                              // This prevents onPointerUp from clearing it
                              _longPressHandled = true;

                              try {
                                // The overlay fills the map, so localPosition is
                                // map-relative; on web logical px == CSS px,
                                // which is what getLatLng expects. The plugin
                                // uses the map's Mercator projection, so this is
                                // exact anywhere on the map.
                                final start = _longPressStartPosition!;
                                final longPressLatLng = await _mapController!
                                    .getLatLng(
                                      ScreenCoordinate(
                                        x: start.dx.round(),
                                        y: start.dy.round(),
                                      ),
                                    );
                                if (!mounted) return;

                                // Clear timer and position after marking as handled
                                _longPressTimer = null;
                                _longPressStartPosition = null;

                                await _handleLongPress(longPressLatLng);
                              } catch (e) {
                                debugPrint(
                                  'Error converting long press position: $e',
                                );
                                // Clear on error too
                                _longPressTimer = null;
                                _longPressStartPosition = null;
                                _longPressHandled = false;
                              }
                            },
                          );
                        },
                        onPointerUp: (PointerUpEvent event) {
                          // Only cancel if long press hasn't been handled yet
                          // Check the flag first (set synchronously in timer callback)
                          if (!_longPressHandled) {
                            _longPressTimer?.cancel();
                            _longPressTimer = null;
                            _longPressStartPosition = null;
                          }
                        },
                        onPointerCancel: (PointerCancelEvent event) {
                          // Only cancel if long press hasn't been handled yet
                          if (!_longPressHandled) {
                            _longPressTimer?.cancel();
                            _longPressTimer = null;
                            _longPressStartPosition = null;
                          }
                        },
                        onPointerMove: (PointerMoveEvent event) {
                          // Cancel long press if pointer moves significantly (user is panning)
                          // But only if it hasn't been handled yet
                          if (_longPressStartPosition != null &&
                              !_longPressHandled) {
                            final distance =
                                (event.localPosition - _longPressStartPosition!)
                                    .distance;
                            if (distance > 10) {
                              // 10 pixels threshold
                              _longPressTimer?.cancel();
                              _longPressTimer = null;
                              _longPressStartPosition = null;
                            }
                          }
                        },
                        child: Container(color: Colors.transparent),
                      ),
                    ),

                  // Location Loading Indicator
                  if (_isGettingLocation)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 80,
                      right: 16,
                      child: PointerInterceptor(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  AppLocalizations.of(context)!
                                      .exploreFindingLocation,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Spot Detail Card (when marker is selected)
                  if (_selectedSpot != null && !_isBottomSheetOpen)
                    Positioned(
                      left: 16,
                      right: MediaQuery.of(context).size.width >= 600
                          ? null
                          : 16,
                      bottom: 16,
                      child: MediaQuery.of(context).size.width >= 600
                          ? SpotCard(
                              spot: _selectedSpot!,
                              variant: SpotCardVariant.overlay,
                              showCheckInPresence: true,
                              upcomingEventPin: _upcomingEventPinForSpot(
                                _selectedSpot!,
                              ),
                              maxWidth: 400,
                              spotListId:
                                  (_selectedSpot!.id != null &&
                                      _highlightedSpotIds.contains(
                                        _selectedSpot!.id,
                                      ))
                                  ? _selectedListId
                                  : null,
                              spotListName:
                                  (_selectedSpot!.id != null &&
                                      _highlightedSpotIds.contains(
                                        _selectedSpot!.id,
                                      ))
                                  ? _selectedListName
                                  : null,
                              onSpotListTap:
                                  (_selectedSpot!.id != null &&
                                      _highlightedSpotIds.contains(
                                        _selectedSpot!.id,
                                      ) &&
                                      _selectedListId != null)
                                  ? () => _openSpotListPreview(_selectedListId!)
                                  : null,
                              onTapWithImageIndex: (imageIndex) {
                                final baseUrl =
                                    UrlService.generateNavigationUrl(
                                      _selectedSpot!.id!,
                                      countryCode: _selectedSpot!.countryCode,
                                      city: _selectedSpot!.city,
                                    );
                                final navigationUrl = imageIndex > 0
                                    ? '$baseUrl?imageIndex=$imageIndex'
                                    : baseUrl;
                                context.push(navigationUrl);
                              },
                              onViewDetails: () {
                                final baseUrl =
                                    UrlService.generateNavigationUrl(
                                      _selectedSpot!.id!,
                                      countryCode: _selectedSpot!.countryCode,
                                      city: _selectedSpot!.city,
                                    );
                                // For onViewDetails, we don't have access to image index, so just use base URL
                                context.push(baseUrl);
                              },
                              onClose: () {
                                setState(() {
                                  _selectedSpot = null;
                                  _markers = _rebuildMarkers();
                                });
                              },
                            )
                          : Center(
                              child: SpotCard(
                                spot: _selectedSpot!,
                                variant: SpotCardVariant.overlay,
                                showCheckInPresence: true,
                                upcomingEventPin: _upcomingEventPinForSpot(
                                  _selectedSpot!,
                                ),
                                maxWidth: double.infinity,
                                spotListId:
                                    (_selectedSpot!.id != null &&
                                        _highlightedSpotIds.contains(
                                          _selectedSpot!.id,
                                        ))
                                    ? _selectedListId
                                    : null,
                                spotListName:
                                    (_selectedSpot!.id != null &&
                                        _highlightedSpotIds.contains(
                                          _selectedSpot!.id,
                                        ))
                                    ? _selectedListName
                                    : null,
                                onSpotListTap:
                                    (_selectedSpot!.id != null &&
                                        _highlightedSpotIds.contains(
                                          _selectedSpot!.id,
                                        ) &&
                                        _selectedListId != null)
                                    ? () =>
                                          _openSpotListPreview(_selectedListId!)
                                    : null,
                                onTapWithImageIndex: (imageIndex) {
                                  final baseUrl =
                                      UrlService.generateNavigationUrl(
                                        _selectedSpot!.id!,
                                        countryCode: _selectedSpot!.countryCode,
                                        city: _selectedSpot!.city,
                                      );
                                  final navigationUrl = imageIndex > 0
                                      ? '$baseUrl?imageIndex=$imageIndex'
                                      : baseUrl;
                                  context.push(navigationUrl);
                                },
                                onViewDetails: () {
                                  final baseUrl =
                                      UrlService.generateNavigationUrl(
                                        _selectedSpot!.id!,
                                        countryCode: _selectedSpot!.countryCode,
                                        city: _selectedSpot!.city,
                                      );
                                  // For onViewDetails, we don't have access to image index, so just use base URL
                                  context.push(baseUrl);
                                },
                                onClose: () {
                                  setState(() {
                                    _selectedSpot = null;
                                    _markers = _rebuildMarkers();
                                  });
                                },
                              ),
                            ),
                    ),

                  // Event Detail Card (when event marker is selected)
                  if (_selectedEventPin != null && !_isBottomSheetOpen)
                    Positioned(
                      left: 16,
                      right: MediaQuery.of(context).size.width >= 600
                          ? null
                          : 16,
                      bottom: 16,
                      child: MediaQuery.of(context).size.width >= 600
                          ? _buildEventOverlayCard(maxWidth: 400)
                          : Center(
                              child: _buildEventOverlayCard(
                                maxWidth: double.infinity,
                              ),
                            ),
                    ),

                  // Spot List Preview Card (when chip is clicked)
                  if (_showListPreview &&
                      _selectedList != null &&
                      !_isBottomSheetOpen &&
                      _selectedSpot == null &&
                      _selectedEventPin == null)
                    Positioned(
                      left: 16,
                      right: MediaQuery.of(context).size.width >= 600
                          ? null
                          : 16,
                      bottom: 16,
                      child: MediaQuery.of(context).size.width >= 600
                          ? _buildSpotListPreviewCard(maxWidth: 400)
                          : Center(
                              child: _buildSpotListPreviewCard(
                                maxWidth: double.infinity,
                              ),
                            ),
                    ),

                  // Add actions (when long press is detected)
                  if (_longPressedLocation != null &&
                      _selectedSpot == null &&
                      _selectedEventPin == null &&
                      !_showListPreview &&
                      !_showFiltersDialog)
                    Stack(
                      children: [
                        // Transparent overlay to dismiss on tap outside
                        Positioned.fill(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _longPressedLocation = null;
                                _longPressHandled = false;
                                // Rebuild markers to remove the long-pressed location marker
                                _markers = _rebuildMarkers();
                              });
                            },
                            child: Container(color: Colors.transparent),
                          ),
                        ),
                        // The popup card
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          child: PointerInterceptor(
                            child: Center(
                              child: GestureDetector(
                                onTap: () {
                                  // Prevent tap from propagating to the overlay
                                },
                                child: Card(
                                  elevation: 8,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Add at this location',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            TextButton(
                                              onPressed: () {
                                                setState(() {
                                                  _longPressedLocation = null;
                                                  _longPressHandled = false;
                                                  // Rebuild markers to remove the long-pressed location marker
                                                  _markers = _rebuildMarkers();
                                                });
                                              },
                                              child: Text(
                                                AppLocalizations.of(context)!
                                                    .profileCancel,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            ElevatedButton.icon(
                                              onPressed: () {
                                                final location =
                                                    _longPressedLocation!;
                                                final addSpotUri = Uri(
                                                  path: '/spots/add',
                                                  queryParameters: {
                                                    'lat': location.latitude
                                                        .toString(),
                                                    'lng': location.longitude
                                                        .toString(),
                                                  },
                                                );
                                                final authService =
                                                    Provider.of<AuthService>(
                                                      context,
                                                      listen: false,
                                                    );

                                                setState(() {
                                                  _longPressedLocation = null;
                                                  _longPressHandled = false;
                                                  // Rebuild markers to remove the long-pressed location marker
                                                  _markers = _rebuildMarkers();
                                                });

                                                // Require profile loaded before navigating to add forms.
                                                if (!authService
                                                    .isAuthenticated) {
                                                  context.go(
                                                    '/login?redirectTo=${Uri.encodeComponent(addSpotUri.toString())}',
                                                  );
                                                } else if (!authService
                                                    .isProfileReady) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        AppLocalizations.of(
                                                          context,
                                                        )!.exploreLoadingProfile,
                                                      ),
                                                    ),
                                                  );
                                                } else {
                                                  context.go(
                                                    addSpotUri.toString(),
                                                  );
                                                }
                                              },
                                              icon: const ReliableIcon(
                                                icon: Icons.add_location,
                                              ),
                                              label: Text('Add spot'),
                                            ),
                                            const SizedBox(width: 8),
                                            ElevatedButton.icon(
                                              onPressed: () {
                                                final location =
                                                    _longPressedLocation!;
                                                final addEventUri = Uri(
                                                  path: '/events/add',
                                                  queryParameters: {
                                                    'lat': location.latitude
                                                        .toString(),
                                                    'lng': location.longitude
                                                        .toString(),
                                                  },
                                                );
                                                final authService =
                                                    Provider.of<AuthService>(
                                                      context,
                                                      listen: false,
                                                    );

                                                setState(() {
                                                  _longPressedLocation = null;
                                                  _longPressHandled = false;
                                                  _markers = _rebuildMarkers();
                                                });

                                                if (!authService
                                                    .isAuthenticated) {
                                                  context.go(
                                                    '/login?redirectTo=${Uri.encodeComponent(addEventUri.toString())}',
                                                  );
                                                } else if (!authService
                                                    .isProfileReady) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        AppLocalizations.of(
                                                          context,
                                                        )!.exploreLoadingProfile,
                                                      ),
                                                    ),
                                                  );
                                                } else {
                                                  context.go(
                                                    addEventUri.toString(),
                                                  );
                                                }
                                              },
                                              icon: const ReliableIcon(
                                                icon: Icons.event_available,
                                              ),
                                              label: const Text('Add event'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                  // Bottom Sheet with Spots List - hide when map card, list preview, or add spot button is visible
                  if (_selectedSpot == null &&
                      _selectedEventPin == null &&
                      !_showListPreview &&
                      _longPressedLocation == null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: AnimatedBuilder(
                        animation: _bottomSheetAnimation,
                        // Keep sheet contents out of the per-tick rebuild. Rebuilding
                        // SVG flags/images every animation frame races Skwasm path
                        // disposal (RuntimeError: null function / path_dispose).
                        builder: (context, child) {
                          return SizedBox(
                            height: _bottomSheetHeight(
                              MediaQuery.sizeOf(context).height,
                              _bottomSheetAnimation.value,
                            ),
                            child: child,
                          );
                        },
                        child: PointerInterceptor(
                          child: GestureDetector(
                            onTap: _isBottomSheetOpen
                                ? null
                                : _toggleBottomSheet, // Only clickable when collapsed
                            onPanStart:
                                _handleDragStart, // Always enable drag gestures
                            onPanUpdate: _handleDragUpdate,
                            onPanEnd: _handleDragEnd,
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1200,
                                ),
                                child: Container(
                                  clipBehavior: Clip.hardEdge,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .surface,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, -2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          16,
                                          16,
                                          8,
                                        ),
                                        child: ValueListenableBuilder<String>(
                                          valueListenable: _exploreListMode,
                                          builder: (context, exploreListMode, _) {
                                            final l10n = AppLocalizations.of(
                                              context,
                                            )!;
                                            return ExploreBottomSheetHeader(
                                              mode: exploreListMode,
                                              spotsLabel: _hasLoadedMapData
                                                  ? l10n.exploreSpotCountShort(
                                                      _exploreSpotCountForHeader(),
                                                    )
                                                  : l10n.exploreSpotsLoadingLabel,
                                              communityLabel: _hasLoadedMapData
                                                  ? l10n.exploreCommunityCountShort(
                                                      _exploreCommunityCountForHeader(),
                                                    )
                                                  : l10n.exploreCommunityLoadingLabel,
                                              spotsLoading:
                                                  _isLoadingSpotsForView ||
                                                  !_hasLoadedMapData,
                                              communityLoading:
                                                  _isLoadingCommunityForView ||
                                                  !_hasLoadedMapData,
                                              spotsDetailSuffix:
                                                  _exploreSpotsSegmentSuffix(
                                                    l10n,
                                                  ),
                                              isSheetOpen: _isBottomSheetOpen,
                                              onModeChanged: (mode) {
                                                _exploreListMode.value =
                                                    mode ==
                                                        ExploreBottomSheetHeader
                                                            .modeCommunity
                                                    ? ExploreBottomSheetHeader
                                                          .modeCommunity
                                                    : ExploreBottomSheetHeader
                                                          .modeSpots;
                                              },
                                              onToggleSheet: _toggleBottomSheet,
                                            );
                                          },
                                        ),
                                      ),

                                      if (_isBottomSheetOpen)
                                        Expanded(
                                          child: RepaintBoundary(
                                            child: ValueListenableBuilder<String>(
                                              valueListenable: _exploreListMode,
                                              builder: (context, exploreListMode, _) {
                                                if (exploreListMode ==
                                                    ExploreBottomSheetHeader
                                                        .modeCommunity) {
                                                  return _buildExploreCommunityBody(
                                                    context,
                                                  );
                                                }
                                                return _visibleSpots.isEmpty
                                                    ? _buildExploreSpotsEmptyState()
                                                    : _buildSpotsList();
                                              },
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Spot List Chip - Shows when spots are highlighted from a list
                  if (_selectedListName != null &&
                      _highlightedSpotIds.isNotEmpty)
                    Builder(
                      builder: (context) {
                        final screenWidth = MediaQuery.of(context).size.width;
                        final rightPosition = screenWidth > 1200
                            ? (screenWidth - 1200) / 2 + 16
                            : 16.0;
                        return Positioned(
                          top: MediaQuery.of(context).padding.top + 16 + 64 + 8, // Below search bar (16 top padding + 16 margin + ~64 search bar height + 8 spacing)
                          right: rightPosition,
                          child: PointerInterceptor(
                            child: InkWell(
                              onTap: _selectedList != null
                                  ? () async {
                                      // Show spot list preview card
                                      // Collapse bottom sheet if open
                                      if (_isBottomSheetOpen) {
                                        _toggleBottomSheet();
                                      }
                                      setState(() {
                                        _showListPreview = true;
                                        // Close spot detail if open
                                        _selectedSpot = null;
                                      });
                                      // Fit map to show all spots in the list
                                      if (_selectedList != null &&
                                          _selectedList!
                                              .effectiveSpotIds
                                              .isNotEmpty) {
                                        await _fitMapToSpotList(
                                          _selectedList!.effectiveSpotIds,
                                        );
                                      }
                                    }
                                  : null,
                              borderRadius: BorderRadius.circular(16),
                              child: Chip(
                                label: Text(_selectedListName!),
                                avatar: Icon(Icons.list, size: 18),
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .surface,
                                elevation: 2,
                                onDeleted: () {
                                  _clearSpotListSelection();
                                  // Clear from SearchStateService
                                  final searchState =
                                      Provider.of<SearchStateService>(
                                        context,
                                        listen: false,
                                      );
                                  searchState.setSelectedListId(null);
                                },
                                deleteIcon: Icon(Icons.close, size: 18),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                  // Reset Orientation Button - only on native apps, where the
                  // map can be turned and tilted
                  if (!kIsWeb &&
                      !_isBottomSheetOpen &&
                      _selectedSpot == null &&
                      _selectedEventPin == null &&
                      !_showListPreview)
                    Builder(
                      builder: (context) {
                        final screenWidth = MediaQuery.of(context).size.width;
                        final rightPosition = screenWidth > 1200
                            ? (screenWidth - 1200) / 2 + 16
                            : 16.0;
                        // Above the refresh button, or on short screens left
                        // of the map/satellite button
                        final twoColumns = useTwoMapButtonColumns(context);
                        return Positioned(
                          right:
                              rightPosition +
                              (twoColumns ? mapButtonColumnOffset : 0),
                          bottom:
                              _collapsedBottomSheetHeight(
                                MediaQuery.sizeOf(context).height,
                              ) +
                              (twoColumns ? 80 : 208),
                          child: MapOrientationResetFab(
                            camera: _cameraPosition,
                            onReset: (update) =>
                                _mapController?.animateCamera(update),
                            heroTag: 'resetOrientationFab',
                          ),
                        );
                      },
                    ),

                  // Refresh Spots Button - Floating Action Button
                  if (!_isBottomSheetOpen &&
                      _selectedSpot == null &&
                      _selectedEventPin == null &&
                      !_showListPreview)
                    Builder(
                      builder: (context) {
                        final screenWidth = MediaQuery.of(context).size.width;
                        final rightPosition = screenWidth > 1200
                            ? (screenWidth - 1200) / 2 + 16
                            : 16.0;
                        // Above the map/satellite button, or on short screens
                        // left of the location button
                        final twoColumns = useTwoMapButtonColumns(context);
                        return Positioned(
                          right:
                              rightPosition +
                              (twoColumns ? mapButtonColumnOffset : 0),
                          bottom:
                              _collapsedBottomSheetHeight(
                                MediaQuery.sizeOf(context).height,
                              ) +
                              (twoColumns ? 16 : 144),
                          child: PointerInterceptor(
                            child: FloatingActionButton(
                              onPressed: _isLoadingMapData
                                  ? null
                                  : () {
                                      _loadMapDataForCurrentView();
                                    },
                              heroTag: 'refreshSpotsFab',
                              mini: true,
                              tooltip: AppLocalizations.of(context)!
                                  .exploreRefreshMapTooltip,
                              child: _isLoadingMapData
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : const ReliableIcon(icon: Icons.refresh),
                            ),
                          ),
                        );
                      },
                    ),

                  // Map Type Toggle Button - Floating Action Button
                  if (!_isBottomSheetOpen &&
                      _selectedSpot == null &&
                      _selectedEventPin == null &&
                      !_showListPreview)
                    Builder(
                      builder: (context) {
                        final screenWidth = MediaQuery.of(context).size.width;
                        final rightPosition = screenWidth > 1200
                            ? (screenWidth - 1200) / 2 + 16
                            : 16.0;
                        return Positioned(
                          right: rightPosition,
                          bottom:
                              _collapsedBottomSheetHeight(
                                MediaQuery.sizeOf(context).height,
                              ) +
                              80, // Position above location button
                          child: PointerInterceptor(
                            child: FloatingActionButton(
                              onPressed: () {
                                setState(() {
                                  _isSatelliteView = !_isSatelliteView;
                                });
                                final searchState =
                                    Provider.of<SearchStateService>(
                                      context,
                                      listen: false,
                                    );
                                searchState.setSatellite(_isSatelliteView);
                              },
                              heroTag: 'mapTypeToggleFab',
                              mini: true,
                              tooltip: _isSatelliteView
                                  ? AppLocalizations.of(context)!
                                        .exploreSwitchToMap
                                  : AppLocalizations.of(context)!
                                        .exploreSwitchToSatellite,
                              child: ReliableIcon(
                                icon: _isSatelliteView
                                    ? Icons.map
                                    : Icons.terrain,
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                  // Location Button - Floating Action Button (only show when bottom sheet is collapsed and no map card open)
                  if (!_isBottomSheetOpen &&
                      _selectedSpot == null &&
                      _selectedEventPin == null &&
                      !_showListPreview)
                    Builder(
                      builder: (context) {
                        final screenWidth = MediaQuery.of(context).size.width;
                        final rightPosition = screenWidth > 1200
                            ? (screenWidth - 1200) / 2 + 16
                            : 16.0;
                        return Positioned(
                          right: rightPosition,
                          bottom:
                              _collapsedBottomSheetHeight(
                                MediaQuery.sizeOf(context).height,
                              ) +
                              16, // Position above bottom sheet
                          child: PointerInterceptor(
                            child: FloatingActionButton(
                              onPressed: _getCurrentLocation,
                              heroTag: 'currentLocationFab',
                              mini: true,
                              tooltip: _isLocationPermissionDenied
                                  ? AppLocalizations.of(context)!
                                        .exploreLocationPermissionDenied
                                  : AppLocalizations.of(context)!
                                        .exploreCenterOnMyLocation,
                              child: _isGettingLocation
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : Icon(
                                      _isLocationPermissionDenied
                                          ? Icons.location_disabled
                                          : Icons.my_location,
                                    ),
                            ),
                          ),
                        );
                      },
                    ),

                  // Top Search Bar
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: PointerInterceptor(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Keeps the filter button clear of iPhone
                                // Duo's status pill.
                                AvoidReservedRegions(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .surface,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.1,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: CallbackShortcuts(
                                      bindings: {
                                        const SingleActivator(
                                          LogicalKeyboardKey.arrowDown,
                                        ): _autocompleteSession.highlightNext,
                                        const SingleActivator(
                                          LogicalKeyboardKey.arrowUp,
                                        ): _autocompleteSession
                                            .highlightPrevious,
                                        const SingleActivator(
                                          LogicalKeyboardKey.escape,
                                        ): _searchFocusNode.unfocus,
                                      },
                                      child: TextField(
                                        controller: _searchController,
                                        focusNode: _searchFocusNode,
                                        decoration: InputDecoration(
                                          hintText: AppLocalizations.of(
                                            context,
                                          )!.exploreSearchHint,
                                          prefixIcon: const Padding(
                                            padding: EdgeInsets.only(left: 6),
                                            child: Icon(Icons.search),
                                          ),
                                          suffixIcon: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (_isSearchingLocation ||
                                                  _isResolvingInitialLocation)
                                                Padding(
                                                  padding: const EdgeInsets.all(
                                                    12,
                                                  ),
                                                  child: SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                            Color
                                                          >(
                                                            Theme.of(context)
                                                                .colorScheme
                                                                .primary,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              if (!_isSearchingLocation &&
                                                  !_isResolvingInitialLocation &&
                                                  _searchController
                                                      .text
                                                      .isNotEmpty)
                                                IconButton(
                                                  icon: const Icon(Icons.clear),
                                                  tooltip: AppLocalizations.of(
                                                    context,
                                                  )!.exploreClearSearchTooltip,
                                                  onPressed: () {
                                                    _searchController.clear();
                                                    _autocompleteSession
                                                        .clear();
                                                    setState(
                                                      () => _searchQuery = '',
                                                    );
                                                  },
                                                ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 6,
                                                ),
                                                child: Stack(
                                                  children: [
                                                    IconButton(
                                                      icon: ReliableIcon(
                                                        icon: Icons.filter_list,
                                                        color:
                                                            _showFiltersDialog
                                                            ? Theme.of(context)
                                                                  .colorScheme
                                                                  .primary
                                                            : null,
                                                      ),
                                                      tooltip: AppLocalizations.of(
                                                        context,
                                                      )!.exploreFiltersTooltip,
                                                      onPressed: () =>
                                                          _toggleFiltersDialog(),
                                                    ),
                                                    if (_hasActiveFilters())
                                                      Positioned(
                                                        right: 8,
                                                        top: 8,
                                                        child: Container(
                                                          width: 8,
                                                          height: 8,
                                                          decoration: BoxDecoration(
                                                            color:
                                                                Theme.of(
                                                                      context,
                                                                    )
                                                                    .colorScheme
                                                                    .primary,
                                                            shape:
                                                                BoxShape.circle,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: BorderSide.none,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 12,
                                              ),
                                        ),
                                        onSubmitted: (_) {
                                          final selected = _autocompleteSession
                                              .highlightedOption;
                                          if (selected != null) {
                                            _selectAutocompleteOption(selected);
                                          } else {
                                            _searchAndNavigateToLocation();
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                if (!_showFiltersDialog &&
                                    _searchFocusNode.hasFocus &&
                                    _autocompleteSession.showOverlay)
                                  _AutocompleteOverlayContent(
                                    optionsList: _autocompleteSession.options,
                                    currentSelection:
                                        _autocompleteSession.options.isEmpty
                                        ? null
                                        : _autocompleteSession.highlightIndex,
                                    isLoading: _autocompleteSession.isLoading,
                                    onSelected: _selectAutocompleteOption,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          // Filters Dialog
          if (_showFiltersDialog) _buildFiltersDialog(),
        ],
      ),
    );
  }

  Widget _buildFiltersDialog() {
    final l10n = AppLocalizations.of(context)!;
    final canClearFilters = _hasActiveFilters();
    return GestureDetector(
      onTap: _closeFiltersDialog,
      child: PointerInterceptor(
        // Intercept pointer events on the full-screen barrier area
        child: Container(
          color: Colors.black.withValues(
            alpha: 0.5,
          ), // Semi-transparent background
          // Keep the dialog below the status bar (and iPhone Duo's pill).
          child: SafeArea(
            child: Center(
              child: PointerInterceptor(
                child: GestureDetector(
                  onTap: () {
                    // Prevent dialog from closing when tapping inside
                  },
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 1200),
                    child: Container(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.8,
                        maxWidth: MediaQuery.of(context).size.width * 0.9,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: AvoidReservedRegions(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.exploreFiltersDialogTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                  IconButton(
                                    onPressed: _closeFiltersDialog,
                                    icon: const Icon(Icons.close),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Flexible(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: _buildFilters(),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: CustomButton(
                                    text: l10n.exploreClearFilters,
                                    width: double.infinity,
                                    height: 44,
                                    isOutlined: true,
                                    onPressed: canClearFilters
                                        ? () async {
                                            final searchState =
                                                Provider.of<SearchStateService>(
                                                  context,
                                                  listen: false,
                                                );
                                            await searchState.clearAllFilters();
                                          }
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: CustomButton(
                                    text: _exploreFiltersDoneLabel(l10n),
                                    width: double.infinity,
                                    height: 44,
                                    onPressed: _closeFiltersDialog,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
