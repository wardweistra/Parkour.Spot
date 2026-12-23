import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user.dart' as app_user;
import 'audit_log_service.dart';

/// Simple immutable data class representing aggregate statistics for a user.
class UserStats {
  const UserStats({
    required this.spotReports,
    required this.ratings,
    required this.spotsCreated,
  });

  /// Number of spot reports submitted by the user.
  final int spotReports;

  /// Number of ratings submitted by the user.
  final int ratings;

  /// Number of spots created by the user.
  final int spotsCreated;
}

/// Service responsible for loading admin-facing user information and actions.
class UserManagementService extends ChangeNotifier {
  UserManagementService({
    FirebaseFirestore? firestore,
    AuditLogService? auditLogService,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auditLogService = auditLogService ?? AuditLogService();

  final FirebaseFirestore _firestore;
  final AuditLogService _auditLogService;

  final List<app_user.User> _users = <app_user.User>[];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  /// Cursor for the next page of [users] (Firestore `orderBy createdAt` query).
  QueryDocumentSnapshot<Map<String, dynamic>>? _lastUserDocument;

  /// Whether another page may exist after the current [users] list.
  bool _hasMoreUsers = true;

  static const int _defaultPageSize = 50;

  /// Users opened directly (e.g. `/admin/users/:userId`) outside [users].
  final Map<String, app_user.User> _directUsers = <String, app_user.User>{};
  final Set<String> _loadingUserFor = <String>{};
  final Map<String, String> _userErrors = <String, String>{};

  final Map<String, UserStats> _statsCache = <String, UserStats>{};
  final Map<String, String> _statsErrors = <String, String>{};
  final Set<String> _loadingStatsFor = <String>{};
  final Set<String> _updatingModeratorFor = <String>{};
  final Set<String> _updatingFeatureAccessFor = <String>{};
  bool _calculatingMetrics = false;
  String? _metricsError;
  Map<String, dynamic>? _lastMetricsResult;
  bool _syncingCreatedAt = false;
  String? _syncCreatedAtError;
  Map<String, dynamic>? _lastSyncCreatedAtResult;
  bool _copyingGoogleAvatars = false;
  String? _copyGoogleAvatarsError;
  Map<String, dynamic>? _lastCopyGoogleAvatarsResult;
  bool _makingProfilePicturesPublic = false;
  String? _makeProfilePicturesPublicError;
  Map<String, dynamic>? _lastMakeProfilePicturesPublicResult;
  bool _syncingSpotDisplayNames = false;
  String? _syncSpotDisplayNamesError;
  Map<String, dynamic>? _lastSyncSpotDisplayNamesResult;

  /// Unmodifiable list of all loaded users.
  List<app_user.User> get users => List<app_user.User>.unmodifiable(_users);

  /// Indicates whether the service is currently loading the user list.
  bool get isLoading => _isLoading;

  /// True while loading the next page of users (first page uses [isLoading]).
  bool get isLoadingMore => _isLoadingMore;

  /// True if more users can be fetched with [loadMoreUsers].
  bool get hasMoreUsers => _hasMoreUsers;

  /// Returns the latest error message for list loading operations, if present.
  String? get error => _error;

  /// Returns an error message associated with stats loading for the given user.
  String? statsError(String userId) => _statsErrors[userId];

  /// Whether the service is currently loading statistics for the given user.
  bool isLoadingStats(String userId) => _loadingStatsFor.contains(userId);

  /// Whether the service is currently updating moderator status for the user.
  bool isUpdatingModerator(String userId) =>
      _updatingModeratorFor.contains(userId);

  /// Whether the service is currently updating feature access for the user.
  bool isUpdatingFeatureAccess(String userId) =>
      _updatingFeatureAccessFor.contains(userId);

  /// Whether the service is currently calculating user activity metrics.
  bool get isCalculatingMetrics => _calculatingMetrics;

  /// Returns the latest error message for metrics calculation, if present.
  String? get metricsError => _metricsError;

  /// Returns the last metrics calculation result, if available.
  Map<String, dynamic>? get lastMetricsResult => _lastMetricsResult;

  /// Whether the service is currently syncing user createdAt from Auth.
  bool get isSyncingCreatedAt => _syncingCreatedAt;

  /// Returns the latest error message for createdAt sync, if present.
  String? get syncCreatedAtError => _syncCreatedAtError;

  /// Returns the last createdAt sync result, if available.
  Map<String, dynamic>? get lastSyncCreatedAtResult => _lastSyncCreatedAtResult;

  /// Whether the service is currently copying Google avatars to Storage.
  bool get isCopyingGoogleAvatars => _copyingGoogleAvatars;

  /// Returns the latest error from copy Google avatars, if present.
  String? get copyGoogleAvatarsError => _copyGoogleAvatarsError;

  /// Returns the last copy Google avatars result, if available.
  Map<String, dynamic>? get lastCopyGoogleAvatarsResult =>
      _lastCopyGoogleAvatarsResult;

  /// Whether the service is currently making profile pictures public.
  bool get isMakingProfilePicturesPublic => _makingProfilePicturesPublic;

  /// Returns the latest error from make profile pictures public, if present.
  String? get makeProfilePicturesPublicError => _makeProfilePicturesPublicError;

  /// Returns the last make profile pictures public result, if available.
  Map<String, dynamic>? get lastMakeProfilePicturesPublicResult =>
      _lastMakeProfilePicturesPublicResult;

  /// Whether the service is currently syncing spot display names.
  bool get isSyncingSpotDisplayNames => _syncingSpotDisplayNames;

  /// Returns the latest error from sync spot display names, if present.
  String? get syncSpotDisplayNamesError => _syncSpotDisplayNamesError;

  /// Returns the last sync spot display names result, if available.
  Map<String, dynamic>? get lastSyncSpotDisplayNamesResult =>
      _lastSyncSpotDisplayNamesResult;

  /// The loaded user with [userId], from the list or a direct load.
  app_user.User? userById(String userId) {
    for (final user in _users) {
      if (user.id == userId) return user;
    }
    return _directUsers[userId];
  }

  /// Whether [loadUser] is fetching the given user.
  bool isLoadingUser(String userId) => _loadingUserFor.contains(userId);

  /// Error from the last [loadUser] for the given user, if any.
  String? userError(String userId) => _userErrors[userId];

  /// Loads one user document, for pages opened without the list.
  ///
  /// With [forceRefresh], reloads even when the user is already cached.
  Future<app_user.User?> loadUser(
    String userId, {
    bool forceRefresh = false,
  }) async {
    final cached = userById(userId);
    if (!forceRefresh && cached != null) return cached;
    if (_loadingUserFor.contains(userId)) return cached;

    _loadingUserFor.add(userId);
    _userErrors.remove(userId);
    notifyListeners();
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        _userErrors[userId] = 'No user with this ID';
        return null;
      }
      final user = app_user.User.fromMap(<String, dynamic>{
        'id': doc.id,
        ...data,
      });
      final index = _users.indexWhere((u) => u.id == userId);
      if (index != -1) {
        _users[index] = user;
      } else {
        _directUsers[userId] = user;
      }
      return user;
    } catch (e, stackTrace) {
      debugPrint('UserManagementService.loadUser error for $userId: $e');
      debugPrint('$stackTrace');
      _userErrors[userId] = 'Unable to load this user';
      return null;
    } finally {
      _loadingUserFor.remove(userId);
      notifyListeners();
    }
  }

