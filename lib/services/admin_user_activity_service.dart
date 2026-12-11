import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event_interest.dart';
import '../models/parkour_event.dart';
import '../models/rating.dart';
import '../models/spot.dart';
import '../models/spot_check_in.dart';
import '../models/spot_training_plan.dart';
import '../utils/spots_added_by_user.dart';

/// How far back public check-ins stay in the community activity stream.
///
/// Mirrors `PAST_ACTIVITY_RETENTION_MS` in `functions/lib/community-activity.js`
/// so the admin user page lists the same check-ins other people can see.
const Duration adminRecentCheckInWindow = Duration(days: 90);

/// One of the user's ratings, with the rated spot's name when it still exists.
class AdminUserRating {
  const AdminUserRating({required this.rating, this.spotName});

  final Rating rating;

  /// Null when the spot was deleted or has no name.
  final String? spotName;

  /// Last time the score was set: the edit time, or else the first rating.
  DateTime? get ratedAt => rating.updatedAt ?? rating.createdAt;
}

/// One of the user's event RSVPs, with the event when it still exists.
class AdminUserEventRsvp {
  const AdminUserEventRsvp({required this.interest, this.event});

  final EventInterest interest;

  /// Null when the event was deleted.
  final ParkourEvent? event;

  DateTime? get startAt => event?.startAt ?? interest.eventStartAt;

  /// Whether the event has not ended yet at [now].
  bool isUpcomingAt(DateTime now) {
    final end = event?.endAt ?? startAt;
    if (end == null) return false;
    return !end.isBefore(now);
  }
}

/// Events the user created, split by whether the event is still to come.
class AdminUserEvents {
  const AdminUserEvents({required this.upcoming, required this.past});

  /// Events that have not ended, soonest first.
  final List<ParkourEvent> upcoming;

  /// Events that ended, most recent first.
  final List<ParkourEvent> past;

  int get length => upcoming.length + past.length;
  bool get isEmpty => length == 0;

  /// Splits [events] on their end (or start) and sorts each side for reading.
  factory AdminUserEvents.partition(List<ParkourEvent> events, DateTime now) {
    final upcoming = <ParkourEvent>[];
    final past = <ParkourEvent>[];
    for (final event in events) {
      final end = event.endAt ?? event.startAt;
      (end.isBefore(now) ? past : upcoming).add(event);
    }
    upcoming.sort((a, b) => a.startAt.compareTo(b.startAt));
    past.sort((a, b) => b.startAt.compareTo(a.startAt));
    return AdminUserEvents(upcoming: upcoming, past: past);
  }
}

/// Public check-ins and training plans that other people can see right now.
class AdminUserSessions {
  const AdminUserSessions({
    required this.upcomingPlans,
    required this.recentCheckIns,
  });

  /// Public plans that have not ended, soonest first.
  final List<SpotTrainingPlan> upcomingPlans;

  /// Public check-ins from the last [adminRecentCheckInWindow], newest first.
  final List<SpotCheckIn> recentCheckIns;

  bool get isEmpty => upcomingPlans.isEmpty && recentCheckIns.isEmpty;
}

/// Event RSVPs split by whether the event is still to come.
class AdminUserRsvps {
  const AdminUserRsvps({required this.upcoming, required this.past});

  /// Events that have not ended, soonest first.
  final List<AdminUserEventRsvp> upcoming;

  /// Events that ended, most recent first.
  final List<AdminUserEventRsvp> past;

  int get length => upcoming.length + past.length;
  bool get isEmpty => length == 0;

