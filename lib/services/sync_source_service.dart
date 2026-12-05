import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/sync_run.dart';

/// Callable/JSON on web can yield [Iterable]s that are not `List` on dart2wasm; avoid `as List`.
List<String>? _stringListFromDynamic(dynamic value) {
  if (value == null) return null;
  if (value is! Iterable) return null;
  return List<String>.from(value.map((e) => e.toString()));
}

/// JS-interop maps are often not `Map<String, dynamic>` at runtime on wasm; [Map.from] fixes that.
Map<String, dynamic>? _coerceToStringKeyMap(dynamic value) {
  if (value == null) return null;
  if (value is! Map) return null;
  return Map<String, dynamic>.from(value);
}

/// Callable `sources` (and similar) may be [Iterable] but not `List` on dart2wasm — `as List` throws.
List<dynamic> _listFromCallableValue(dynamic value) {
  if (value == null) return <dynamic>[];
  if (value is List) return List<dynamic>.from(value);
  if (value is Iterable) return value.toList();
  throw FormatException('Expected List or Iterable, got ${value.runtimeType}');
}

/// One nested object from a callable (e.g. each source in `sources`).
Map<String, dynamic> _mapFromCallableObject(dynamic value) {
  if (value is! Map) {
    throw FormatException('Expected Map, got ${value.runtimeType}');
  }
  return Map<String, dynamic>.from(value);
}

/// Use instead of `result.data as Map` when a real Dart map is required.
Map<String, dynamic> _callableResponseAsMap(dynamic data) {
  if (data is! Map) {
    throw FormatException('Callable result.data is not a Map');
  }
  return Map<String, dynamic>.from(data);
}

/// Lightweight summary for filter lists. Only id, name, and folder data.
/// Use fetchSyncSourceById for full details when opening the details dialog.
class SyncSourceSummary {
  final String id;
  final String name;
  final bool? recordFolderName;
  final List<String>? allFolders;

  const SyncSourceSummary({
    required this.id,
    required this.name,
    this.recordFolderName,
    this.allFolders,
  });

  factory SyncSourceSummary.fromMap(Map<String, dynamic> data) {
    return SyncSourceSummary(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      recordFolderName: data['recordFolderName'] is bool
          ? data['recordFolderName'] as bool
          : null,
      allFolders: _stringListFromDynamic(data['allFolders']),
    );
  }
}

class SyncSource {
  static const String sourceTypeFile = 'file';
  static const String sourceTypeOpenStreetMap = 'openstreetmap';
  static const String sourceTypeGoogleEarth = 'google_earth';
  static const String sourceTypeNaverMap = 'navermap';

  final String id;
  final String name;
  final String kmzUrl;
  final String sourceType;
  final String? kmlStoragePath;
  final String? kmlFileName;
  final DateTime? kmlUploadedAt;
  final String? description;
  final String? publicUrl;
  final String? instagramHandle; // Instagram handle for the source owner
  final String? logoUrl;
  final String? logoStoragePath;
  final bool isActive;
  final List<String>?
  includeFolders; // Optional whitelist of folders to include
  final List<String>? excludeFolders; // Optional blacklist of folders to exclude (mutually exclusive with includeFolders)
  final bool? recordFolderName; // Whether to store folder name on spots
  final List<String>? allFolders; // List of all folders found during sync (when recordFolderName is true)
  final Map<String, dynamic>?
  defaultSpotAttributes; // Defaults for all new spots in this source
  final Map<String, Map<String, dynamic>>?
  folderSpotAttributes; // Folder-specific defaults for new spots
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastSyncAt;
  final Map<String, dynamic>? lastSyncStats;
  final String? lightSyncSchedule; // Cron expression for light sync
  final String? fullSyncSchedule; // Cron expression for full sync
  final bool? autoSyncEnabled; // Whether auto-sync is enabled
  final DateTime? lastLightSyncAt;
  final DateTime? lastFullSyncAt;
  final bool? syncInProgress; // Whether a sync is currently in progress
  final String? syncType; // "light" or "full" - type of sync in progress
  final Map<String, dynamic>? syncProgress; // Progress tracking: {processedCount, totalCount, lastProcessedIndex}
  final String? currentSyncRunId;
  final String? lastCompletedRunId;
  final String? lastFailedRunId;
  final SyncSourceLastError? lastError;

  SyncSource({
    required this.id,
    required this.name,
    required this.kmzUrl,
    this.sourceType = sourceTypeFile,
    this.kmlStoragePath,
    this.kmlFileName,
    this.kmlUploadedAt,
    this.description,
    this.publicUrl,
    this.instagramHandle,
    this.logoUrl,
    this.logoStoragePath,
    required this.isActive,
    this.includeFolders,
    this.excludeFolders,
    this.recordFolderName,
    this.allFolders,
    this.defaultSpotAttributes,
    this.folderSpotAttributes,
    this.createdAt,
    this.updatedAt,
    this.lastSyncAt,
    this.lastSyncStats,
    this.lightSyncSchedule,
    this.fullSyncSchedule,
    this.autoSyncEnabled,
    this.lastLightSyncAt,
    this.lastFullSyncAt,
    this.syncInProgress,
    this.syncType,
    this.syncProgress,
    this.currentSyncRunId,
    this.lastCompletedRunId,
    this.lastFailedRunId,
    this.lastError,
  });

