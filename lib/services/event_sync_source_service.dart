import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../models/sync_run.dart';

Map<String, dynamic> _callableMap(dynamic value) {
  if (value is! Map) {
    throw FormatException('Expected Map, got ${value.runtimeType}');
  }
  return Map<String, dynamic>.from(value);
}

List<dynamic> _callableList(dynamic value) {
  if (value == null) return <dynamic>[];
  if (value is List) return List<dynamic>.from(value);
  if (value is Iterable) return value.toList();
  throw FormatException('Expected List/Iterable, got ${value.runtimeType}');
}

DateTime? _parseTimestamp(dynamic timestamp) {
  if (timestamp == null) return null;
  if (timestamp is Timestamp) return timestamp.toDate();
  if (timestamp is DateTime) return timestamp;
  if (timestamp is Map) {
    final map = Map<String, dynamic>.from(timestamp);
    final secondsRaw = map['_seconds'];
    final nanosecondsRaw = map['_nanoseconds'];
    final seconds = secondsRaw is int
        ? secondsRaw
        : (secondsRaw as num?)?.toInt();
    final nanoseconds = nanosecondsRaw is int
        ? nanosecondsRaw
        : (nanosecondsRaw as num?)?.toInt() ?? 0;
    if (seconds != null) {
      return DateTime.fromMillisecondsSinceEpoch(
        seconds * 1000 + (nanoseconds / 1000000).round(),
      );
    }
  }
  return null;
}

class EventSyncSource {
  static const String sourceTypeIcs = 'ics';
  static const String sourceTypeBoomTechPublishedCalendar =
      'boomTechPublishedCalendar';

  /// Legacy Firestore value; normalized to [sourceTypeBoomTechPublishedCalendar].
  static const String sourceTypeWixPublishedCalendarLegacy =
      'wixPublishedCalendar';
  static const String sourceTypeWixEventsCalendar = 'wixEventsCalendar';
  static const String sourceTypeSquarespaceCalendar = 'squarespaceCalendar';
  static const String sourceTypeJumpEventsNl = 'jumpEventsNl';
  static const String sourceTypeMomenceHostSchedule = 'momenceHostSchedule';
  static const String sourceTypeEventbriteCollection = 'eventbriteCollection';
  static const String sourceTypeStreemParkour = 'streemParkour';
  static const String sourceTypeParkourScore = 'parkourScore';
  static const String sourceTypeSupaTakeover = 'supaTakeover';

  final String id;
  final String name;
  final String icsUrl;
  final String sourceType;
  final String? description;
  final String? publicUrl;
  final String? logoUrl;
  final String? logoStoragePath;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastSyncAt;
  final Map<String, dynamic>? lastSyncStats;
  final String? syncSchedule;
  final bool? autoSyncEnabled;
  final String? defaultTimeZone;
  final String? currentSyncRunId;
  final String? lastCompletedRunId;
  final String? lastFailedRunId;
  final SyncSourceLastError? lastError;

  const EventSyncSource({
    required this.id,
    required this.name,
    required this.icsUrl,
    this.sourceType = sourceTypeIcs,
    this.description,
    this.publicUrl,
    this.logoUrl,
    this.logoStoragePath,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    this.lastSyncAt,
    this.lastSyncStats,
    this.syncSchedule,
    this.autoSyncEnabled,
    this.defaultTimeZone,
    this.currentSyncRunId,
    this.lastCompletedRunId,
    this.lastFailedRunId,
    this.lastError,
  });