  /// Splits [rsvps] around [now] and sorts each side for reading.
  factory AdminUserRsvps.partition(
    List<AdminUserEventRsvp> rsvps,
    DateTime now,
  ) {
    final upcoming = <AdminUserEventRsvp>[];
    final past = <AdminUserEventRsvp>[];
    for (final rsvp in rsvps) {
      (rsvp.isUpcomingAt(now) ? upcoming : past).add(rsvp);
    }
    int byStart(AdminUserEventRsvp a, AdminUserEventRsvp b) {
      final aStart = a.startAt;
      final bStart = b.startAt;
      if (aStart == null && bStart == null) return 0;
      if (aStart == null) return 1;
      if (bStart == null) return -1;
      return aStart.compareTo(bStart);
    }

    upcoming.sort(byStart);
    past.sort((a, b) => byStart(b, a));
    return AdminUserRsvps(upcoming: upcoming, past: past);
  }
}

/// Reads one user's ratings, public sessions and event RSVPs for admins.
class AdminUserActivityService {
  AdminUserActivityService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Firestore `whereIn` accepts at most 30 values.
  static const int _whereInLimit = 30;

  /// Spots the user added, newest first. Excludes Create native copies, as
  /// the "Spots created" count and the profile's added-spots list do.
  Future<List<Spot>> fetchCreatedSpots(String userId) async {
    final snapshot = await _firestore
        .collection('spots')
        .where('createdBy', isEqualTo: userId)
        .get();
    return sortSpotsAddedByUser(
      snapshot.docs
          .map(Spot.fromFirestore)
          .where((spot) => isSpotAddedByUser(spot, userId)),
    );
  }

  /// Events the user added, excluding Create native copies made by staff.
  Future<AdminUserEvents> fetchCreatedEvents(
    String userId, {
    DateTime? now,
  }) async {
    final snapshot = await _firestore
        .collection('events')
        .where('createdBy', isEqualTo: userId)
        .get();
    final events = snapshot.docs
        .map(ParkourEvent.fromFirestore)
        .where((event) => !event.createdFromCreateNative)
        .toList();
    return AdminUserEvents.partition(events, now ?? DateTime.now());
  }

  /// All of the user's ratings, most recently rated first.
  Future<List<AdminUserRating>> fetchRatings(String userId) async {
    final snapshot = await _firestore
        .collection('ratings')
        .where('userId', isEqualTo: userId)
        .get();
    final ratings = snapshot.docs.map(Rating.fromFirestore).toList();
    final names = await _fetchSpotNames(ratings.map((r) => r.spotId));
    final entries = [
      for (final rating in ratings)
        AdminUserRating(rating: rating, spotName: names[rating.spotId]),
    ];
    entries.sort((a, b) {
      final aAt = a.ratedAt;
      final bAt = b.ratedAt;
      if (aAt == null && bAt == null) return 0;
      if (aAt == null) return 1;
      if (bAt == null) return -1;
      return bAt.compareTo(aAt);
    });
    return entries;
  }

  /// Public training plans that have not ended and public check-ins from the
  /// last [adminRecentCheckInWindow]: what spot pages and the community
  /// activity stream show about this user.
  Future<AdminUserSessions> fetchPublicSessions(
    String userId, {
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final results = await Future.wait([
      _firestore
          .collection('spotTrainingPlans')
          .where('userId', isEqualTo: userId)
          .where('isPrivate', isEqualTo: false)
          .where('plannedEndAt', isGreaterThanOrEqualTo: Timestamp.fromDate(at))
          .orderBy('plannedEndAt')
          .get(),
      _firestore
          .collection('spotCheckIns')
          .where('userId', isEqualTo: userId)
          .where('isPrivate', isEqualTo: false)
          .where(
            'checkedInAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(
              at.subtract(adminRecentCheckInWindow),
            ),
          )
          .orderBy('checkedInAt', descending: true)
          .get(),
    ]);

    final plans = results[0].docs.map(SpotTrainingPlan.fromFirestore).toList()
      ..sort((a, b) => a.plannedStartAt.compareTo(b.plannedStartAt));
    final checkIns = results[1].docs.map(SpotCheckIn.fromFirestore).toList();

    // Older documents may lack the denormalized spot name.
    final missing = <String>{
      for (final p in plans)
        if (_isBlank(p.spotName)) p.spotId,
      for (final c in checkIns)
        if (_isBlank(c.spotName)) c.spotId,
    };
    if (missing.isEmpty) {
      return AdminUserSessions(upcomingPlans: plans, recentCheckIns: checkIns);
    }
    final names = await _fetchSpotNames(missing);
    return AdminUserSessions(
      upcomingPlans: [
        for (final p in plans)
          _isBlank(p.spotName) ? _planWithName(p, names[p.spotId]) : p,
      ],
      recentCheckIns: [
        for (final c in checkIns)
          _isBlank(c.spotName) ? _checkInWithName(c, names[c.spotId]) : c,
      ],
    );
  }

