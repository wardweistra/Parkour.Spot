import 'package:flutter/foundation.dart';
import 'package:cloud_functions/cloud_functions.dart';

/// Parts of the API that a key may call. Mirrors `functions/lib/api-grants.js`.
enum ApiGrant {
  spots('spots', 'Spots', 'Search spots and read spot details'),
  spotLists('spot-lists', 'Spot lists', 'Read spots on a spot list'),
  events('events', 'Events', 'Read events at a spot and event details'),
  eventDrafts(
    'event-drafts',
    'Event drafts',
    'Write private event drafts for the linked user, who submits them in the app',
    needsLinkedUser: true,
  ),
  spotDrafts(
    'spot-drafts',
    'Spot drafts',
    'Write private spot drafts for the linked user, who submits them in the app',
    needsLinkedUser: true,
  );

  const ApiGrant(
    this.value,
    this.label,
    this.description, {
    this.needsLinkedUser = false,
  });

  final String value;
  final String label;
  final String description;
  final bool needsLinkedUser;

  /// Known grants in [raw], in display order. Unknown values are ignored.
  static Set<ApiGrant> parse(Object? raw) {
    if (raw is! List) return const <ApiGrant>{};
    return {
      for (final grant in values)
        if (raw.contains(grant.value)) grant,
    };
  }
}

class ApiClient {
  final String id;
  final String name;
  final bool active;
  final Set<ApiGrant> grants;

  /// Account the key belongs to. Its drafts go there.
  final String? linkedUserId;
  final String? linkedUserName;
  final String? linkedUserEmail;
  final DateTime? createdAt;
  final String? createdBy;
  final DateTime? lastUsedAt;
  final int totalCalls;
  final int last7Days;
  final int last30Days;

  const ApiClient({
    required this.id,
    required this.name,
    required this.active,
    this.grants = const <ApiGrant>{},
    this.linkedUserId,
    this.linkedUserName,
    this.linkedUserEmail,
    this.createdAt,
    this.createdBy,
    this.lastUsedAt,
    required this.totalCalls,
    required this.last7Days,
    required this.last30Days,
  });

  factory ApiClient.fromMap(Map<String, dynamic> data) {
    return ApiClient(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      active: data['active'] ?? true,
      grants: ApiGrant.parse(data['grants']),
      linkedUserId: data['linkedUserId'] as String?,
      linkedUserName: data['linkedUserName'] as String?,
      linkedUserEmail: data['linkedUserEmail'] as String?,
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'] as String)
          : null,
      createdBy: data['createdBy'] as String?,
      lastUsedAt: data['lastUsedAt'] != null
          ? DateTime.tryParse(data['lastUsedAt'] as String)
          : null,
      totalCalls: (data['totalCalls'] as num?)?.toInt() ?? 0,
      last7Days: (data['last7Days'] as num?)?.toInt() ?? 0,
      last30Days: (data['last30Days'] as num?)?.toInt() ?? 0,
    );
  }
}

class ApiClientService extends ChangeNotifier {
  final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'europe-west1',
  );

  List<ApiClient> _clients = [];
  bool _isLoading = false;
  String? _error;

  List<ApiClient> get clients => _clients;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchClients() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final callable = _functions.httpsCallable('getApiClients');
      final result = await callable.call();

      if (result.data['clients'] != null) {
        _clients = (result.data['clients'] as List)
            .map((c) => ApiClient.fromMap(Map<String, dynamic>.from(c as Map)))
            .toList();
      } else {
        _clients = [];
      }
    } on FirebaseFunctionsException catch (e) {
      _error = e.message ?? 'Failed to fetch API clients';
      debugPrint('getApiClients error: $e');
    } catch (e) {
      _error = 'Failed to fetch API clients: $e';
      debugPrint('getApiClients error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> createClient(
    String name, {
    Set<ApiGrant> grants = const {ApiGrant.spots},
    String? linkedUserId,
  }) async {
    try {
      final callable = _functions.httpsCallable('createApiClient');
      final result = await callable.call({
        'name': name,
        'grants': [for (final grant in grants) grant.value],
        'linkedUserId': ?linkedUserId,
      });
      await fetchClients();
      return Map<String, dynamic>.from(result.data as Map);
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? 'Failed to create API client');
    } catch (e) {
      throw Exception('Failed to create API client: $e');
    }
  }

  /// Changes only what is given. A [linkedUser] with a null id unlinks the key.
  Future<void> updateClient({
    required String clientId,
    String? name,
    bool? active,
    Set<ApiGrant>? grants,
    ({String? userId})? linkedUser,
  }) async {
    try {
      final callable = _functions.httpsCallable('updateApiClient');
      final data = <String, dynamic>{'clientId': clientId};
      if (name != null) data['name'] = name;
      if (active != null) data['active'] = active;
      if (grants != null) {
        data['grants'] = [for (final grant in grants) grant.value];
      }
      if (linkedUser != null) data['linkedUserId'] = linkedUser.userId;
      await callable.call(data);
      await fetchClients();
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? 'Failed to update API client');
    } catch (e) {
      throw Exception('Failed to update API client: $e');
    }
  }

  Future<void> deleteClient(String clientId) async {
    try {
      final callable = _functions.httpsCallable('deleteApiClient');
      await callable.call({'clientId': clientId});
      await fetchClients();
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? 'Failed to delete API client');
    } catch (e) {
      throw Exception('Failed to delete API client: $e');
    }
  }

  Future<String?> regenerateKey(String clientId) async {
    try {
      final callable = _functions.httpsCallable('regenerateApiClientKey');
      final result = await callable.call({'clientId': clientId});
      final data = Map<String, dynamic>.from(result.data as Map);
      return data['apiKey'] as String?;
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? 'Failed to regenerate API key');
    } catch (e) {
      throw Exception('Failed to regenerate API key: $e');
    }
  }
}