  factory EventSyncSource.fromMap(Map<String, dynamic> data) {
    final rawSourceType = data['sourceType']?.toString();
    final String sourceType;
    if (rawSourceType == EventSyncSource.sourceTypeBoomTechPublishedCalendar ||
        rawSourceType == EventSyncSource.sourceTypeWixPublishedCalendarLegacy) {
      sourceType = EventSyncSource.sourceTypeBoomTechPublishedCalendar;
    } else if (rawSourceType == EventSyncSource.sourceTypeWixEventsCalendar) {
      sourceType = EventSyncSource.sourceTypeWixEventsCalendar;
    } else if (rawSourceType == EventSyncSource.sourceTypeSquarespaceCalendar) {
      sourceType = EventSyncSource.sourceTypeSquarespaceCalendar;
    } else if (rawSourceType == EventSyncSource.sourceTypeJumpEventsNl) {
      sourceType = EventSyncSource.sourceTypeJumpEventsNl;
    } else if (rawSourceType == EventSyncSource.sourceTypeMomenceHostSchedule) {
      sourceType = EventSyncSource.sourceTypeMomenceHostSchedule;
    } else if (rawSourceType ==
        EventSyncSource.sourceTypeEventbriteCollection) {
      sourceType = EventSyncSource.sourceTypeEventbriteCollection;
    } else if (rawSourceType == EventSyncSource.sourceTypeStreemParkour) {
      sourceType = EventSyncSource.sourceTypeStreemParkour;
    } else if (rawSourceType == EventSyncSource.sourceTypeParkourScore) {
      sourceType = EventSyncSource.sourceTypeParkourScore;
    } else if (rawSourceType == EventSyncSource.sourceTypeSupaTakeover) {
      sourceType = EventSyncSource.sourceTypeSupaTakeover;
    } else {
      sourceType = EventSyncSource.sourceTypeIcs;
    }
    return EventSyncSource(
      id: data['id']?.toString() ?? '',
      name: data['name']?.toString() ?? '',
      icsUrl: data['icsUrl']?.toString() ?? '',
      sourceType: sourceType,
      description: data['description'] as String?,
      publicUrl: data['publicUrl'] as String?,
      logoUrl: data['logoUrl'] as String?,
      logoStoragePath: data['logoStoragePath'] as String?,
      isActive: data['isActive'] is bool ? data['isActive'] as bool : true,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      lastSyncAt: _parseTimestamp(data['lastSyncAt']),
      lastSyncStats: data['lastSyncStats'] is Map
          ? Map<String, dynamic>.from(data['lastSyncStats'] as Map)
          : null,
      syncSchedule: data['syncSchedule'] as String?,
      autoSyncEnabled: data['autoSyncEnabled'] is bool
          ? data['autoSyncEnabled'] as bool
          : null,
      defaultTimeZone: data['defaultTimeZone'] as String?,
      currentSyncRunId: data['currentSyncRunId']?.toString(),
      lastCompletedRunId: data['lastCompletedRunId']?.toString(),
      lastFailedRunId: data['lastFailedRunId']?.toString(),
      lastError: data['lastError'] != null
          ? SyncSourceLastError.fromDynamic(data['lastError'])
          : null,
    );
  }

  bool get isBoomTechPublishedCalendar =>
      sourceType == sourceTypeBoomTechPublishedCalendar;

  bool get isWixEventsCalendar => sourceType == sourceTypeWixEventsCalendar;

  bool get isSquarespaceCalendar => sourceType == sourceTypeSquarespaceCalendar;

  bool get isJumpEventsNl => sourceType == sourceTypeJumpEventsNl;

  bool get isMomenceHostSchedule => sourceType == sourceTypeMomenceHostSchedule;

  bool get isEventbriteCollection =>
      sourceType == sourceTypeEventbriteCollection;

  bool get isStreemParkour => sourceType == sourceTypeStreemParkour;

  bool get isParkourScore => sourceType == sourceTypeParkourScore;

  bool get isSupaTakeover => sourceType == sourceTypeSupaTakeover;
}

