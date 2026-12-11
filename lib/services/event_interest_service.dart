import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/event_interest.dart';
import '../models/parkour_event.dart';
import '../utils/event_interest_utils.dart';
import 'audit_log_service.dart';
import 'auth_service.dart';

/// Reads and writes event RSVPs (`users/{uid}/eventInterests/{eventId}`).
class EventInterestService extends ChangeNotifier {
  EventInterestService(
    this._authService, {
    FirebaseFirestore? firestore,
    AuditLogService? auditLogService,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auditLogServiceOverride = auditLogService;

  final AuthService _authService;
  final FirebaseFirestore _firestore;
  final AuditLogService? _auditLogServiceOverride;
  AuditLogService? _defaultAuditLogService;

  /// Created on first use, so tests with a fake [FirebaseFirestore] don't need
  /// the default instance.
  AuditLogService get _auditLogService =>
      _auditLogServiceOverride ??
      (_defaultAuditLogService ??= AuditLogService());

  static const int _inQueryLimit = 30;

  String? _error;
  bool _isSaving = false;

  String? get error => _error;
  bool get isSaving => _isSaving;

  String? get _userId => _authService.currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? _interestsColFor(String userId) {
    if (userId.isEmpty) return null;
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('eventInterests');
  }

  DocumentReference<Map<String, dynamic>> _statsRef(String eventId) {
    return _firestore.collection('eventInterestStats').doc(eventId);
  }

  Stream<EventInterestStats> watchStats(String eventId) {
    final trimmed = eventId.trim();
    if (trimmed.isEmpty) {
      return Stream<EventInterestStats>.value(EventInterestStats.empty);
    }
    return _statsRef(trimmed).snapshots().map(EventInterestStats.fromFirestore);
  }

  /// Public people roster for [eventId] (native / canonical stats doc).
  ///
  /// Sorted Going first, then Interested; newest within each group first.
  Stream<List<EventInterestPerson>> watchPeople(String eventId) {
    final trimmed = eventId.trim();
    if (trimmed.isEmpty) {
      return Stream<List<EventInterestPerson>>.value(const []);
    }
    return _statsRef(trimmed).collection('people').snapshots().map((snap) {
      final people = snap.docs
          .map(EventInterestPerson.fromFirestore)
          .toList(growable: false);
      return sortedEventInterestPeople(people);
    });
  }

  Stream<EventInterest?> watchUserInterest(String eventId) {
    final userId = _userId;
    final trimmed = eventId.trim();
    final col = userId == null ? null : _interestsColFor(userId);
    if (userId == null || col == null || trimmed.isEmpty) {
      return Stream<EventInterest?>.value(null);
    }
    return col.doc(trimmed).snapshots().map((doc) {
      if (!doc.exists) return null;
      return EventInterest.fromFirestore(doc, userId: userId);
    });
  }

  /// Going-wins status across [clusterEventIds] for the signed-in user.
  Stream<EventInterestStatus?> watchClusterInterest(
    Iterable<String> clusterEventIds,
  ) {
    final userId = _userId;
    final col = userId == null ? null : _interestsColFor(userId);
    final ids = clusterEventIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet();
    if (userId == null || col == null || ids.isEmpty) {
      return Stream<EventInterestStatus?>.value(null);
    }
    return col.snapshots().map((snap) {
      final interests = snap.docs
          .where((doc) => ids.contains(doc.id))
          .map((doc) => EventInterest.fromFirestore(doc, userId: userId));
      return clusterEventInterestStatus(interests);
    });
  }

  /// Native event id plus every listing marked as a duplicate of it.
  Future<Set<String>> getInterestClusterIds(ParkourEvent event) async {
    final ids = eventInterestClusterIds(event: event);
    final nativeId = canonicalEventInterestEventId(event);
    if (nativeId == null) return ids;
    try {
      final snap = await _firestore
          .collection('events')
          .where('duplicateOf', isEqualTo: nativeId)
          .get();
      for (final doc in snap.docs) {
        final id = doc.id.trim();
        if (id.isNotEmpty) ids.add(id);
      }
    } catch (e, st) {
      debugPrint('EventInterestService.getInterestClusterIds: $e\n$st');
    }
    return ids;
  }

  /// Live list of the signed-in user's RSVPs (empty when signed out).
  Stream<List<EventInterest>> watchMyInterests() {
    final userId = _userId;
    final col = userId == null ? null : _interestsColFor(userId);
    if (userId == null || col == null) {
      return Stream<List<EventInterest>>.value(const []);
    }
    return col.snapshots().map(
      (snap) => snap.docs
          .map((doc) => EventInterest.fromFirestore(doc, userId: userId))
          .toList(growable: false),
    );
  }

  Future<List<EventInterest>> getMyInterests() async {
    final userId = _userId;
    final col = userId == null ? null : _interestsColFor(userId);
    if (userId == null || col == null) return const [];
    final snap = await col.get();
    return snap.docs
        .map((doc) => EventInterest.fromFirestore(doc, userId: userId))
        .toList(growable: false);
  }

  Future<Map<String, ParkourEvent>> getEventsByIds(Iterable<String> ids) async {
    final unique = ids
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    if (unique.isEmpty) return const {};

    final result = <String, ParkourEvent>{};
    for (var i = 0; i < unique.length; i += _inQueryLimit) {
      final end = (i + _inQueryLimit) < unique.length
          ? i + _inQueryLimit
          : unique.length;
      final chunk = unique.sublist(i, end);
      final snap = await _firestore
          .collection('events')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      for (final doc in snap.docs) {
        result[doc.id] = ParkourEvent.fromFirestore(doc);
      }
    }
    return result;
  }

  /// Sets or clears the signed-in user's interest. [status] null removes it.
  ///
  /// Writes to [eventId] (the listing being viewed). Sibling docs in
  /// [clusterEventIds] are deleted so the user is counted once in the cluster.
  Future<bool> setInterest({
    required String eventId,
    required EventInterestStatus? status,
    DateTime? eventStartAt,
    Iterable<String>? clusterEventIds,
  }) async {
    final userId = _userId;
    final trimmed = eventId.trim();
    final col = userId == null ? null : _interestsColFor(userId);
    if (userId == null || col == null) {
      _error = 'You must be logged in';
      notifyListeners();
      return false;
    }
    if (trimmed.isEmpty) {
      _error = 'Invalid event';
      notifyListeners();
      return false;
    }

    try {
      _isSaving = true;
      _error = null;
      notifyListeners();

      final toDelete = eventInterestIdsToDelete(
        listingEventId: trimmed,
        clusterEventIds: clusterEventIds ?? const <String>[],
        nextStatus: status,
      );
      final batch = _firestore.batch();
      if (status == null) {
        for (final id in toDelete) {
          batch.delete(col.doc(id));
        }
      } else {
        final ref = col.doc(trimmed);
        final existing = await ref.get();
        if (existing.exists) {
          batch.update(ref, {
            'status': status.wireValue,
            'updatedAt': FieldValue.serverTimestamp(),
            if (eventStartAt != null)
              'eventStartAt': Timestamp.fromDate(eventStartAt.toUtc()),
          });
        } else {
          batch.set(ref, {
            'userId': userId,
            'eventId': trimmed,
            'status': status.wireValue,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
            if (eventStartAt != null)
              'eventStartAt': Timestamp.fromDate(eventStartAt.toUtc()),
          });
        }
        for (final id in toDelete) {
          batch.delete(col.doc(id));
        }
      }
      await batch.commit();

      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e, st) {
      debugPrint('EventInterestService.setInterest: $e\n$st');
      _error = 'Could not update your interest';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  /// Admins: remove [person]'s RSVP from every listing in [clusterEventIds]
  /// (see firestore.rules) and record it in the audit log under
  /// [statsEventId], the event whose roster showed them. Totals and the
  /// roster update through the RSVP trigger.
  Future<bool> deleteInterestAsAdmin({
    required EventInterestPerson person,
    required String statsEventId,
    required Iterable<String> clusterEventIds,
  }) async {
    final admin = _authService.userProfile;
    final col = _interestsColFor(person.userId.trim());
    final ids = {
      statsEventId,
      ...clusterEventIds,
    }.map((id) => id.trim()).where((id) => id.isNotEmpty).toSet();
    if (admin == null || !admin.isAdmin || col == null || ids.isEmpty) {
      return false;
    }
    try {
      _error = null;
      final docs = await Future.wait(ids.map((id) => col.doc(id).get()));
      final existing = docs.where((doc) => doc.exists).toList();
      // Already gone (the roster lags the trigger): nothing to remove or log.
      if (existing.isEmpty) return true;
      final batch = _firestore.batch();
      for (final doc in existing) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      final status =
          clusterEventInterestStatus(
            existing.map(
              (doc) => EventInterest.fromFirestore(doc, userId: person.userId),
            ),
          ) ??
          person.status;
      await _auditLogService.logEventInterestDelete(
        eventId: statsEventId,
        userId: admin.id,
        userName: admin.displayName,
        ownerUserId: person.userId,
        ownerUserName: person.displayName,
        status: status.wireValue,
        eventInterestEventIds: existing.map((doc) => doc.id).toList(),
      );
      notifyListeners();
      return true;
    } catch (e, st) {
      debugPrint('EventInterestService.deleteInterestAsAdmin: $e\n$st');
      _error = 'Could not remove this RSVP';
      notifyListeners();
      return false;
    }
  }
}
