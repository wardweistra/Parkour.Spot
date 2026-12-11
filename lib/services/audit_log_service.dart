import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/audit_log.dart';
import '../models/spot_check_in.dart';
import '../models/spot_training_plan.dart';
import '../utils/person_name.dart';

class AuditLogService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Log a spot edit with field changes
  Future<void> logSpotEdit({
    required String spotId,
    required String? userId,
    required String? userName,
    required Map<String, dynamic> changes,
    String? reportId,
    String? notes,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final meta = Map<String, dynamic>.from(metadata ?? {});
      if (notes != null && notes.isNotEmpty) {
        meta['notes'] = notes;
      }
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.spotEdit.toString().split('.').last,
        'spotId': spotId,
        'reportId': ?reportId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'changes': changes,
        if (meta.isNotEmpty) 'metadata': meta,
      });
    } catch (e) {
      debugPrint('Error logging spot edit: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Log when a spot is marked as duplicate
  Future<void> logSpotMarkedAsDuplicate({
    required String spotId,
    required String originalSpotId,
    required String? userId,
    required String? userName,
    bool transferPhotos = false,
    bool transferYoutubeLinks = false,
    bool overwriteName = false,
    bool overwriteDescription = false,
    bool overwriteLocation = false,
    bool overwriteSpotAttributes = false,
    String? reportId,
    String? notes,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.spotMarkedAsDuplicate
            .toString()
            .split('.')
            .last,
        'spotId': spotId,
        'reportId': ?reportId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'originalSpotId': originalSpotId,
          'transferPhotos': transferPhotos,
          'transferYoutubeLinks': transferYoutubeLinks,
          'overwriteName': overwriteName,
          'overwriteDescription': overwriteDescription,
          'overwriteLocation': overwriteLocation,
          'overwriteSpotAttributes': overwriteSpotAttributes,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      });
    } catch (e) {
      debugPrint('Error logging duplicate marking: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Get audit logs for a specific spot
  Future<List<AuditLog>> getAuditLogsForSpot(
    String spotId, {
    int limit = 100,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection('auditLog')
          .where('spotId', isEqualTo: spotId)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => AuditLog.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error getting audit logs for spot: $e');
      return [];
    }
  }

  /// Log when a spot is hidden or unhidden
  Future<void> logSpotHidden({
    required String spotId,
    required bool hidden,
    required String? userId,
    required String? userName,
    String? reportId,
    String? notes,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action':
            (hidden ? AuditLogAction.spotHidden : AuditLogAction.spotUnhidden)
                .toString()
                .split('.')
                .last,
        'spotId': spotId,
        'reportId': ?reportId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'hidden': hidden,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      });
    } catch (e) {
      debugPrint('Error logging spot hidden/unhidden: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Log when an event is marked as duplicate
  Future<void> logEventMarkedAsDuplicate({
    required String eventId,
    required String originalEventId,
    required String? userId,
    required String? userName,
    bool transferPhotos = false,
    bool transferLinkedSpots = false,
    bool overwriteTitle = false,
    bool overwriteDescription = false,
    bool overwriteLocation = false,
    bool overwriteSchedule = false,
    bool overwriteWebsite = false,
    bool transferParkourScoreIds = false,
    List<String> parkourScoreEventIdsAdded = const <String>[],
    String? reportId,
    String? notes,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.eventMarkedAsDuplicate
            .toString()
            .split('.')
            .last,
        'eventId': eventId,
        'reportId': ?reportId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'originalEventId': originalEventId,
          'transferPhotos': transferPhotos,
          'transferLinkedSpots': transferLinkedSpots,
          'overwriteTitle': overwriteTitle,
          'overwriteDescription': overwriteDescription,
          'overwriteLocation': overwriteLocation,
          'overwriteSchedule': overwriteSchedule,
          'overwriteWebsite': overwriteWebsite,
          'transferParkourScoreIds': transferParkourScoreIds,
          if (parkourScoreEventIdsAdded.isNotEmpty)
            'parkourScoreEventIdsAdded': parkourScoreEventIdsAdded,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      });
    } catch (e) {
      debugPrint('Error logging event duplicate marking: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  Future<void> logEventDuplicateChangesReviewed({
    required String eventId,
    required String originalEventId,
    required bool applied,
    required String? userId,
    required String? userName,
    bool transferPhotos = false,
    bool transferLinkedSpots = false,
    bool overwriteTitle = false,
    bool overwriteDescription = false,
    bool overwriteLocation = false,
    bool overwriteSchedule = false,
    bool overwriteWebsite = false,
    bool transferParkourScoreIds = false,
    List<String> parkourScoreEventIdsAdded = const <String>[],
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action':
            (applied
                    ? AuditLogAction.eventDuplicateChangesApplied
                    : AuditLogAction.eventDuplicateChangesDismissed)
                .toString()
                .split('.')
                .last,
        'eventId': eventId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'originalEventId': originalEventId,
          if (applied) ...{
            'transferPhotos': transferPhotos,
            'transferLinkedSpots': transferLinkedSpots,
            'overwriteTitle': overwriteTitle,
            'overwriteDescription': overwriteDescription,
            'overwriteLocation': overwriteLocation,
            'overwriteSchedule': overwriteSchedule,
            'overwriteWebsite': overwriteWebsite,
            'transferParkourScoreIds': transferParkourScoreIds,
            if (parkourScoreEventIdsAdded.isNotEmpty)
              'parkourScoreEventIdsAdded': parkourScoreEventIdsAdded,
          },
        },
      });
    } catch (e) {
      debugPrint('Error logging event duplicate change review: $e');
    }
  }

  Future<void> logSpotDuplicateChangesReviewed({
    required String spotId,
    required String originalSpotId,
    required bool applied,
    required String? userId,
    required String? userName,
    bool transferPhotos = false,
    bool transferYoutubeLinks = false,
    bool overwriteName = false,
    bool overwriteDescription = false,
    bool overwriteLocation = false,
    bool overwriteSpotAttributes = false,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action':
            (applied
                    ? AuditLogAction.spotDuplicateChangesApplied
                    : AuditLogAction.spotDuplicateChangesDismissed)
                .toString()
                .split('.')
                .last,
        'spotId': spotId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'originalSpotId': originalSpotId,
          if (applied) ...{
            'transferPhotos': transferPhotos,
            'transferYoutubeLinks': transferYoutubeLinks,
            'overwriteName': overwriteName,
            'overwriteDescription': overwriteDescription,
            'overwriteLocation': overwriteLocation,
            'overwriteSpotAttributes': overwriteSpotAttributes,
          },
        },
      });
    } catch (e) {
      debugPrint('Error logging spot duplicate change review: $e');
    }
  }

  /// Log when an event is hidden or unhidden
  Future<void> logEventHidden({
    required String eventId,
    required bool hidden,
    required String? userId,
    required String? userName,
    String? reportId,
    String? notes,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action':
            (hidden ? AuditLogAction.eventHidden : AuditLogAction.eventUnhidden)
                .toString()
                .split('.')
                .last,
        'eventId': eventId,
        'reportId': ?reportId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'hidden': hidden,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      });
    } catch (e) {
      debugPrint('Error logging event hidden/unhidden: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Get audit logs for a specific user
  Future<List<AuditLog>> getAuditLogsForUser(
    String userId, {
    int limit = 100,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection('auditLog')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => AuditLog.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error getting audit logs for user: $e');
      return [];
    }
  }

  /// Log when a spot report status is changed
  Future<void> logSpotReportStatusChange({
    required String reportId,
    required String spotId,
    required String oldStatus,
    required String newStatus,
    required String? userId,
    required String? userName,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.spotReportStatusChange
            .toString()
            .split('.')
            .last,
        'reportId': reportId,
        'spotId': spotId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'changes': {
          'status': {'from': oldStatus, 'to': newStatus},
        },
      });
    } catch (e) {
      debugPrint('Error logging spot report status change: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Log when an admin deletes someone's rating.
  ///
  /// [userId]/[userName] are the admin (audit actor). The rater goes in
  /// `metadata.rater`; account deletion clears `metadata.rater.userName`.
  /// [ratingSpotIds] are the listings the rating was removed from (this spot
  /// and its duplicates).
  Future<void> logRatingDelete({
    required String spotId,
    required String? userId,
    required String? userName,
    required String raterUserId,
    required String? raterUserName,
    required double score,
    required List<String> ratingSpotIds,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.ratingDelete.name,
        'spotId': spotId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'rater': {'userId': raterUserId, 'userName': raterUserName},
          'score': score,
          'ratingSpotIds': ratingSpotIds,
        },
      });
    } catch (e) {
      debugPrint('Error logging rating delete: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Log when an admin deletes someone's check-in.
  ///
  /// [userId]/[userName] are the admin (audit actor). The person who checked
  /// in goes in `metadata.owner`; account deletion clears its `userName` and
  /// the `comment`.
  Future<void> logCheckInDelete({
    required String spotId,
    required String? userId,
    required String? userName,
    required SpotCheckIn checkIn,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.checkInDelete.name,
        'spotId': spotId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'checkInId': checkIn.id,
          'owner': {
            'userId': checkIn.userId,
            'userName': knownPersonName(checkIn.displayName),
          },
          'checkedInAt': Timestamp.fromDate(checkIn.checkedInAt),
          'expectedEndAt': Timestamp.fromDate(checkIn.expectedEndAt),
          'comment': ?_nonEmpty(checkIn.comment),
        },
      });
    } catch (e) {
      debugPrint('Error logging check-in delete: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Log when an admin deletes someone's training plan. Same shape as
  /// [logCheckInDelete].
  Future<void> logTrainingPlanDelete({
    required String spotId,
    required String? userId,
    required String? userName,
    required SpotTrainingPlan plan,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.trainingPlanDelete.name,
        'spotId': spotId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'trainingPlanId': plan.id,
          'owner': {
            'userId': plan.userId,
            'userName': knownPersonName(plan.displayName),
          },
          'plannedStartAt': Timestamp.fromDate(plan.plannedStartAt),
          'plannedEndAt': Timestamp.fromDate(plan.plannedEndAt),
          'comment': ?_nonEmpty(plan.comment),
        },
      });
    } catch (e) {
      debugPrint('Error logging training plan delete: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Log when an admin removes someone's Going / Interested RSVP.
  ///
  /// [eventId] is the event whose roster showed them (the native listing).
  /// The person goes in `metadata.owner`, as for [logCheckInDelete], so
  /// account deletion clears their name. [eventInterestEventIds] are the
  /// listings their RSVP was removed from.
  Future<void> logEventInterestDelete({
    required String eventId,
    required String? userId,
    required String? userName,
    required String ownerUserId,
    required String? ownerUserName,
    required String status,
    required List<String> eventInterestEventIds,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.eventInterestDelete.name,
        'eventId': eventId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'owner': {
            'userId': ownerUserId,
            'userName': knownPersonName(ownerUserName),
          },
          'status': status,
          'eventInterestEventIds': eventInterestEventIds,
        },
      });
    } catch (e) {
      debugPrint('Error logging event interest delete: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Log when a spot is deleted
  Future<void> logSpotDelete({
    required String spotId,
    required String? userId,
    required String? userName,
    String? reportId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.spotDelete.toString().split('.').last,
        'spotId': spotId,
        'reportId': ?reportId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': ?metadata,
      });
    } catch (e) {
      debugPrint('Error logging spot delete: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Log when photos are added to a spot.
  ///
  /// [userId]/[userName] are the approving moderator (audit actor).
  /// [contributorUserId]/[contributorUserName] are the suggester credited in
  /// the community feed; omit for guest suggestions.
  Future<void> logPhotoAdded({
    required String spotId,
    required List<String> photoUrls,
    required String? userId,
    required String? userName,
    String? contributorUserId,
    String? contributorUserName,
    String? reportId,
    List<String>? originalPhotoUrls,
    String? notes,
  }) async {
    try {
      final normalizedContributorUserId = contributorUserId?.trim();
      final hasContributor =
          normalizedContributorUserId != null &&
          normalizedContributorUserId.isNotEmpty;
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.photoAdded.toString().split('.').last,
        'spotId': spotId,
        'reportId': ?reportId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'photoUrls': photoUrls,
          'originalPhotoUrls': ?originalPhotoUrls,
          if (hasContributor)
            'contributor': {
              'userId': normalizedContributorUserId,
              'userName': ?contributorUserName?.trim(),
            },
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      });
    } catch (e) {
      debugPrint('Error logging photo addition: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  /// Log when photo suggestions are rejected
  Future<void> logPhotoRejected({
    required String spotId,
    required String reportId,
    required List<String> originalPhotoUrls,
    required List<String> rejectedPhotoUrls,
    required String? userId,
    required String? userName,
    String? notes,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.photoRejected.toString().split('.').last,
        'spotId': spotId,
        'reportId': reportId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {
          'originalPhotoUrls': originalPhotoUrls,
          'rejectedPhotoUrls': rejectedPhotoUrls,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      });
    } catch (e) {
      debugPrint('Error logging photo rejection: $e');
      // Don't throw - audit logging should not break the main operation
    }
  }

  Future<void> logEventCreate({
    required String eventId,
    String? userId,
    String? userName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.eventCreate.toString().split('.').last,
        'eventId': eventId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': ?metadata,
      });
    } catch (e) {
      debugPrint('Error logging event create: $e');
    }
  }

  Future<void> logEventEdit({
    required String eventId,
    required Map<String, dynamic> changes,
    String? userId,
    String? userName,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.eventEdit.toString().split('.').last,
        'eventId': eventId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'changes': changes,
      });
    } catch (e) {
      debugPrint('Error logging event edit: $e');
    }
  }

  Future<void> logEventReportStatusChange({
    required String reportId,
    required String eventId,
    required String oldStatus,
    required String newStatus,
    String? userId,
    String? userName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.eventReportStatusChange
            .toString()
            .split('.')
            .last,
        'reportId': reportId,
        'eventId': eventId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'changes': {
          'status': {'from': oldStatus, 'to': newStatus},
        },
        'metadata': ?metadata,
      });
    } catch (e) {
      debugPrint('Error logging event report status change: $e');
    }
  }

  Future<void> logEventDuplicateCleared({
    required String eventId,
    String? userId,
    String? userName,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.eventDuplicateCleared
            .toString()
            .split('.')
            .last,
        'eventId': eventId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error logging event duplicate cleared: $e');
    }
  }

  Future<void> logUserModeratorChanged({
    required String targetUserId,
    required bool isModerator,
    String? userId,
    String? userName,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.userModeratorChanged
            .toString()
            .split('.')
            .last,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': {'targetUserId': targetUserId, 'isModerator': isModerator},
      });
    } catch (e) {
      debugPrint('Error logging user moderator change: $e');
    }
  }

  Future<void> logSpotListCreate({
    required String listId,
    String? userId,
    String? userName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.spotListCreate.toString().split('.').last,
        'listId': listId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': ?metadata,
      });
    } catch (e) {
      debugPrint('Error logging spot list create: $e');
    }
  }

  Future<void> logSpotListEdit({
    required String listId,
    required Map<String, dynamic> changes,
    String? userId,
    String? userName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.spotListEdit.toString().split('.').last,
        'listId': listId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'changes': changes,
        'metadata': ?metadata,
      });
    } catch (e) {
      debugPrint('Error logging spot list edit: $e');
    }
  }

  Future<void> logSpotListDelete({
    required String listId,
    String? userId,
    String? userName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.spotListDelete.toString().split('.').last,
        'listId': listId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'metadata': ?metadata,
      });
    } catch (e) {
      debugPrint('Error logging spot list delete: $e');
    }
  }

  Future<void> logSpotListFeatured({
    required String listId,
    required bool featured,
    String? userId,
    String? userName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection('auditLog').add({
        'action': AuditLogAction.spotListFeatured.toString().split('.').last,
        'listId': listId,
        'userId': userId,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'changes': {
          'featured': {'from': !featured, 'to': featured},
        },
        'metadata': ?metadata,
      });
    } catch (e) {
      debugPrint('Error logging spot list featured: $e');
    }
  }
}
