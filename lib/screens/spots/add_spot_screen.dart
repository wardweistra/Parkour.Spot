import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import 'dart:typed_data';
import 'dart:math';

import '../../models/spot.dart';
import '../../models/spot_draft.dart';
import '../../services/spot_service.dart';
import '../../services/auth_service.dart';
import '../../services/draft_service.dart';
import '../../services/geocoding_service.dart';
import '../../services/search_state_service.dart';
import '../../services/url_service.dart';
import '../../utils/add_spot_gps_fix_guard.dart';
import '../../utils/draft_form_mixin.dart';
import '../../utils/location_permission_utils.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/draft_links.dart';
import '../../widgets/form_submit_bar.dart';
import '../../widgets/spot_form/location_section.dart';
import '../../widgets/spot_form/image_section.dart';
import '../../widgets/spot_form/attributes_section.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../widgets/explore_entity_picker/explore_entity_picker_config.dart';
import '../../widgets/explore_entity_picker/explore_entity_picker_screen.dart';

import 'package:go_router/go_router.dart';

import '../../utils/map_recentering_mixin.dart';
import '../../utils/image_preparation.dart';
import '../../utils/image_picker_utils.dart';
import '../../utils/ui_yield.dart';
import '../../config/app_config.dart';
import '../../l10n/app_localizations.dart';

class AddSpotScreen extends StatefulWidget {
  final LatLng? initialLocation;

  /// Opens this saved draft instead of an empty form.
  final String? draftId;

  const AddSpotScreen({super.key, this.initialLocation, this.draftId});

  @override
  State<AddSpotScreen> createState() => _AddSpotScreenState();
}

