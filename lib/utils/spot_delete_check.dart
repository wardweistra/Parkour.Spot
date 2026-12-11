import '../models/spot_report.dart';

/// Status of a spot report a moderator has finished with. Every other status
/// ("New", "Reviewing", legacy values) is open.
const String spotReportDoneStatus = 'Done';

bool isOpenSpotReport(SpotReport report) =>
    report.status.trim() != spotReportDoneStatus;

/// What an admin's "Delete spot" dialog found linked to a spot.
///
/// Deleting is allowed only when the check ran ([failed] is false) and the
/// spot has no ratings, open reports, duplicates, check-ins, planned
/// sessions, spot lists, events, or people who marked it "Been here" or
/// "Want to visit". Reports marked Done are listed in the dialog but don't
/// block.
///
/// The counts come from the `getSpotDeleteBlockers` Cloud Function, which
/// also counts what's private to its owner (check-ins, sessions, lists,
/// "Been here" and "Want to visit").
class SpotDeleteCheck {
  const SpotDeleteCheck({
    required this.ratingsCount,
    required this.duplicateSpotsCount,
    this.checkInsCount = 0,
    this.trainingPlansCount = 0,
    this.spotListsCount = 0,
    this.eventsCount = 0,
    this.visitedCount = 0,
    this.wantToVisitCount = 0,
    required this.reports,
  }) : failed = false;

  /// The linked data couldn't be loaded: deleting is not allowed.
  const SpotDeleteCheck.failed()
    : ratingsCount = 0,
      duplicateSpotsCount = 0,
      checkInsCount = 0,
      trainingPlansCount = 0,
      spotListsCount = 0,
      eventsCount = 0,
      visitedCount = 0,
      wantToVisitCount = 0,
      reports = const [],
      failed = true;

  /// Reads the `counts` map returned by `getSpotDeleteBlockers`, or null when
  /// any count is missing.
  static SpotDeleteCheck? fromCounts(
    Object? counts, {
    required List<SpotReport> reports,
  }) {
    if (counts is! Map) return null;
    int? read(String key) {
      final value = counts[key];
      return value is num && value >= 0 ? value.toInt() : null;
    }

    final ratings = read('ratings');
    final duplicates = read('duplicateSpots');
    final checkIns = read('checkIns');
    final plans = read('trainingPlans');
    final lists = read('spotLists');
    final events = read('events');
    final visited = read('visited');
    final wantToVisit = read('wantToVisit');
    if (visited == null || wantToVisit == null) return null;
    if (ratings == null ||
        duplicates == null ||
        checkIns == null ||
        plans == null ||
        lists == null ||
        events == null) {
      return null;
    }
    return SpotDeleteCheck(
      ratingsCount: ratings,
      duplicateSpotsCount: duplicates,
      checkInsCount: checkIns,
      trainingPlansCount: plans,
      spotListsCount: lists,
      eventsCount: events,
      visitedCount: visited,
      wantToVisitCount: wantToVisit,
      reports: reports,
    );
  }

  final int ratingsCount;
  final int duplicateSpotsCount;
  final int checkInsCount;

  /// Planned sessions, past and upcoming.
  final int trainingPlansCount;
  final int spotListsCount;

  /// Events that link the spot, hidden and past ones included.
  final int eventsCount;

  /// People who marked the spot "Been here".
  final int visitedCount;

  /// People who marked the spot "Want to visit".
  final int wantToVisitCount;

  /// Reports about the spot, and duplicate reports that name it as the
  /// original, sorted by [sortSpotReportsForDeleteCheck].
  final List<SpotReport> reports;
  final bool failed;

  int get openReportsCount => reports.where(isOpenSpotReport).length;

  bool get hasBlockingLinks =>
      ratingsCount > 0 ||
      openReportsCount > 0 ||
      duplicateSpotsCount > 0 ||
      checkInsCount > 0 ||
      trainingPlansCount > 0 ||
      spotListsCount > 0 ||
      eventsCount > 0 ||
      visitedCount > 0 ||
      wantToVisitCount > 0;

  bool get canDelete => !failed && !hasBlockingLinks;
}

/// Merges report lists by id; open reports first, then newest first.
List<SpotReport> sortSpotReportsForDeleteCheck(Iterable<SpotReport> reports) {
  final byId = <String, SpotReport>{for (final r in reports) r.id: r};
  final list = byId.values.toList();
  list.sort((a, b) {
    final openA = isOpenSpotReport(a);
    final openB = isOpenSpotReport(b);
    if (openA != openB) return openA ? -1 : 1;
    final timeA = a.createdAt?.millisecondsSinceEpoch ?? 0;
    final timeB = b.createdAt?.millisecondsSinceEpoch ?? 0;
    return timeB.compareTo(timeA);
  });
  return list;
}
