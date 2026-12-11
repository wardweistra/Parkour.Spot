import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/audit_log.dart';
import 'package:parkour_spot/models/audit_log_entry.dart';
import 'package:parkour_spot/utils/audit_log_feed.dart';

void main() {
  group('auditLogCategoryForAction', () {
    test('maps sync actions', () {
      expect(
        auditLogCategoryForAction(AuditLogAction.spotSourceSync),
        AuditLogCategory.spotSyncs,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.eventSourceSync),
        AuditLogCategory.eventSyncs,
      );
    });

    test('maps failed syncs to sync chips', () {
      expect(
        auditLogCategoryForAction(AuditLogAction.spotSourceSync),
        AuditLogCategory.spotSyncs,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.eventSourceSync),
        AuditLogCategory.eventSyncs,
      );
    });

    test('maps community activity actions', () {
      expect(
        auditLogCategoryForAction(AuditLogAction.eventCreate),
        AuditLogCategory.communityActivity,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.spotListCreate),
        AuditLogCategory.communityActivity,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.spotListEdit),
        AuditLogCategory.communityActivity,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.spotListDelete),
        AuditLogCategory.communityActivity,
      );
    });

    test('maps moderator actions', () {
      expect(
        auditLogCategoryForAction(AuditLogAction.spotEdit),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.photoAdded),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.spotDelete),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.eventEdit),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.eventReportStatusChange),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.eventDuplicateCleared),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.ratingDelete),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.checkInDelete),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.trainingPlanDelete),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.eventInterestDelete),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.userModeratorChanged),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.userAdminChanged),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.syncSourceCreate),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.eventSyncSourceDelete),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.apiClientCreate),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.apiClientUpdate),
        AuditLogCategory.moderatorActions,
      );
      expect(
        auditLogCategoryForAction(AuditLogAction.apiClientDelete),
        AuditLogCategory.moderatorActions,
      );
    });
  });

  group('auditLogCategoryForEntry', () {
    test('maps community activity by entry type', () {
      final entry = AuditLogEntry(
        type: AuditLogEntryType.spotCreation,
        timestamp: DateTime(2026, 1, 1),
      );
      expect(
        auditLogCategoryForEntry(entry),
        AuditLogCategory.communityActivity,
      );
    });

    test('maps audit actions from metadata', () {
      final entry = AuditLogEntry(
        type: AuditLogEntryType.auditLogAction,
        timestamp: DateTime(2026, 1, 1),
        metadata: {'action': 'AuditLogAction.spotSourceSync'},
      );
      expect(auditLogCategoryForEntry(entry), AuditLogCategory.spotSyncs);
    });
  });

  group('filterAuditLogEntriesByCategories', () {
    final entries = [
      AuditLogEntry(
        type: AuditLogEntryType.spotCreation,
        timestamp: DateTime(2026, 1, 3),
        title: 'Spot',
      ),
      AuditLogEntry(
        type: AuditLogEntryType.auditLogAction,
        timestamp: DateTime(2026, 1, 2),
        title: 'Sync',
        metadata: {'action': 'spotSourceSync'},
      ),
      AuditLogEntry(
        type: AuditLogEntryType.auditLogAction,
        timestamp: DateTime(2026, 1, 1),
        title: 'Edit',
        metadata: {'action': 'AuditLogAction.spotEdit'},
      ),
    ];

    test('keeps only selected categories', () {
      final filtered = filterAuditLogEntriesByCategories(entries, {
        AuditLogCategory.spotSyncs,
      });
      expect(filtered, hasLength(1));
      expect(filtered.single.title, 'Sync');
    });

    test('empty selection yields empty list', () {
      expect(filterAuditLogEntriesByCategories(entries, {}), isEmpty);
    });

    test('default all categories keeps everything', () {
      final filtered = filterAuditLogEntriesByCategories(
        entries,
        defaultSelectedAuditLogCategories(),
      );
      expect(filtered, hasLength(3));
    });
  });

  group('extend date window', () {
    final range = DateTimeRange(
      start: DateTime.utc(2026, 9, 30, 12),
      end: DateTime.utc(2026, 10, 1, 12),
    );

    test('extend older subtracts 24 hours from start', () {
      final extended = extendAuditLogRangeOlder(range);
      expect(extended.start, DateTime.utc(2026, 9, 29, 12));
      expect(extended.end, range.end);
    });

    test('extend newer adds 24 hours but caps at now', () {
      final now = DateTime.utc(2026, 10, 1, 18);
      final extended = extendAuditLogRangeNewer(range, now: now);
      expect(extended.start, range.start);
      expect(extended.end, now);
    });

    test('extend newer uncapped when within step of now', () {
      final now = DateTime.utc(2026, 10, 3, 12);
      final extended = extendAuditLogRangeNewer(range, now: now);
      expect(extended.end, DateTime.utc(2026, 10, 2, 12));
    });

    test('canExtendAuditLogRangeNewer respects epsilon', () {
      final now = DateTime.utc(2026, 10, 1, 12, 0, 30);
      expect(canExtendAuditLogRangeNewer(range, now: now), isFalse);
      expect(
        canExtendAuditLogRangeNewer(range, now: DateTime.utc(2026, 10, 1, 13)),
        isTrue,
      );
    });
  });

  group('syncRunIdFromAuditLogEntry', () {
    test('reads nested metadata.runId', () {
      final entry = AuditLogEntry(
        type: AuditLogEntryType.auditLogAction,
        timestamp: DateTime(2026, 1, 1),
        metadata: {
          'action': 'AuditLogAction.spotSourceSync',
          'metadata': {'runId': ' run-123 ', 'sourceId': 's1'},
        },
      );
      expect(syncRunIdFromAuditLogEntry(entry), 'run-123');
    });

    test('reads runId from failed sync metadata', () {
      final entry = AuditLogEntry(
        type: AuditLogEntryType.auditLogAction,
        timestamp: DateTime(2026, 1, 1),
        metadata: {
          'action': 'AuditLogAction.spotSourceSync',
          'metadata': {
            'runId': 'run-fail-1',
            'status': 'failed',
            'errorMessage': 'timeout',
          },
        },
      );
      expect(syncRunIdFromAuditLogEntry(entry), 'run-fail-1');
    });

    test('returns null when missing', () {
      final entry = AuditLogEntry(
        type: AuditLogEntryType.spotCreation,
        timestamp: DateTime(2026, 1, 1),
      );
      expect(syncRunIdFromAuditLogEntry(entry), isNull);
    });
  });

  group('ratingDeleteAuditDetails', () {
    test('names the rater and score', () {
      expect(
        ratingDeleteAuditDetails({
          'rater': {'userId': 'u1', 'userName': 'Ann'},
          'score': 3.5,
          'ratingSpotIds': ['s1'],
        }),
        'Rater: Ann (u1)\nScore: 3.5 ★',
      );
    });

    test('lists listings when removed from duplicates too', () {
      expect(
        ratingDeleteAuditDetails({
          'rater': {'userId': 'u1', 'userName': null},
          'score': 4,
          'ratingSpotIds': ['s1', 's2'],
        }),
        'Rater: unknown name (u1)\nScore: 4 ★\n'
        'Removed from listings: s1, s2',
      );
    });

    test('copes with missing metadata', () {
      expect(ratingDeleteAuditDetails(null), 'Rater: unknown name');
    });
  });

  group('communityPresenceDeleteAuditDetails', () {
    test('names the person, time window and comment of a check-in', () {
      expect(
        communityPresenceDeleteAuditDetails({
          'owner': {'userId': 'u1', 'userName': 'Ann'},
          'checkedInAt': Timestamp.fromDate(DateTime(2026, 12, 11, 18)),
          'expectedEndAt': Timestamp.fromDate(DateTime(2026, 12, 11, 19, 30)),
          'comment': 'Bring chalk',
        }),
        'By: Ann (u1)\nTime: 2026-12-11 18:00 – 2026-12-11 19:30\n'
        'Comment: Bring chalk',
      );
    });

    test('reads a training plan window, after account deletion', () {
      expect(
        communityPresenceDeleteAuditDetails({
          'owner': {'userId': 'u1', 'userName': null},
          'plannedStartAt': Timestamp.fromDate(DateTime(2026, 12, 12, 10)),
          'plannedEndAt': Timestamp.fromDate(DateTime(2026, 12, 12, 11)),
          'comment': null,
        }),
        'By: unknown name (u1)\nTime: 2026-12-12 10:00 – 2026-12-12 11:00',
      );
    });

    test('copes with missing metadata', () {
      expect(communityPresenceDeleteAuditDetails(null), 'By: unknown name');
    });
  });

  group('eventInterestDeleteAuditDetails', () {
    test('names the person and their RSVP', () {
      expect(
        eventInterestDeleteAuditDetails({
          'owner': {'userId': 'u1', 'userName': 'Ann'},
          'status': 'going',
          'eventInterestEventIds': ['e1'],
        }),
        'By: Ann (u1)\nRSVP: Going',
      );
    });

    test('lists listings when removed from duplicates too', () {
      expect(
        eventInterestDeleteAuditDetails({
          'owner': {'userId': 'u1', 'userName': null},
          'status': 'interested',
          'eventInterestEventIds': ['e1', 'e2'],
        }),
        'By: unknown name (u1)\nRSVP: Interested\n'
        'Removed from listings: e1, e2',
      );
    });

    test('copes with missing metadata', () {
      expect(eventInterestDeleteAuditDetails(null), 'By: unknown name');
    });
  });
}