class _AddSpotScreenState extends State<AddSpotScreen>
    with MapRecenteringMixin, DraftFormMixin<AddSpotScreen, SpotDraft> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<PreparedImage?> _selectedImages = [];
  Position? _currentPosition;
  LatLng? _pickedLocation;

  /// Whether [_pickedLocation] is only there to show a map: nobody chose it and
  /// it is not where the user is.
  bool _isPlaceholderLocation = false;

  /// A draft saved without a location must get one: the placeholder would go
  /// unnoticed.
  bool _needsLocationChoice = false;
  String? _currentAddress;
  String? _currentCity;
  String? _currentCountryCode;
  bool _isLoading = false;
  bool _isPreparingImages = false;
  bool _isUploadingImages = false;
  String? _imageProcessingMessage;
  bool _isGettingLocation = false;
  bool _isGeocoding = false;
  bool _isSatelliteView = false;
  bool _isLocationPermissionDenied = false;
  final _gpsFix = AddSpotGpsFixGuard();
  int _geocodeGeneration = 0;
  SearchStateService? _searchStateServiceRef;

  // Spot attributes
  String? _selectedAccess;
  final Set<String> _selectedFeatures = <String>{};
  final Map<String, String> _selectedFacilities = <String, String>{};
  final Set<String> _selectedGoodFor = <String>{};

  @override
  void initState() {
    super.initState();

    if (widget.draftId != null) {
      // The draft brings its own location.
    } else if (widget.initialLocation != null) {
      _gpsFix.markExplicit();
      setState(() {
        _pickedLocation = widget.initialLocation;
      });
      // Geocode the initial location
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _geocodeLocation(
          widget.initialLocation!.latitude,
          widget.initialLocation!.longitude,
        );
      });
    } else {
      // Set default location so map is always visible, even if permission is denied
      setState(_showPlaceholderLocation);
      // Geocode the default location
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _geocodeLocation(
          AppConfig.defaultMapCenterLat,
          AppConfig.defaultMapCenterLng,
        );
      });
      // Try to get current location, but don't block if permission is denied
      _getCurrentLocation();
    }
    initDraftForm(widget.draftId);

    // Initialize satellite view from SearchStateService
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchStateServiceRef = Provider.of<SearchStateService>(
        context,
        listen: false,
      );
      _searchStateServiceRef!.addListener(_onSearchStateChanged);
      setState(() {
        _isSatelliteView = _searchStateServiceRef!.isSatellite;
      });
    });

    _nameController.addListener(_onFormFieldChanged);
    _descriptionController.addListener(_onFormFieldChanged);
  }

  void _showPlaceholderLocation() {
    _pickedLocation = const LatLng(
      AppConfig.defaultMapCenterLat,
      AppConfig.defaultMapCenterLng,
    );
    _isPlaceholderLocation = true;
  }

  /// Where the spot is: a chosen pin or the user's position.
  LatLng? get _spotLocation =>
      _isPlaceholderLocation ? null : _mapTargetLocation;

  @override
  String get draftFormPath => '/spots/add';

  @override
  bool get hasLocationToSave => _spotLocation != null;

  @override
  List<PreparedImage> get draftImages =>
      _selectedImages.whereType<PreparedImage>().toList();

  // As in firestore.rules.
  @override
  int get maxDraftImages => 50;

  @override
  bool get isDraftFormLocked => _isLoading;

  @override
  bool get isPreparingDraftImages => _isPreparingImages;

  // The user's own position is filled in by the form.
  @override
  List<Object?> draftFormContents() => [
    _nameController.text.trim(),
    _descriptionController.text.trim(),
    if (_gpsFix.hasExplicitLocation) _spotLocation,
    _selectedAccess,
    'features',
    ..._selectedFeatures.toList()..sort(),
    'good for',
    ..._selectedGoodFor.toList()..sort(),
    'facilities',
    for (final key in _selectedFacilities.keys.toList()..sort())
      if (_selectedFacilities[key] != 'unknown')
        '$key: ${_selectedFacilities[key]}',
    'photos',
    ..._selectedImages,
  ];

  @override
  SpotDraft buildDraft(String id) {
    final location = _spotLocation;
    return SpotDraft(
      id: id,
      name: _nameController.text,
      description: _descriptionController.text,
      latitude: location?.latitude,
      longitude: location?.longitude,
      address: location == null ? null : _currentAddress,
      city: location == null ? null : _currentCity,
      countryCode: location == null ? null : _currentCountryCode,
      spotAccess: _selectedAccess,
      spotFeatures: _selectedFeatures.toList(),
      spotFacilities: {..._selectedFacilities},
      goodFor: _selectedGoodFor.toList(),
    );
  }

  @override
  Future<VoidCallback> prepareLoadedDraft(
    SpotDraft draft,
    List<PreparedImage> images,
  ) async => () {
    _nameController.text = draft.name ?? '';
    _descriptionController.text = draft.description ?? '';
    if (draft.hasLocation) {
      _gpsFix.markExplicit();
      _pickedLocation = LatLng(draft.latitude!, draft.longitude!);
      _isPlaceholderLocation = false;
    } else {
      _showPlaceholderLocation();
    }
    _needsLocationChoice = !draft.hasLocation;
    _currentAddress = draft.address;
    _currentCity = draft.city;
    _currentCountryCode = draft.countryCode;
    _selectedAccess = draft.spotAccess;
    _selectedFeatures
      ..clear()
      ..addAll(draft.spotFeatures);
    _selectedFacilities
      ..clear()
      ..addAll(draft.spotFacilities);
    _selectedGoodFor
      ..clear()
      ..addAll(draft.goodFor);
    _selectedImages
      ..clear()
      ..addAll(images);
  };

  @override
  void onDraftShown(SpotDraft draft) {
    // Saved before the address was known, or added through the API.
    if (draft.hasLocation && draft.countryCode == null) {
      _geocodeLocation(draft.latitude!, draft.longitude!);
    }
  }

  void _onFormFieldChanged() {
    if (mounted) setState(() {});
  }

  void _onSearchStateChanged() {
    if (!mounted) return;
    final searchState = _searchStateServiceRef;
    if (searchState == null) return;

    setState(() {
      _isSatelliteView = searchState.isSatellite;
    });
  }

  LatLng? get _mapTargetLocation {
    if (_pickedLocation != null) return _pickedLocation;
    if (_currentPosition != null) {
      return LatLng(_currentPosition!.latitude, _currentPosition!.longitude);
    }
    return null;
  }

  @override
  void onMapControllerReady() {
    final target = _mapTargetLocation;
    if (target != null) {
      // Apply whatever location we have once the controller exists. The
      // automatic GPS request often completes before onMapCreated; without
      // this, animateCamera was a no-op and the preview stayed on the default.
      centerMapOnLocation(target);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Center map on location after the map controller is created
    final target = _mapTargetLocation;
    if (target != null) {
      centerMapAfterBuild(target);
    }
  }

  @override
  void didUpdateWidget(covariant AddSpotScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newLocation = widget.initialLocation;
    final oldLocation = oldWidget.initialLocation;
    if (newLocation == null) return;

    final locationChanged =
        oldLocation == null ||
        oldLocation.latitude != newLocation.latitude ||
        oldLocation.longitude != newLocation.longitude;
    if (!locationChanged) return;

    _gpsFix.markExplicit();
    setState(() {
      _pickedLocation = newLocation;
      _isPlaceholderLocation = false;
      // Ensure map centers on the explicit location and not stale device location.
      _currentPosition = null;
      _isGettingLocation = false;
    });
    centerMapOnLocationWithDelay(newLocation);
    _geocodeLocation(newLocation.latitude, newLocation.longitude);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _searchStateServiceRef?.removeListener(_onSearchStateChanged);
    super.dispose();
  }

  Future<void> _getCurrentLocation({bool requestedByUser = false}) async {
    final requestGeneration = _gpsFix.beginRequest();
    setState(() {
      _isGettingLocation = true;
    });

    // Check permission status
    final permission = await LocationPermissionUtils.checkAndRequestPermission(
      context: context,
      showErrorMessages: requestedByUser || !_gpsFix.hasExplicitLocation,
    );

    final isPermissionGranted = LocationPermissionUtils.isPermissionGranted(
      permission,
    );

    if (mounted) {
      setState(() {
        _isLocationPermissionDenied = !isPermissionGranted;
      });
    }

    if (!isPermissionGranted) {
      if (mounted && _gpsFix.ownsInFlightRequest(requestGeneration)) {
        // If permission denied, ensure we still have a default location for the map
        if (_pickedLocation == null && _currentPosition == null) {
          setState(_showPlaceholderLocation);
          // Geocode the default location
          _geocodeLocation(
            AppConfig.defaultMapCenterLat,
            AppConfig.defaultMapCenterLng,
          );
        }
        setState(() {
          _isGettingLocation = false;
        });
      }
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;
      // Skip a late automatic fix if the user already set the pin themselves.
      if (!_gpsFix.shouldApplyResult(
        requestGeneration: requestGeneration,
        requestedByUser: requestedByUser,
      )) {
        return;
      }

      setState(() {
        _currentPosition = position;
        // Clear picked location so map shows current location instead
        _pickedLocation = null;
        _isPlaceholderLocation = false;
        _isLocationPermissionDenied = false;
      });
      _gpsFix.recordApplied(requestedByUser: requestedByUser);
      // Center the map on the new current location with a small delay to ensure controller is ready
      centerMapOnLocationWithDelay(
        LatLng(position.latitude, position.longitude),
      );
      // Geocode the coordinates to get address
      _geocodeCurrentLocation();
    } catch (e) {
      if (mounted &&
          _gpsFix.shouldApplyResult(
            requestGeneration: requestGeneration,
            requestedByUser: requestedByUser,
          )) {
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
      if (mounted && _gpsFix.ownsInFlightRequest(requestGeneration)) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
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
      final item = _selectedImages.removeAt(oldIndex);
      _selectedImages.insert(newIndex, item);
    });
  }

  Future<void> _pickLocationOnMap() async {
    final result = await ExploreEntityPickerScreen.show(
      context,
      config: ExploreEntityPickerConfig(
        mode: ExploreEntityPickerMode.locationOnly,
        initialLocation:
            _pickedLocation ??
            (_currentPosition != null
                ? LatLng(
                    _currentPosition!.latitude,
                    _currentPosition!.longitude,
                  )
                : null),
        usageTip: LocationPickerUsageTip.addSpot,
      ),
    );

    final picked = result?.location;
    if (picked != null) {
      _gpsFix.markExplicit();
      setState(() {
        _pickedLocation = picked;
        _isPlaceholderLocation = false;
        // Clear current position so map shows picked location instead
        _currentPosition = null;
        _isGettingLocation = false;
      });
      // Center the map on the new picked location with a small delay to ensure controller is ready
      centerMapOnLocationWithDelay(picked);
      // Geocode the new coordinates to get address
      _geocodeLocation(picked.latitude, picked.longitude);
    }
  }

  Future<void> _geocodeCurrentLocation() async {
    if (_currentPosition == null) return;
    await _geocodeLocation(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );
  }

  Future<void> _geocodeLocation(double latitude, double longitude) async {
    final generation = ++_geocodeGeneration;
    try {
      setState(() {
        _isGeocoding = true;
      });

      final geocodingService = Provider.of<GeocodingService>(
        context,
        listen: false,
      );
      final result = await geocodingService.geocodeCoordinatesDetails(
        latitude,
        longitude,
      );

      if (!mounted || generation != _geocodeGeneration) return;
      setState(() {
        _currentAddress = result['address'];
        _currentCity = result['city'];
        _currentCountryCode = result['countryCode'];
      });
    } catch (e) {
      debugPrint('Error geocoding location: $e');
    } finally {
      if (mounted && generation == _geocodeGeneration) {
        setState(() {
          _isGeocoding = false;
        });
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    if (_isPreparingImages || _isUploadingImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.publicProfileProcessingImage)),
      );
      return;
    }

    // Check if at least one photo is uploaded
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.addSpotNeedPhoto),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_currentPosition == null && _pickedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.addSpotNeedLocation),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _isUploadingImages = true;
      _imageProcessingMessage = l10n.publicProfileUploading;
    });
    await yieldToUi();
    if (!mounted) return;

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final spotService = Provider.of<SpotService>(context, listen: false);
      final draftService = context.read<DraftService>();

      if (!authService.isAuthenticated) {
        throw Exception('User not authenticated');
      }

      // Create spot - resolve createdByName (prefer profile displayName, then Auth displayName, then email)
      final displayName =
          authService.userProfile?.displayName ??
          authService.currentUser?.displayName;
      final email = authService.currentUser?.email;
      final uid = authService.currentUser?.uid;
      final createdByName = displayName ?? email ?? uid ?? '';
      final spot = Spot(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        latitude: _pickedLocation?.latitude ?? _currentPosition!.latitude,
        longitude: _pickedLocation?.longitude ?? _currentPosition!.longitude,
        address: _currentAddress,
        city: _currentCity,
        countryCode: _currentCountryCode,
        createdBy: authService.currentUser?.uid,
        createdByName: createdByName,
        averageRating: 0.0,
        ratingCount: 0,
        wilsonLowerBound: 0.0,
        ranking: Random().nextDouble(),
        spotAccess: _selectedAccess,
        spotFeatures: _selectedFeatures.isNotEmpty
            ? _selectedFeatures.toList()
            : null,
        spotFacilities: _selectedFacilities.isNotEmpty
            ? _selectedFacilities
            : null,
        goodFor: _selectedGoodFor.isNotEmpty ? _selectedGoodFor.toList() : null,
        duplicateOf: null, // New spot, not a duplicate
        hidden: false, // New spot, not hidden
      );

      final preparedPhotos = _selectedImages.whereType<PreparedImage>().toList(
        growable: false,
      );
      final spotId = await spotService.createSpot(
        spot,
        imageFiles: null,
        preparedPhotos: preparedPhotos,
        onUploadProgress: (current, total) {
          if (!mounted) return;
          setState(() {
            _imageProcessingMessage =
                '${l10n.publicProfileUploading} ${imagePickProgressLabel(current, total)}';
          });
        },
      );

      if (spotId != null && uid != null) {
        await deleteSubmittedDraft(draftService, uid);
      }

      if (spotId != null && mounted) {
        // Clear form
        _nameController.clear();
        _descriptionController.clear();
        setState(() {
          _selectedImages.clear();
          _selectedAccess = null;
          _selectedFeatures.clear();
          _selectedFacilities.clear();
          _selectedGoodFor.clear();
        });

        // Navigate to the newly created spot detail page
        if (context.mounted) {
          // Use locale and city-based URL format
          final navigationUrl = UrlService.generateNavigationUrl(
            spotId,
            countryCode: _currentCountryCode,
            city: _currentCity,
          );
          // Use go so back from the new spot doesn't return to the add form
          context.go(navigationUrl);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.addSpotCreateError('$e'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isUploadingImages = false;
          _imageProcessingMessage = null;
        });
      }
    }
  }

  List<Uint8List?> get _selectedImageBytes =>
      _selectedImages.map((image) => image?.bytes).toList();

  bool get _hasName => _nameController.text.trim().isNotEmpty;

  bool get _hasUsableLocation =>
      _mapTargetLocation != null &&
      !(_needsLocationChoice && _isPlaceholderLocation);

  bool get _canSubmit =>
      !_isLoading &&
      !_isPreparingImages &&
      !_isUploadingImages &&
      !isSavingDraft &&
      _hasUsableLocation &&
      _selectedImages.isNotEmpty &&
      _hasName;

  String? _submitBlockReason(AppLocalizations l10n) {
    if (_isLoading || isSavingDraft) return null;
    if (_isPreparingImages) {
      return l10n.publicProfileProcessingImage;
    }
    if (!_hasUsableLocation) {
      return l10n.addSpotNeedLocation;
    }
    if (_selectedImages.isEmpty) {
      return l10n.addSpotNeedPhoto;
    }
    if (!_hasName) return l10n.addSpotNameRequired;
    return null;
  }

  String _submitLoadingText(AppLocalizations l10n) {
    return _imageProcessingMessage ?? l10n.addSpotCreating;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final submitBlockReason = _submitBlockReason(l10n);
    final loadState = buildDraftLoadState(l10n);
    if (loadState != null) return loadState;

    return buildDraftFormPage(
      title: widget.draftId == null
          ? l10n.exploreAddSpotTitle
          : l10n.draftEditTitle,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Location Section
            SpotLocationSection(
              currentLocation: _pickedLocation != null
                  ? LatLng(
                      _pickedLocation!.latitude,
                      _pickedLocation!.longitude,
                    )
                  : (_currentPosition != null
                        ? LatLng(
                            _currentPosition!.latitude,
                            _currentPosition!.longitude,
                          )
                        : null),
              address: _currentAddress,
              countryCode: _currentCountryCode,
              isGettingLocation: _isGettingLocation,
              isGeocoding: _isGeocoding,
              isSatelliteView: _isSatelliteView,
              isLocationPermissionDenied: _isLocationPermissionDenied,
              onRefreshLocation: () =>
                  _getCurrentLocation(requestedByUser: true),
              onPickOnMap: _pickLocationOnMap,
              onToggleSatellite: (value) {
                setState(() {
                  _isSatelliteView = value;
                });
                final searchState = Provider.of<SearchStateService>(
                  context,
                  listen: false,
                );
                searchState.setSatellite(value);
              },
              onMapCreated: onMapCreated,
              showSelectedPin: _hasUsableLocation,
              showLocationDetails: _hasUsableLocation,
            ),

            const SizedBox(height: 16),

            // Image Section
            SpotImageSection(
              selectedImageBytes: _selectedImageBytes,
              existingImageUrls: const <String>[],
              onPickFromGallery: _pickImagesFromGallery,
              onTakePhoto: _takePhoto,
              onRemoveSelectedAt: _removeImageAt,
              onRemoveExistingAt: (index) {}, // Not used in add mode
              onReorderSelected: _reorderSelectedImage,
              isProcessingImages: _isPreparingImages,
              processingMessage: _imageProcessingMessage,
            ),

            const SizedBox(height: 16),

            // Name Field
            CustomTextField(
              controller: _nameController,
              labelText: l10n.addSpotNameLabel,
              prefixIcon: Icons.location_on,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.addSpotNameRequired;
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Description Field
            CustomTextField(
              controller: _descriptionController,
              labelText: l10n.addSpotDescriptionLabel,
              prefixIcon: Icons.description,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 16),

            // Attributes Section
            SpotAttributesSection(
              selectedAccess: _selectedAccess,
              selectedFeatures: _selectedFeatures,
              selectedFacilities: _selectedFacilities,
              selectedGoodFor: _selectedGoodFor,
              onAccessChanged: (value) {
                setState(() {
                  _selectedAccess = value;
                });
              },
              onToggleFeature: (key, selected) {
                setState(() {
                  if (selected) {
                    _selectedFeatures.add(key);
                  } else {
                    _selectedFeatures.remove(key);
                  }
                });
              },
              onFacilityChanged: (key, value) {
                setState(() {
                  _selectedFacilities[key] = value;
                });
              },
              onToggleGoodFor: (key, selected) {
                setState(() {
                  if (selected) {
                    _selectedGoodFor.add(key);
                  } else {
                    _selectedGoodFor.remove(key);
                  }
                });
              },
            ),

            const SizedBox(height: 24),

            FormSubmitBar(
              onPressed: _canSubmit ? _submitForm : null,
              idleText: l10n.addSpotCreateButton,
              loadingText: _submitLoadingText(l10n),
              isLoading: _isLoading,
              blockReason: submitBlockReason,
              icon: Icons.add_location,
            ),
            SaveDraftLink(
              visible: canSaveDraft,
              isSaving: isSavingDraft,
              onPressed: _isLoading || isSavingDraft || _isPreparingImages
                  ? null
                  : saveDraftAndLeave,
            ),
          ],
        ),
      ),
    );
  }
}
