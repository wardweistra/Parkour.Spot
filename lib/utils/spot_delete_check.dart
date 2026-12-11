import '../models/spot_report.dart';

/// Status of a spot report a moderator has finished with. Every other status
/// ("New", "Reviewing", legacy values) is open.
const String spotReportDoneStatus = 'Done';

bool isOpenSpotReport(SpotReport report) =>
    report.status.trim() != spotReportDoneStatus;

/// What an admin's "Delete spot" dialog found linked to a spot.
///
/// Deleting is allowed only when the check ran ([failed] is false) and the
/// spot has no ratings, no open reports and no duplicates. Reports marked
/// Done are listed in the dialog but don't block.
class SpotDeleteCheck {
  const SpotDeleteCheck({
    required this.ratingsCount,
    required this.duplicateSpotsCount,
    required this.reports,
  }) : failed = false;

  /// The linked data couldn't be loaded: deleting is not allowed.
  const SpotDeleteCheck.failed()
    : ratingsCount = 0,
      duplicateSpotsCount = 0,
      reports = const [],
      failed = true;

  final int ratingsCount;
  final int duplicateSpotsCount;

  /// Reports about the spot, and duplicate reports that name it as the
  /// original, sorted by [sortSpotReportsForDeleteCheck].
  final List<SpotReport> reports;
  final bool failed;

  int get openReportsCount => reports.where(isOpenSpotReport).length;

  bool get hasBlockingLinks =>
      ratingsCount > 0 || openReportsCount > 0 || duplicateSpotsCount > 0;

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
