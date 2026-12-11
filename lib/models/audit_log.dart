import 'package:cloud_firestore/cloud_firestore.dart';

enum AuditLogAction {
  spotEdit,
  spotMarkedAsDuplicate,
  spotHidden,
  spotUnhidden,
  eventMarkedAsDuplicate,
  eventDuplicateClusterResolved,
  eventDuplicateChangesApplied,
  eventDuplicateChangesDismissed,
  spotDuplicateChangesApplied,
  spotDuplicateChangesDismissed,
  eventHidden,
  eventUnhidden,
  spotReportStatusChange,
  spotDelete,
  spotSourceSync,
  eventSourceSync,
  photoAdded,
  photoRejected,
  eventCreate,
  eventEdit,
  eventReportStatusChange,
  eventDuplicateCleared,
  userModeratorChanged,
  userAdminChanged,
  syncSourceCreate,
  syncSourceUpdate,
  syncSourceDelete,
  eventSyncSourceCreate,
  eventSyncSourceUpdate,
  eventSyncSourceDelete,
  apiClientCreate,
  apiClientUpdate,
  apiClientDelete,
  spotListCreate,
  spotListEdit,
  spotListDelete,
  spotListFeatured,
  ratingDelete,
  checkInDelete,
  trainingPlanDelete,
  eventInterestDelete,
}

class AuditLog {
  final String? id;
  final AuditLogAction action;
  final String? spotId;
  final String? eventId;
  final String? listId;
  final String? reportId; // Optional report ID for spot report-related actions
  final String? userId;
  final String? userName;
  final DateTime timestamp;
  final Map<String, dynamic>?
  changes; // Field changes: {field: {from: value, to: value}}
  final Map<String, dynamic>?
  metadata; // Additional metadata (e.g., originalSpotId for duplicates)

  AuditLog({
    this.id,
    required this.action,
    this.spotId,
    this.eventId,
    this.listId,
    this.reportId,
    this.userId,
    this.userName,
    required this.timestamp,
    this.changes,
    this.metadata,
  });

  factory AuditLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AuditLog(
      id: doc.id,
      action: AuditLogAction.values.firstWhere(
        (e) => e.toString().split('.').last == data['action'],
        orElse: () => AuditLogAction.spotEdit,
      ),
      spotId: data['spotId'] as String?,
      eventId: data['eventId'] as String?,
      listId: data['listId'] as String?,
      reportId: data['reportId'] as String?,
      userId: data['userId'] as String?,
      userName: data['userName'] as String?,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      changes: data['changes'] as Map<String, dynamic>?,
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'action': action.toString().split('.').last,
      if (spotId != null) 'spotId': spotId,
      if (eventId != null) 'eventId': eventId,
      if (listId != null) 'listId': listId,
      if (reportId != null) 'reportId': reportId,
      'userId': userId,
      'userName': userName,
      'timestamp': Timestamp.fromDate(timestamp),
      if (changes != null) 'changes': changes,
      if (metadata != null) 'metadata': metadata,
    };
  }
}