  bool get isOpenStreetMap => sourceType == sourceTypeOpenStreetMap;
  bool get isGoogleEarth => sourceType == sourceTypeGoogleEarth;
  bool get hasGoogleEarthUpload =>
      kmlStoragePath != null && kmlStoragePath!.trim().isNotEmpty;

  bool get isNaverMap => sourceType == sourceTypeNaverMap;

  /// File URL and Naver Map sources need a URL; OpenStreetMap queries Overpass;
  /// Google Earth uses an uploaded KML/KMZ file in Storage.
  static bool sourceTypeRequiresUrl(String sourceType) {
    final normalized = normalizeSourceType(sourceType);
    return normalized == sourceTypeFile || normalized == sourceTypeNaverMap;
  }

  String get sourceTypeLabel {
    if (isOpenStreetMap) return 'OpenStreetMap';
    if (isNaverMap) return 'Naver map';
    if (isGoogleEarth) return 'Google Earth';
    return 'File';
  }

  static String normalizeSourceType(String? rawSourceType) {
    if (rawSourceType == sourceTypeOpenStreetMap) {
      return sourceTypeOpenStreetMap;
    }
    if (rawSourceType == sourceTypeNaverMap) {
      return sourceTypeNaverMap;
    }
    if (rawSourceType == sourceTypeGoogleEarth) {
      return sourceTypeGoogleEarth;
    }
    return sourceTypeFile;
  }

  factory SyncSource.fromMap(Map<String, dynamic> data) {
    final sourceType = normalizeSourceType(data['sourceType']?.toString());
    return SyncSource(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      kmzUrl: data['kmzUrl'] ?? '',
      sourceType: sourceType,
      kmlStoragePath: data['kmlStoragePath'] as String?,
      kmlFileName: data['kmlFileName'] as String?,
      kmlUploadedAt: _parseTimestamp(data['kmlUploadedAt']),
      description: data['description'],
      publicUrl: data['publicUrl'],
      instagramHandle: data['instagramHandle'],
      logoUrl: data['logoUrl'] as String?,
      logoStoragePath: data['logoStoragePath'] as String?,
      isActive: data['isActive'] ?? true,
      includeFolders: _stringListFromDynamic(data['includeFolders']),
      excludeFolders: _stringListFromDynamic(data['excludeFolders']),
      recordFolderName: data['recordFolderName'] is bool
          ? data['recordFolderName'] as bool
          : null,
      allFolders: _stringListFromDynamic(data['allFolders']),
      defaultSpotAttributes: _parseDefaultSpotAttributes(
        data['defaultSpotAttributes'],
      ),
      folderSpotAttributes: _parseFolderSpotAttributes(
        data['folderSpotAttributes'],
      ),
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      lastSyncAt: _parseTimestamp(data['lastSyncAt']),
      lastSyncStats: _coerceToStringKeyMap(data['lastSyncStats']),
      lightSyncSchedule: data['lightSyncSchedule'],
      fullSyncSchedule: data['fullSyncSchedule'],
      autoSyncEnabled: data['autoSyncEnabled'],
      lastLightSyncAt: _parseTimestamp(data['lastLightSyncAt']),
      lastFullSyncAt: _parseTimestamp(data['lastFullSyncAt']),
      syncInProgress: data['syncInProgress'],
      syncType: data['syncType'],
      syncProgress: _coerceToStringKeyMap(data['syncProgress']),
      currentSyncRunId: data['currentSyncRunId']?.toString(),
      lastCompletedRunId: data['lastCompletedRunId']?.toString(),
      lastFailedRunId: data['lastFailedRunId']?.toString(),
      lastError: data['lastError'] != null
          ? SyncSourceLastError.fromDynamic(data['lastError'])
          : null,
    );
  }

  static DateTime? _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return null;

    // Handle cloud_firestore.Timestamp objects
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }

    // Handle Map format from Firebase Functions (any Map; wasm may not satisfy Map<String, dynamic>)
    if (timestamp is Map) {
      final m = Map<String, dynamic>.from(timestamp);
      final secondsRaw = m['_seconds'];
      final nanosecondsRaw = m['_nanoseconds'];
      final seconds = secondsRaw is int
          ? secondsRaw
          : secondsRaw is num
          ? secondsRaw.toInt()
          : null;
      final nanoseconds = nanosecondsRaw is int
          ? nanosecondsRaw
          : nanosecondsRaw is num
          ? nanosecondsRaw.toInt()
          : 0;
      if (seconds != null) {
        return DateTime.fromMillisecondsSinceEpoch(
          seconds * 1000 + (nanoseconds / 1000000).round(),
        );
      }
    }

    return null;
  }

  static Map<String, dynamic>? _parseDefaultSpotAttributes(dynamic raw) {
    if (raw is! Map) return null;
    final parsed = Map<String, dynamic>.from(raw);
    return parsed.isEmpty ? null : parsed;
  }

  static Map<String, Map<String, dynamic>>? _parseFolderSpotAttributes(
    dynamic raw,
  ) {
    if (raw is! Map) return null;
    final parsed = <String, Map<String, dynamic>>{};
    for (final entry in raw.entries) {
      final key = entry.key.toString().trim();
      if (key.isEmpty) continue;
      if (entry.value is! Map) continue;
      final valueMap = Map<String, dynamic>.from(entry.value);
      if (valueMap.isEmpty) continue;
      parsed[key] = valueMap;
    }
    return parsed.isEmpty ? null : parsed;
  }
}