class EventSyncSourceService extends ChangeNotifier {
  final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'europe-west1',
  );

  List<EventSyncSource> _sources = <EventSyncSource>[];
  final Map<String, EventSyncSource> _sourceDetailsCache =
      <String, EventSyncSource>{};
  bool _isLoading = false;
  bool _isSyncingAll = false;
  final Set<String> _syncingSources = <String>{};
  String? _error;

  List<EventSyncSource> get sources => _sources;
  bool get isLoading => _isLoading;
  bool get isSyncingAll => _isSyncingAll;
  Set<String> get syncingSources => _syncingSources;
  String? get error => _error;

  /// Fetches public event source details by ID. Results are cached.
  Future<EventSyncSource?> fetchEventSyncSourceById(String sourceId) async {
    if (_sourceDetailsCache.containsKey(sourceId)) {
      return _sourceDetailsCache[sourceId];
    }
    try {
      final callable = _functions.httpsCallable('getEventSyncSource');
      final result = await callable.call({'sourceId': sourceId});
      final data = _callableMap(result.data);
      if (data['success'] == true && data['source'] != null) {
        final source = EventSyncSource.fromMap(_callableMap(data['source']));
        _sourceDetailsCache[sourceId] = source;
        return source;
      }
    } catch (e) {
      debugPrint('Error fetching event sync source $sourceId: $e');
    }
    return null;
  }

  Future<String?> uploadSourceLogo({
    required String sourceId,
    required List<int> imageBytes,
    required String contentType,
  }) async {
    try {
      final callable = _functions.httpsCallable('uploadEventSyncSourceLogo');
      final result = await callable.call({
        'sourceId': sourceId,
        'imageData': base64Encode(imageBytes),
        'contentType': contentType,
      });
      final data = _callableMap(result.data);
      if (data['success'] == true) {
        final logoUrl = data['logoUrl']?.toString();
        _sourceDetailsCache.remove(sourceId);
        await fetchSources(includeInactive: true);
        return logoUrl;
      }
      _error = data['error']?.toString() ?? 'Upload failed';
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Failed to upload event source logo: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<bool> removeSourceLogo(String sourceId) async {
    try {
      final callable = _functions.httpsCallable('removeEventSyncSourceLogo');
      final result = await callable.call({'sourceId': sourceId});
      final success = _callableMap(result.data)['success'] == true;
      if (success) {
        _sourceDetailsCache.remove(sourceId);
        await fetchSources(includeInactive: true);
      }
      return success;
    } catch (e) {
      _error = 'Failed to remove event source logo: $e';
      debugPrint(_error);
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchSources({bool includeInactive = true}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final callable = _functions.httpsCallable('getEventSyncSources');
      final result = await callable.call({'includeInactive': includeInactive});
      final data = _callableMap(result.data);
      if (data['success'] == true) {
        _sources = _callableList(data['sources'])
            .map((item) => EventSyncSource.fromMap(_callableMap(item)))
            .toList();
      } else {
        _error = 'Failed to fetch event sources';
      }
    } catch (e) {
      _error = 'Failed to fetch event sources: $e';
      debugPrint('EventSyncSourceService.fetchSources error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSource({
    required String name,
    required String icsUrl,
    String sourceType = EventSyncSource.sourceTypeIcs,
    String? description,
    String? publicUrl,
    bool isActive = true,
    String? syncSchedule,
    bool autoSyncEnabled = false,
    String? defaultTimeZone,
  }) async {
    try {
      final callable = _functions.httpsCallable('createEventSyncSource');
      final result = await callable.call({
        'name': name,
        'icsUrl': icsUrl,
        'sourceType': sourceType,
        'description': description,
        'publicUrl': publicUrl,
        'isActive': isActive,
        if (syncSchedule != null && syncSchedule.isNotEmpty)
          'syncSchedule': syncSchedule,
        'autoSyncEnabled': autoSyncEnabled,
        if (defaultTimeZone != null && defaultTimeZone.isNotEmpty)
          'defaultTimeZone': defaultTimeZone,
      });
      final success = _callableMap(result.data)['success'] == true;
      if (success) {
        await fetchSources(includeInactive: true);
      }
      return success;
    } catch (e) {
      _error = 'Failed to create event source: $e';
      debugPrint(_error);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSource({
    required String sourceId,
    String? name,
    String? icsUrl,
    String? sourceType,
    String? description,
    String? publicUrl,
    bool? isActive,
    String? syncSchedule,
    bool? autoSyncEnabled,
    String? defaultTimeZone,
    bool clearDefaultTimeZone = false,
  }) async {
    try {
      final payload = <String, dynamic>{'sourceId': sourceId};
      if (name != null) payload['name'] = name;
      if (icsUrl != null) payload['icsUrl'] = icsUrl;
      if (sourceType != null) payload['sourceType'] = sourceType;
      if (description != null) payload['description'] = description;
      if (publicUrl != null) payload['publicUrl'] = publicUrl;
      if (isActive != null) payload['isActive'] = isActive;
      if (syncSchedule != null) {
        payload['syncSchedule'] = syncSchedule.isEmpty ? null : syncSchedule;
      }
      if (autoSyncEnabled != null) {
        payload['autoSyncEnabled'] = autoSyncEnabled;
      }
      if (clearDefaultTimeZone) {
        payload['defaultTimeZone'] = '';
      } else if (defaultTimeZone != null) {
        payload['defaultTimeZone'] = defaultTimeZone;
      }

      final callable = _functions.httpsCallable('updateEventSyncSource');
      final result = await callable.call(payload);
      final success = _callableMap(result.data)['success'] == true;
      if (success) {
        await fetchSources(includeInactive: true);
      }
      return success;
    } catch (e) {
      _error = 'Failed to update event source: $e';
      debugPrint(_error);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSource(String sourceId) async {
    try {
      final callable = _functions.httpsCallable('deleteEventSyncSource');
      final result = await callable.call({'sourceId': sourceId});
      final success = _callableMap(result.data)['success'] == true;
      if (success) {
        _sources.removeWhere((source) => source.id == sourceId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Failed to delete event source: $e';
      debugPrint(_error);
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> syncSource(String sourceId) async {
    try {
      _syncingSources.add(sourceId);
      _error = null;
      notifyListeners();

      final callable = _functions.httpsCallable('syncEventSource');
      final result = await callable.call({'sourceId': sourceId});
      _syncingSources.remove(sourceId);
      notifyListeners();

      final data = _callableMap(result.data);
      if (data['success'] == true) {
        await fetchSources(includeInactive: true);
        return data;
      }
      _error = data['error']?.toString() ?? 'Sync failed';
      notifyListeners();
      return null;
    } catch (e) {
      _syncingSources.remove(sourceId);
      // The function's own message already says what went wrong.
      final message = e is FirebaseFunctionsException ? e.message : null;
      _error = message ?? 'Failed to sync event source: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> syncAllSources() async {
    try {
      _isSyncingAll = true;
      _error = null;
      notifyListeners();

      final callable = _functions.httpsCallable('syncAllEventSources');
      final result = await callable.call({});
      _isSyncingAll = false;
      notifyListeners();

      final data = _callableMap(result.data);
      if (data['success'] == true) {
        await fetchSources(includeInactive: true);
        return data;
      }
      _error = data['error']?.toString() ?? 'Sync all failed';
      notifyListeners();
      return null;
    } catch (e) {
      _isSyncingAll = false;
      _error = 'Failed to sync all event sources: $e';
      debugPrint(_error);
      notifyListeners();
      return null;
    }
  }
}