  /// Applies [update] to every cached copy of the user.
  void _replaceCachedUser(
    String userId,
    app_user.User Function(app_user.User user) update,
  ) {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index != -1) {
      _users[index] = update(_users[index]);
    }
    final direct = _directUsers[userId];
    if (direct != null) {
      _directUsers[userId] = update(direct);
    }
  }

  /// Returns cached statistics for the given user if available.
  UserStats? getStats(String userId) => _statsCache[userId];

  /// Loads the first page of users from Firestore (newest [createdAt] first).
  ///
  /// With [forceRefresh], clears the list and cursor and fetches from the start.
  Future<void> fetchUsers({
    bool forceRefresh = false,
    int pageSize = _defaultPageSize,
  }) async {
    if (_isLoading && !forceRefresh) {
      return;
    }

    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    if (forceRefresh) {
      _users.clear();
      _lastUserDocument = null;
      _hasMoreUsers = true;
    }
    notifyListeners();

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .limit(pageSize)
          .get();

      _applyUserQueryPage(querySnapshot, pageSize, replaceExisting: true);
    } catch (e, stackTrace) {
      _error = 'Failed to load users';
      debugPrint('UserManagementService.fetchUsers error: $e');
      debugPrint('$stackTrace');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Appends the next page of users using the Firestore cursor.
  Future<void> loadMoreUsers({int pageSize = _defaultPageSize}) async {
    if (!_hasMoreUsers ||
        _isLoading ||
        _isLoadingMore ||
        _lastUserDocument == null) {
      return;
    }

    _isLoadingMore = true;
    _error = null;
    notifyListeners();

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .startAfterDocument(_lastUserDocument!)
          .limit(pageSize)
          .get();

      _applyUserQueryPage(querySnapshot, pageSize, replaceExisting: false);
    } catch (e, stackTrace) {
      _error = 'Failed to load more users';
      debugPrint('UserManagementService.loadMoreUsers error: $e');
      debugPrint('$stackTrace');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Users whose email, username or display name starts with [query], also
  /// when they are not in [users] yet. Display names match case-sensitively.
  Future<List<app_user.User>> searchUsers(String query) async {
    final text = query.trim();
    if (text.isEmpty) return const [];
    final snapshots = await Future.wait([
      for (final (field, prefix) in [
        ('email', text.toLowerCase()),
        ('username', text.toLowerCase()),
        ('displayName', text),
      ])
        _firestore
            .collection('users')
            .orderBy(field)
            .startAt([prefix])
            .endAt(['$prefix\uf8ff'])
            .limit(10)
            .get(),
    ]);
    final byId = <String, app_user.User>{
      for (final snapshot in snapshots)
        for (final doc in snapshot.docs)
          doc.id: app_user.User.fromMap(<String, dynamic>{
            'id': doc.id,
            ...doc.data(),
          }),
    };
    return byId.values.toList();
  }

  void _applyUserQueryPage(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    int pageSize, {
    required bool replaceExisting,
  }) {
    final docs = snapshot.docs;
    if (replaceExisting) {
      _users.clear();
    }
    for (final doc in docs) {
      final data = doc.data();
      _users.add(
        app_user.User.fromMap(<String, dynamic>{'id': doc.id, ...data}),
      );
    }
    if (replaceExisting) {
      _lastUserDocument = docs.isNotEmpty ? docs.last : null;
      _hasMoreUsers = docs.length >= pageSize;
    } else if (docs.isEmpty) {
      _hasMoreUsers = false;
    } else {
      _lastUserDocument = docs.last;
      _hasMoreUsers = docs.length >= pageSize;
    }
  }

  /// Ensures statistics for the provided user are loaded and cached.
  Future<UserStats?> loadUserStats(
    String userId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _statsCache.containsKey(userId)) {
      return _statsCache[userId];
    }
    if (_loadingStatsFor.contains(userId)) {
      return _statsCache[userId];
    }

    _loadingStatsFor.add(userId);
    _statsErrors.remove(userId);
    notifyListeners();

    try {
      final int reportedCount = await _countDocuments(
        _firestore
            .collection('spotReports')
            .where('reporterUserId', isEqualTo: userId),
      );
      final int ratingsCount = await _countDocuments(
        _firestore.collection('ratings').where('userId', isEqualTo: userId),
      );
      final int totalSpotsCreatedCount = await _countDocuments(
        _firestore.collection('spots').where('createdBy', isEqualTo: userId),
      );
      final int createNativeSpotsCreatedCount = await _countDocuments(
        _firestore
            .collection('spots')
            .where('createdBy', isEqualTo: userId)
            .where('createdFromCreateNative', isEqualTo: true),
      );
      final int spotsCreatedCount =
          (totalSpotsCreatedCount - createNativeSpotsCreatedCount).clamp(
            0,
            1 << 30,
          );

      final stats = UserStats(
        spotReports: reportedCount,
        ratings: ratingsCount,
        spotsCreated: spotsCreatedCount,
      );
      _statsCache[userId] = stats;
      return stats;
    } catch (e, stackTrace) {
      debugPrint('UserManagementService.loadUserStats error for $userId: $e');
      debugPrint('$stackTrace');
      _statsErrors[userId] = 'Unable to load statistics';
      return null;
    } finally {
      _loadingStatsFor.remove(userId);
      notifyListeners();
    }
  }

  /// Toggles moderator status and updates internal cache.
  Future<bool> updateModeratorStatus(String userId, bool isModerator) async {
    if (_updatingModeratorFor.contains(userId)) {
      return false;
    }

    _updatingModeratorFor.add(userId);
    notifyListeners();

    try {
      await _firestore.collection('users').doc(userId).update(<String, dynamic>{
        'isModerator': isModerator,
      });

      _replaceCachedUser(
        userId,
        (user) => user.copyWith(isModerator: isModerator),
      );
      final actor = FirebaseAuth.instance.currentUser;
      await _auditLogService.logUserModeratorChanged(
        targetUserId: userId,
        isModerator: isModerator,
        userId: actor?.uid,
        userName: actor?.displayName,
      );
      return true;
    } catch (e, stackTrace) {
      debugPrint('UserManagementService.updateModeratorStatus error: $e');
      debugPrint('$stackTrace');
      return false;
    } finally {
      _updatingModeratorFor.remove(userId);
      notifyListeners();
    }
  }

  /// Updates feature access for a user and updates internal cache.
  ///
  /// [featureName] is the name of the feature (e.g., "spotLists").
  /// [hasAccess] indicates whether the user should have access to the feature.
  ///
  /// This method merges the new feature access with existing feature access,
  /// so other features are not affected.
  Future<bool> updateFeatureAccess(
    String userId,
    String featureName,
    bool hasAccess,
  ) async {
    if (_updatingFeatureAccessFor.contains(userId)) {
      return false;
    }

    _updatingFeatureAccessFor.add(userId);
    notifyListeners();

    try {
      // Get current user to preserve existing feature access
      final cachedUser = userById(userId);
      Map<String, bool>? currentFeatureAccess;

      if (cachedUser != null) {
        currentFeatureAccess = Map<String, bool>.from(
          cachedUser.featureAccess ?? {},
        );
      } else {
        // If user not in cache, fetch from Firestore
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (userDoc.exists) {
          final data = userDoc.data();
          if (data != null && data['featureAccess'] != null) {
            currentFeatureAccess = Map<String, bool>.from(
              data['featureAccess'],
            );
          }
        }
        currentFeatureAccess ??= <String, bool>{};
      }

      // Update the specific feature access
      currentFeatureAccess[featureName] = hasAccess;

      // Update in Firestore
      await _firestore.collection('users').doc(userId).update(<String, dynamic>{
        'featureAccess': currentFeatureAccess,
      });

      // Update local cache
      final updatedFeatureAccess = currentFeatureAccess;
      _replaceCachedUser(
        userId,
        (user) => user.copyWith(featureAccess: updatedFeatureAccess),
      );

      return true;
    } catch (e, stackTrace) {
      debugPrint('UserManagementService.updateFeatureAccess error: $e');
      debugPrint('$stackTrace');
      return false;
    } finally {
      _updatingFeatureAccessFor.remove(userId);
      notifyListeners();
    }
  }

  /// Triggers the calculation of user activity metrics (DAU/WAU/MAU)
  /// and syncs them to Google Sheets.
  Future<Map<String, dynamic>?> calculateUserActivityMetrics() async {
    if (_calculatingMetrics) {
      return _lastMetricsResult;
    }

    _calculatingMetrics = true;
    _metricsError = null;
    notifyListeners();

    try {
      final functions = FirebaseFunctions.instanceFor(region: 'europe-west1');
      final callable = functions.httpsCallable(
        'testCalculateUserActivityMetrics',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );

      final result = await callable.call();
      final data = result.data as Map<String, dynamic>?;

      _lastMetricsResult = data;
      return data;
    } catch (e, stackTrace) {
      _metricsError = 'Failed to calculate metrics: $e';
      debugPrint(
        'UserManagementService.calculateUserActivityMetrics error: $e',
      );
      debugPrint('$stackTrace');
      return null;
    } finally {
      _calculatingMetrics = false;
      notifyListeners();
    }
  }

  /// Syncs user.createdAt from Firebase Auth creation time.
  ///
  /// [dryRun] if true, previews changes without updating.
  /// [limit] optional limit on number of users to process (for testing).
  Future<Map<String, dynamic>?> syncUserCreatedAtFromAuth({
    bool dryRun = false,
    int? limit,
  }) async {
    if (_syncingCreatedAt) {
      return _lastSyncCreatedAtResult;
    }

    _syncingCreatedAt = true;
    _syncCreatedAtError = null;
    notifyListeners();

    try {
      final functions = FirebaseFunctions.instanceFor(region: 'europe-west1');
      final callable = functions.httpsCallable(
        'syncUserCreatedAtFromAuth',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );

      final result = await callable.call({'dryRun': dryRun, 'limit': ?limit});
      final data = result.data as Map<String, dynamic>?;

      _lastSyncCreatedAtResult = data;

      // Refresh users list if sync was successful and not a dry run
      if (data?['success'] == true && !dryRun) {
        await fetchUsers(forceRefresh: true);
      }

      return data;
    } catch (e, stackTrace) {
      _syncCreatedAtError = 'Failed to sync user createdAt: $e';
      debugPrint('UserManagementService.syncUserCreatedAtFromAuth error: $e');
      debugPrint('$stackTrace');
      return null;
    } finally {
      _syncingCreatedAt = false;
      notifyListeners();
    }
  }

  /// Copies Google profile pictures to Firebase Storage for users who still
  /// have Google photoURL. Includes rate limiting (~2.5s between each) to
  /// avoid hitting Google's limits.
  ///
  /// [dryRun] if true, previews which users would be processed without changes.
  /// [limit] optional limit on number of users to process.
  Future<Map<String, dynamic>?> copyGoogleAvatarsToStorage({
    bool dryRun = false,
    int? limit,
  }) async {
    if (_copyingGoogleAvatars) {
      return _lastCopyGoogleAvatarsResult;
    }

    _copyingGoogleAvatars = true;
    _copyGoogleAvatarsError = null;
    notifyListeners();

    try {
      final functions = FirebaseFunctions.instanceFor(region: 'europe-west1');
      final callable = functions.httpsCallable(
        'copyGoogleAvatarsToStorage',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 15)),
      );

      final result = await callable.call({'dryRun': dryRun, 'limit': ?limit});
      final data = result.data as Map<String, dynamic>?;

      _lastCopyGoogleAvatarsResult = data;

      if (data?['success'] == true && !dryRun) {
        await fetchUsers(forceRefresh: true);
      }

      return data;
    } catch (e, stackTrace) {
      _copyGoogleAvatarsError = 'Failed to copy Google avatars: $e';
      debugPrint('UserManagementService.copyGoogleAvatarsToStorage error: $e');
      debugPrint('$stackTrace');
      return null;
    } finally {
      _copyingGoogleAvatars = false;
      notifyListeners();
    }
  }

  /// Makes existing user profile pictures in Storage publicly accessible.
  /// For each user, if users/{uid}/profile.jpg exists, calls makePublic().
  Future<Map<String, dynamic>?> makeProfilePicturesPublic() async {
    if (_makingProfilePicturesPublic) {
      return _lastMakeProfilePicturesPublicResult;
    }

    _makingProfilePicturesPublic = true;
    _makeProfilePicturesPublicError = null;
    notifyListeners();

    try {
      final functions = FirebaseFunctions.instanceFor(region: 'europe-west1');
      final callable = functions.httpsCallable(
        'makeProfilePicturesPublic',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 5)),
      );

      final result = await callable.call();
      final data = result.data as Map<String, dynamic>?;

      _lastMakeProfilePicturesPublicResult = data;

      if (data?['success'] == true) {
        await fetchUsers(forceRefresh: true);
      }

      return data;
    } catch (e, stackTrace) {
      _makeProfilePicturesPublicError =
          'Failed to make profile pictures public: $e';
      debugPrint('UserManagementService.makeProfilePicturesPublic error: $e');
      debugPrint('$stackTrace');
      return null;
    } finally {
      _makingProfilePicturesPublic = false;
      notifyListeners();
    }
  }

  /// Syncs display names from the users table into the spots table.
  /// Updates createdByName and contributors[].userName where they don't match
  /// the user's current displayName.
  ///
  /// [dryRun] if true, previews changes without updating.
  Future<Map<String, dynamic>?> syncSpotDisplayNames({
    bool dryRun = false,
  }) async {
    if (_syncingSpotDisplayNames) {
      return _lastSyncSpotDisplayNamesResult;
    }

    _syncingSpotDisplayNames = true;
    _syncSpotDisplayNamesError = null;
    notifyListeners();

    try {
      final functions = FirebaseFunctions.instanceFor(region: 'europe-west1');
      final callable = functions.httpsCallable(
        'syncSpotDisplayNames',
        options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
      );

      final result = await callable.call({'dryRun': dryRun});
      final data = result.data as Map<String, dynamic>?;

      _lastSyncSpotDisplayNamesResult = data;
      return data;
    } catch (e, stackTrace) {
      _syncSpotDisplayNamesError = 'Failed to sync spot display names: $e';
      debugPrint('UserManagementService.syncSpotDisplayNames error: $e');
      debugPrint('$stackTrace');
      return null;
    } finally {
      _syncingSpotDisplayNames = false;
      notifyListeners();
    }
  }

  Future<int> _countDocuments(Query<Map<String, dynamic>> query) async {
    try {
      final aggregateSnapshot = await query.count().get();
      return aggregateSnapshot.count ?? 0;
    } on FirebaseException catch (e) {
      if (e.code == 'failed-precondition') {
        // Firestore requires an index; fall back to client-side count.
        final snapshot = await query.get();
        return snapshot.docs.length;
      }
      rethrow;
    }
  }
}