class SyncSourceService extends ChangeNotifier {
  final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'europe-west1',
  );

  List<SyncSource> _sources = [];
  List<SyncSourceSummary> _sourceSummaries = [];
  bool _isLoading = false;
  bool _isLoadingSummaries = false;
  bool _isSyncingAll = false;
  final Set<String> _syncingSources = <String>{};
  String? _error;
  String? _summariesError;
  final Map<String, String> _sourceNameCache = {};
  final Map<String, SyncSource> _sourceDetailsCache = {};

  List<SyncSource> get sources => _sources;
  List<SyncSourceSummary> get sourceSummaries => _sourceSummaries;
  bool get isLoading => _isLoading;
  bool get isLoadingSummaries => _isLoadingSummaries;
  String? get summariesError => _summariesError;
  bool get isSyncingAll => _isSyncingAll;
  Set<String> get syncingSources => _syncingSources;
  String? get error => _error;

  // Get all sync sources
  Future<void> fetchSyncSources({bool includeInactive = false}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final callable = _functions.httpsCallable('getSyncSources');
      final result = await callable.call({'includeInactive': includeInactive});

      final data = result.data;
      if (data['success'] == true) {
        _sources = _listFromCallableValue(data['sources'])
            .map((source) => SyncSource.fromMap(_mapFromCallableObject(source)))
            .toList();

        // Update cache
        _sourceNameCache.clear();
        for (final source in _sources) {
          _sourceNameCache[source.id] = source.name;
        }
      } else {
        _error = 'Failed to fetch sync sources';
      }
    } catch (e) {
      _error = 'Failed to fetch sync sources: $e';
      debugPrint('Error fetching sync sources: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches lightweight summaries (id, name, folders) for filter lists.
  /// Much faster than fetchSyncSources. Use fetchSyncSourceById for full details.
  Future<void> fetchSyncSourceSummaries({bool includeInactive = false}) async {
    try {
      _isLoadingSummaries = true;
      _summariesError = null;
      notifyListeners();

      final callable = _functions.httpsCallable('getSyncSources');
      final result = await callable.call({
        'includeInactive': includeInactive,
        'summaryOnly': true,
      });

      final data = result.data;
      if (data['success'] == true) {
        _sourceSummaries = _listFromCallableValue(data['sources'])
            .map((s) => SyncSourceSummary.fromMap(_mapFromCallableObject(s)))
            .toList();
        _sourceNameCache.addAll({
          for (final s in _sourceSummaries) s.id: s.name,
        });
      } else {
        _summariesError = 'Failed to load sources';
      }
    } catch (e) {
      _summariesError = 'Failed to load sources: $e';
      debugPrint('Error fetching sync source summaries: $e');
    } finally {
      _isLoadingSummaries = false;
      notifyListeners();
    }
  }

  /// Fetches full source details by ID. Results are cached.
  /// Use when opening the source details dialog.
  Future<SyncSource?> fetchSyncSourceById(String sourceId) async {
    if (_sourceDetailsCache.containsKey(sourceId)) {
      return _sourceDetailsCache[sourceId];
    }
    try {
      final callable = _functions.httpsCallable('getSyncSource');
      final result = await callable.call({'sourceId': sourceId});
      final data = result.data;
      if (data['success'] == true && data['source'] != null) {
        final source = SyncSource.fromMap(
          _mapFromCallableObject(data['source']),
        );
        _sourceDetailsCache[sourceId] = source;
        _sourceNameCache[sourceId] = source.name;
        return source;
      }
    } catch (e) {
      debugPrint('Error fetching sync source $sourceId: $e');
    }
    return null;
  }

  Future<String?> createSource({
    required String name,
    String kmzUrl = '',
    String sourceType = SyncSource.sourceTypeFile,
    String? description,
    String? publicUrl,
    String? instagramHandle,
    bool isActive = true,
    List<String>? includeFolders,
    List<String>? excludeFolders,
    bool? recordFolderName,
    Map<String, dynamic>? defaultSpotAttributes,
    Map<String, dynamic>? folderSpotAttributes,
    String? lightSyncSchedule,
    String? fullSyncSchedule,
    bool autoSyncEnabled = false,
  }) async {
    try {
      final callable = _functions.httpsCallable('createSyncSource');
      final result = await callable.call({
        'name': name,
        'kmzUrl': kmzUrl,
        'sourceType': sourceType,
        'description': description,
        'publicUrl': publicUrl,
        'instagramHandle': instagramHandle,
        'isActive': isActive,
        'includeFolders': ?includeFolders,
        'excludeFolders': ?excludeFolders,
        'recordFolderName': ?recordFolderName,
        'defaultSpotAttributes': ?defaultSpotAttributes,
        'folderSpotAttributes': ?folderSpotAttributes,
        if (lightSyncSchedule != null && lightSyncSchedule.isNotEmpty)
          'lightSyncSchedule': lightSyncSchedule,
        if (fullSyncSchedule != null && fullSyncSchedule.isNotEmpty)
          'fullSyncSchedule': fullSyncSchedule,
        'autoSyncEnabled': autoSyncEnabled,
      });
      final success = result.data['success'] == true;
      if (success) {
        await fetchSyncSources(includeInactive: true);
        return result.data['sourceId'] as String?;
      }
      return null;
    } catch (e) {
      _error = 'Failed to create source: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<String?> uploadSourceLogo({
    required String sourceId,
    required List<int> imageBytes,
    required String contentType,
  }) async {
    try {
      final callable = _functions.httpsCallable('uploadSyncSourceLogo');
      final result = await callable.call({
        'sourceId': sourceId,
        'imageData': base64Encode(imageBytes),
        'contentType': contentType,
      });
      final data = result.data;
      if (data is Map && data['success'] == true) {
        final logoUrl = data['logoUrl']?.toString();
        await fetchSyncSources(includeInactive: true);
        _sourceDetailsCache.remove(sourceId);
        return logoUrl;
      }
      _error = data is Map ? data['error']?.toString() : 'Upload failed';
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Failed to upload source logo: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<bool> removeSourceLogo(String sourceId) async {
    try {
      final callable = _functions.httpsCallable('removeSyncSourceLogo');
      final result = await callable.call({'sourceId': sourceId});
      final success = result.data['success'] == true;
      if (success) {
        await fetchSyncSources(includeInactive: true);
        _sourceDetailsCache.remove(sourceId);
      }
      return success;
    } catch (e) {
      _error = 'Failed to remove source logo: $e';
      debugPrint(_error);
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> uploadGoogleEarthKml({
    required String sourceId,
    required List<int> fileBytes,
    required String fileName,
    String? contentType,
  }) async {
    try {
      final callable = _functions.httpsCallable('uploadSyncSourceKml');
      final result = await callable.call({
        'sourceId': sourceId,
        'fileData': base64Encode(fileBytes),
        'fileName': fileName,
        if (contentType != null && contentType.isNotEmpty)
          'contentType': contentType,
      });
      final data = result.data;
      if (data is Map && data['success'] == true) {
        await fetchSyncSources(includeInactive: true);
        _sourceDetailsCache.remove(sourceId);
        return Map<String, dynamic>.from(data);
      }
      _error = data is Map ? data['error']?.toString() : 'Upload failed';
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Failed to upload KML file: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateSource({
    required String sourceId,
    String? name,
    String? kmzUrl,
    String? sourceType,
    String? description,
    String? publicUrl,
    String? instagramHandle,
    bool? isActive,
    List<String>? includeFolders,
    List<String>? excludeFolders,
    bool? recordFolderName,
    Map<String, dynamic>? defaultSpotAttributes,
    Map<String, dynamic>? folderSpotAttributes,
    bool updateSpotAttributeDefaults = false,
    String? lightSyncSchedule,
    String? fullSyncSchedule,
    bool? autoSyncEnabled,
  }) async {
    try {
      final callable = _functions.httpsCallable('updateSyncSource');
      final payload = <String, dynamic>{'sourceId': sourceId};
      if (name != null) payload['name'] = name;
      if (kmzUrl != null) payload['kmzUrl'] = kmzUrl;
      if (sourceType != null) payload['sourceType'] = sourceType;
      if (description != null) payload['description'] = description;
      if (publicUrl != null) payload['publicUrl'] = publicUrl;
      if (instagramHandle != null) payload['instagramHandle'] = instagramHandle;
      if (isActive != null) payload['isActive'] = isActive;
      if (includeFolders != null) payload['includeFolders'] = includeFolders;
      if (excludeFolders != null) payload['excludeFolders'] = excludeFolders;
      if (recordFolderName != null) {
        payload['recordFolderName'] = recordFolderName;
      }
      if (updateSpotAttributeDefaults) {
        payload['defaultSpotAttributes'] = defaultSpotAttributes;
        payload['folderSpotAttributes'] = folderSpotAttributes;
      }
      if (lightSyncSchedule != null) {
        payload['lightSyncSchedule'] = lightSyncSchedule.isEmpty
            ? null
            : lightSyncSchedule;
      }
      if (fullSyncSchedule != null) {
        payload['fullSyncSchedule'] = fullSyncSchedule.isEmpty
            ? null
            : fullSyncSchedule;
      }
      if (autoSyncEnabled != null) payload['autoSyncEnabled'] = autoSyncEnabled;
      final result = await callable.call(payload);
      final success = result.data['success'] == true;
      if (success) {
        await fetchSyncSources(includeInactive: true);
      }
      return success;
    } catch (e) {
      _error = 'Failed to update source: $e';
      debugPrint(_error);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSource(String sourceId) async {
    try {
      final callable = _functions.httpsCallable('deleteSyncSource');
      final result = await callable.call({'sourceId': sourceId});
      final success = result.data['success'] == true;
      if (success) {
        _sources.removeWhere((s) => s.id == sourceId);
        _sourceSummaries.removeWhere((s) => s.id == sourceId);
        _sourceNameCache.remove(sourceId);
        _sourceDetailsCache.remove(sourceId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Failed to delete source: $e';
      debugPrint(_error);
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> syncAllSources({
    bool updateImagesForExistingSpots = false,
  }) async {
    try {
      _isSyncingAll = true;
      _error = null;
      notifyListeners();

      final callable = _functions.httpsCallable('syncAllSources');
      final result = await callable.call({
        'updateImagesForExistingSpots': updateImagesForExistingSpots,
      });

      _isSyncingAll = false;
      notifyListeners();

      if (result.data['success'] == true) {
        // Refresh the sources list to update last sync time
        await fetchSyncSources(includeInactive: true);
        return _callableResponseAsMap(result.data);
      } else {
        _error = 'Sync failed: ${result.data['error'] ?? 'Unknown error'}';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _isSyncingAll = false;
      _error = 'Failed to sync all sources: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// Cloud Function name for a single-source sync.
  /// Full sync uses a separate export so it does not share a warm instance
  /// with light sync.
  static String callableNameForSingleSourceSync({required bool full}) {
    return full ? 'syncSingleSourceFull' : 'syncSingleSource';
  }

  Future<Map<String, dynamic>?> syncSingleSource(
    String sourceId, {
    bool updateImagesForExistingSpots = false,
  }) async {
    try {
      _syncingSources.add(sourceId);
      _error = null;
      notifyListeners();

      final callableName = callableNameForSingleSourceSync(
        full: updateImagesForExistingSpots,
      );
      final callable = _functions.httpsCallable(callableName);
      final result = await callable.call({
        'sourceId': sourceId,
        if (updateImagesForExistingSpots) 'updateImagesForExistingSpots': true,
      });

      _syncingSources.remove(sourceId);
      notifyListeners();

      if (result.data['success'] == true) {
        // Refresh the sources list to update last sync time
        await fetchSyncSources(includeInactive: true);
        return _callableResponseAsMap(result.data);
      } else {
        _error = 'Sync failed: ${result.data['error'] ?? 'Unknown error'}';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _syncingSources.remove(sourceId);
      _error = 'Failed to sync single source: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> resumeSync(String sourceId) async {
    try {
      _syncingSources.add(sourceId);
      _error = null;
      notifyListeners();

      final callable = _functions.httpsCallable('resumeSync');
      final result = await callable.call({'sourceId': sourceId});

      _syncingSources.remove(sourceId);
      notifyListeners();

      if (result.data['success'] == true) {
        // Refresh the sources list to update sync progress
        await fetchSyncSources(includeInactive: true);
        return _callableResponseAsMap(result.data);
      } else {
        _error =
            'Resume sync failed: ${result.data['error'] ?? 'Unknown error'}';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _syncingSources.remove(sourceId);
      _error = 'Failed to resume sync: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> cleanupUnusedImages() async {
    try {
      final callable = _functions.httpsCallable('cleanupUnusedImages');
      final result = await callable.call();
      return result.data;
    } catch (e) {
      _error = 'Failed to cleanup unused images: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> findMissingImages() async {
    try {
      final callable = _functions.httpsCallable('findMissingImages');
      final result = await callable.call();
      return result.data;
    } catch (e) {
      _error = 'Failed to find missing images: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// Scans outgoing links on current/upcoming events and spot lists.
  Future<Map<String, dynamic>?> findBrokenOutgoingLinks() async {
    try {
      final callable = _functions.httpsCallable(
        'findBrokenOutgoingLinks',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );

      final urlStatusCache = <String, String>{};
      final allFindings = <Map<String, dynamic>>[];
      var totalHttpChecks = 0;
      var rateLimited = false;

      for (final phase in ['events', 'spotLists']) {
        String? lastDocId;
        var hasMore = true;

        while (hasMore) {
          final result = await callable.call({
            'phase': phase,
            'lastDocId': ?lastDocId,
            'urlStatusCache': urlStatusCache,
          });
          final data = result.data;
          if (data == null) return null;
          final map = _callableResponseAsMap(data);
          if (map['success'] != true) {
            _error = map['message']?.toString() ??
                'Failed to find broken outgoing links';
            notifyListeners();
            return map;
          }

          final batchFindings = map['findings'];
          if (batchFindings is List) {
            for (final entry in batchFindings) {
              if (entry is Map) {
                allFindings.add(Map<String, dynamic>.from(entry));
              }
            }
          }

          final returnedCache = map['urlStatusCache'];
          if (returnedCache is Map) {
            for (final entry in returnedCache.entries) {
              final key = entry.key.toString();
              final value = entry.value?.toString();
              if (value != null) {
                urlStatusCache[key] = value;
              }
            }
          }

          final statsValue = map['stats'];
          final stats = statsValue is Map
              ? Map<String, dynamic>.from(statsValue)
              : const <String, dynamic>{};
          totalHttpChecks += (stats['httpChecks'] as num?)?.toInt() ?? 0;

          rateLimited = map['rateLimited'] == true;
          final phaseComplete = map['phaseComplete'] == true;
          hasMore = map['hasMore'] == true && !rateLimited && !phaseComplete;

          if (rateLimited) {
            _error =
                'A remote host rate-limited this scan. Wait and run again; '
                'cached URL results are reused.';
            break;
          }

          final nextCursor = map['lastDocId']?.toString();
          if (hasMore) {
            if (nextCursor == null ||
                nextCursor.isEmpty ||
                nextCursor == lastDocId) {
              _error = 'Outgoing link scan stalled (cursor did not advance)';
              notifyListeners();
              return {
                'success': false,
                'message': _error,
                'findings': allFindings,
              };
            }
            lastDocId = nextCursor;
          }
        }

        if (rateLimited) break;
      }

      return {
        'success': !rateLimited,
        'rateLimited': rateLimited,
        'message': rateLimited ? _error : 'Outgoing link scan complete',
        'findings': allFindings,
        'totalHttpChecks': totalHttpChecks,
        'uniqueUrlsChecked': urlStatusCache.length,
      };
    } catch (e) {
      _error = 'Failed to find broken outgoing links: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> findOrphanedSpots() async {
    try {
      final callable = _functions.httpsCallable('findOrphanedSpots');
      final result = await callable.call({});
      return result.data;
    } catch (e) {
      _error = 'Failed to find orphaned spots: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> deleteSpot(String spotId) async {
    try {
      final callable = _functions.httpsCallable('deleteSpot');
      final result = await callable.call({'spotId': spotId});
      return result.data;
    } catch (e) {
      _error = 'Failed to delete spot: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> deleteSpots(List<String> spotIds) async {
    try {
      final callable = _functions.httpsCallable('deleteSpots');
      final result = await callable.call({'spotIds': spotIds});
      return result.data;
    } catch (e) {
      _error = 'Failed to delete spots: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> uploadReplacementImage({
    required String filename,
    required String imageData,
    String contentType = 'image/jpeg',
  }) async {
    try {
      final callable = _functions.httpsCallable('uploadReplacementImage');
      final result = await callable.call({
        'filename': filename,
        'imageData': imageData,
        'contentType': contentType,
      });
      return result.data;
    } catch (e) {
      _error = 'Failed to upload replacement image: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  // Get source name by ID (from cache or fetch if needed)
  Future<String?> getSourceName(String sourceId) async {
    // Check cache first
    if (_sourceNameCache.containsKey(sourceId)) {
      return _sourceNameCache[sourceId];
    }

    // If not in cache and sources not loaded, fetch them silently
    if (_sources.isEmpty && !_isLoading) {
      await _fetchSyncSourcesSilently(includeInactive: true);
    }

    // Return from cache (should be populated after fetch)
    return _sourceNameCache[sourceId];
  }

  // Get source name synchronously from cache
  String? getSourceNameSync(String sourceId) {
    return _sourceNameCache[sourceId];
  }

  Future<Map<String, dynamic>?> updateSpotSourceNames({
    String? sourceId,
  }) async {
    try {
      final callable = _functions.httpsCallable('updateSpotSourceNames');
      final result = await callable.call({'sourceId': ?sourceId});
      return result.data;
    } catch (e) {
      _error = 'Failed to update spot source names: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// One-time backfill: materializes hasImages for all existing spots.
  Future<Map<String, dynamic>?> backfillSpotHasImages() async {
    try {
      final callable = _functions.httpsCallable(
        'backfillSpotHasImages',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );
      final result = await callable.call();
      final data = result.data;
      if (data == null) return null;
      return _callableResponseAsMap(data);
    } catch (e) {
      _error = 'Failed to backfill spot hasImages: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// Scans all spot YouTube links and reports unavailable videos (batched oEmbed).
  Future<Map<String, dynamic>?> findUnavailableYoutubeVideos({
    void Function(String status)? onProgress,
  }) async {
    try {
      final callable = _functions.httpsCallable(
        'findUnavailableYoutubeVideos',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );

      String? lastDocId;
      final videoStatusCache = <String, String>{};
      final allFindings = <Map<String, dynamic>>[];
      var totalOembedChecks = 0;
      var hasMore = true;
      var batches = 0;
      var rateLimited = false;

      while (hasMore) {
        batches += 1;
        onProgress?.call(
          lastDocId == null
              ? 'Scanning spots (batch $batches)...'
              : 'Continuing scan (batch $batches)...',
        );

        final result = await callable.call({
          'lastDocId': ?lastDocId,
          'videoStatusCache': videoStatusCache,
        });
        final data = result.data;
        if (data == null) return null;
        final map = _callableResponseAsMap(data);
        if (map['success'] != true) {
          _error =
              map['message']?.toString() ??
              'Failed to find unavailable YouTube videos';
          notifyListeners();
          return map;
        }

        final batchFindings = map['findings'];
        if (batchFindings is List) {
          for (final entry in batchFindings) {
            if (entry is Map) {
              allFindings.add(Map<String, dynamic>.from(entry));
            }
          }
        }

        final returnedCache = map['videoStatusCache'];
        if (returnedCache is Map) {
          for (final entry in returnedCache.entries) {
            final key = entry.key.toString();
            final value = entry.value?.toString();
            if (value != null) {
              videoStatusCache[key] = value;
            }
          }
        }

        final statsValue = map['stats'];
        final stats = statsValue is Map
            ? Map<String, dynamic>.from(statsValue)
            : const <String, dynamic>{};
        totalOembedChecks += (stats['oembedChecks'] as num?)?.toInt() ?? 0;

        rateLimited = map['rateLimited'] == true;
        hasMore = map['hasMore'] == true && !rateLimited;
        final scanComplete = map['scanComplete'] == true;

        if (rateLimited) {
          _error =
              'YouTube rate-limited this scan. Wait a few minutes and run again; '
              'cached results are kept for videos already checked.';
          break;
        }

        final nextCursor = map['lastDocId']?.toString();
        if (hasMore) {
          if (nextCursor == null ||
              nextCursor.isEmpty ||
              (nextCursor == lastDocId && batches > 1)) {
            _error =
                'YouTube availability scan stalled (cursor did not advance)';
            notifyListeners();
            return {
              'success': false,
              'message': _error,
              'findings': allFindings,
            };
          }
          lastDocId = nextCursor;
        } else if (scanComplete) {
          lastDocId = nextCursor;
        }
      }

      return {
        'success': !rateLimited,
        'rateLimited': rateLimited,
        'message': rateLimited
            ? _error
            : 'Unavailable YouTube video scan complete',
        'findings': allFindings,
        'totalOembedChecks': totalOembedChecks,
        'uniqueVideosInCache': videoStatusCache.length,
        'batches': batches,
      };
    } catch (e) {
      _error = 'Failed to find unavailable YouTube videos: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// Resolves missing YouTube title/channel meta on spots (batched oEmbed).
  Future<Map<String, dynamic>?> backfillYoutubeVideoMeta({
    void Function(String status)? onProgress,
  }) async {
    try {
      final callable = _functions.httpsCallable(
        'backfillYoutubeVideoMeta',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );

      String? lastDocId;
      var spotsScanned = 0;
      var spotsUpdated = 0;
      var videosResolved = 0;
      var oembedChecks = 0;
      var hasMore = true;
      var batches = 0;

      while (hasMore) {
        batches += 1;
        onProgress?.call(
          lastDocId == null
              ? 'Resolving YouTube titles (batch $batches)...'
              : 'Continuing YouTube title backfill (batch $batches)...',
        );

        final result = await callable.call({'lastDocId': ?lastDocId});
        final data = result.data;
        if (data == null) return null;
        final map = _callableResponseAsMap(data);
        if (map['success'] != true) {
          _error =
              map['error']?.toString() ??
              'Failed to backfill YouTube video meta';
          notifyListeners();
          return map;
        }

        spotsScanned += (map['spotsScanned'] as num?)?.toInt() ?? 0;
        spotsUpdated += (map['spotsUpdated'] as num?)?.toInt() ?? 0;
        videosResolved += (map['videosResolved'] as num?)?.toInt() ?? 0;
        oembedChecks += (map['oembedChecks'] as num?)?.toInt() ?? 0;

        hasMore = map['hasMore'] == true;
        final nextCursor = map['lastDocId']?.toString();
        if (hasMore) {
          if (nextCursor == null ||
              nextCursor.isEmpty ||
              (nextCursor == lastDocId && batches > 1)) {
            _error =
                'YouTube video meta backfill stalled (cursor did not advance)';
            notifyListeners();
            return {
              'success': false,
              'message': _error,
              'spotsScanned': spotsScanned,
              'spotsUpdated': spotsUpdated,
              'videosResolved': videosResolved,
              'oembedChecks': oembedChecks,
              'batches': batches,
            };
          }
          lastDocId = nextCursor;
        }
      }

      return {
        'success': true,
        'message': 'YouTube video meta backfill complete',
        'spotsScanned': spotsScanned,
        'spotsUpdated': spotsUpdated,
        'videosResolved': videosResolved,
        'oembedChecks': oembedChecks,
        'batches': batches,
      };
    } catch (e) {
      _error = 'Failed to backfill YouTube video meta: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// Rehosts YouTube CDN URLs in spot imageUrls into Firebase Storage.
  /// Loops the resumable callable until [hasMore] is false.
  Future<Map<String, dynamic>?> rehostYoutubeCdnSpotImages() async {
    try {
      final callable = _functions.httpsCallable(
        'rehostYoutubeCdnSpotImages',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );

      var spotsScanned = 0;
      var spotsWithCdn = 0;
      var spotsUpdated = 0;
      var imagesRehosted = 0;
      var imagesFailed = 0;
      var imagesAttempted = 0;
      String? lastDocId;
      var hasMore = true;
      var batches = 0;

      while (hasMore) {
        batches += 1;
        final result = await callable.call({'lastDocId': ?lastDocId});
        final data = result.data;
        if (data == null) return null;
        final map = _callableResponseAsMap(data);
        if (map['success'] != true) {
          _error =
              map['message']?.toString() ??
              'Failed to rehost YouTube CDN spot images';
          notifyListeners();
          return map;
        }

        final statsValue = map['stats'];
        final stats = statsValue is Map
            ? Map<String, dynamic>.from(statsValue)
            : const <String, dynamic>{};
        int asInt(dynamic v) => (v as num?)?.toInt() ?? 0;
        spotsScanned += asInt(stats['spotsScanned']);
        spotsWithCdn += asInt(stats['spotsWithCdn']);
        spotsUpdated += asInt(stats['spotsUpdated']);
        imagesRehosted += asInt(stats['imagesRehosted']);
        imagesFailed += asInt(stats['imagesFailed']);
        imagesAttempted += asInt(stats['imagesAttempted']);

        hasMore = map['hasMore'] == true;
        final nextCursor = map['lastDocId']?.toString();
        if (hasMore) {
          if (nextCursor == null ||
              nextCursor.isEmpty ||
              nextCursor == lastDocId) {
            _error = 'YouTube CDN rehost stalled (cursor did not advance)';
            notifyListeners();
            return {
              'success': false,
              'message': _error,
              'stats': {
                'spotsScanned': spotsScanned,
                'spotsWithCdn': spotsWithCdn,
                'spotsUpdated': spotsUpdated,
                'imagesRehosted': imagesRehosted,
                'imagesFailed': imagesFailed,
                'imagesAttempted': imagesAttempted,
                'batches': batches,
              },
            };
          }
          lastDocId = nextCursor;
        } else {
          lastDocId = nextCursor;
        }
      }

      return {
        'success': true,
        'message': 'YouTube CDN rehost complete',
        'hasMore': false,
        'lastDocId': lastDocId,
        'stats': {
          'spotsScanned': spotsScanned,
          'spotsWithCdn': spotsWithCdn,
          'spotsUpdated': spotsUpdated,
          'imagesRehosted': imagesRehosted,
          'imagesFailed': imagesFailed,
          'imagesAttempted': imagesAttempted,
          'batches': batches,
        },
      };
    } catch (e) {
      _error = 'Failed to rehost YouTube CDN spot images: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  /// One-time backfill: populates spotSearchTerms for all spots (Explore autocomplete).
  /// Run once after deploying searchSpotsByTitle changes.
  Future<Map<String, dynamic>?> backfillSpotNameLower({
    bool purge = false,
  }) async {
    try {
      final callable = _functions.httpsCallable(
        'backfillSpotNameLower',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );
      final result = await callable.call({'purge': purge});
      final d = result.data;
      if (d == null) return null;
      return _callableResponseAsMap(d);
    } catch (e) {
      _error = 'Failed to backfill spotSearchTerms: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> backfillSourceSpotAttributes({
    String? sourceId,
  }) async {
    try {
      final callable = _functions.httpsCallable(
        'backfillSourceSpotAttributes',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );
      final result = await callable.call({'sourceId': ?sourceId});
      return result.data;
    } catch (e) {
      _error = 'Failed to backfill source spot attributes: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  // Fetch sync sources without notifying listeners (for internal use)
  Future<void> _fetchSyncSourcesSilently({bool includeInactive = false}) async {
    try {
      _isLoading = true;
      _error = null;

      final callable = _functions.httpsCallable('getSyncSources');
      final result = await callable.call({'includeInactive': includeInactive});

      final data = result.data;
      if (data['success'] == true) {
        _sources = _listFromCallableValue(data['sources'])
            .map((source) => SyncSource.fromMap(_mapFromCallableObject(source)))
            .toList();

        // Update cache
        _sourceNameCache.clear();
        for (final source in _sources) {
          _sourceNameCache[source.id] = source.name;
        }
      } else {
        _error = 'Failed to fetch sync sources';
      }
    } catch (e) {
      _error = 'Failed to fetch sync sources: $e';
      debugPrint('Error fetching sync sources: $e');
    } finally {
      _isLoading = false;
      // Note: No notifyListeners() call here to avoid setState during build
    }
  }
}