  /// Every Going / Interested RSVP, split into upcoming and past events.
  Future<AdminUserRsvps> fetchEventRsvps(String userId, {DateTime? now}) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('eventInterests')
        .get();
    final interests = snapshot.docs
        .map((doc) => EventInterest.fromFirestore(doc, userId: userId))
        .toList();
    final events = await _fetchEvents(interests.map((i) => i.eventId));
    return AdminUserRsvps.partition([
      for (final interest in interests)
        AdminUserEventRsvp(interest: interest, event: events[interest.eventId]),
    ], now ?? DateTime.now());
  }

  Future<Map<String, String>> _fetchSpotNames(Iterable<String> spotIds) async {
    final names = <String, String>{};
    for (final chunk in _chunks(spotIds)) {
      final snapshot = await _firestore
          .collection('spots')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      for (final doc in snapshot.docs) {
        final name = (doc.data()['name'] as String?)?.trim();
        if (name != null && name.isNotEmpty) names[doc.id] = name;
      }
    }
    return names;
  }

  Future<Map<String, ParkourEvent>> _fetchEvents(
    Iterable<String> eventIds,
  ) async {
    final events = <String, ParkourEvent>{};
    for (final chunk in _chunks(eventIds)) {
      final snapshot = await _firestore
          .collection('events')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      for (final doc in snapshot.docs) {
        events[doc.id] = ParkourEvent.fromFirestore(doc);
      }
    }
    return events;
  }

  static Iterable<List<String>> _chunks(Iterable<String> ids) sync* {
    final unique = ids.where((id) => id.isNotEmpty).toSet().toList();
    for (var i = 0; i < unique.length; i += _whereInLimit) {
      yield unique.sublist(
        i,
        i + _whereInLimit > unique.length ? unique.length : i + _whereInLimit,
      );
    }
  }

  static bool _isBlank(String? value) => value == null || value.trim().isEmpty;

  static SpotTrainingPlan _planWithName(SpotTrainingPlan p, String? name) {
    return SpotTrainingPlan(
      id: p.id,
      userId: p.userId,
      spotId: p.spotId,
      plannedStartAt: p.plannedStartAt,
      plannedEndAt: p.plannedEndAt,
      isPrivate: p.isPrivate,
      spotName: name,
      comment: p.comment,
      displayName: p.displayName,
      photoURL: p.photoURL,
      createdAt: p.createdAt,
    );
  }

  static SpotCheckIn _checkInWithName(SpotCheckIn c, String? name) {
    return SpotCheckIn(
      id: c.id,
      userId: c.userId,
      spotId: c.spotId,
      checkedInAt: c.checkedInAt,
      expectedEndAt: c.expectedEndAt,
      isPrivate: c.isPrivate,
      spotName: name,
      comment: c.comment,
      displayName: c.displayName,
      photoURL: c.photoURL,
      convertedFromTrainingPlanId: c.convertedFromTrainingPlanId,
      convertedPlanPlannedStartAt: c.convertedPlanPlannedStartAt,
      convertedPlanPlannedEndAt: c.convertedPlanPlannedEndAt,
      convertedPlanComment: c.convertedPlanComment,
      convertedPlanCreatedAt: c.convertedPlanCreatedAt,
    );
  }
}
