import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/models/spot_report.dart';
import 'package:parkour_spot/utils/spot_delete_check.dart';

SpotReport _report(String id, String status, {DateTime? createdAt}) =>
    SpotReport(
      id: id,
      spotId: 's',
      spotName: 'Spot',
      categories: const ['Not a spot'],
      status: status,
      createdAt: createdAt,
    );

void main() {
  test('only reports not marked Done are open', () {
    expect(isOpenSpotReport(_report('a', 'New')), isTrue);
    expect(isOpenSpotReport(_report('b', 'Reviewing')), isTrue);
    expect(isOpenSpotReport(_report('c', 'In Progress')), isTrue);
    expect(isOpenSpotReport(_report('d', 'Done')), isFalse);
  });

  test('Done reports do not block deleting', () {
    final check = SpotDeleteCheck(
      ratingsCount: 0,
      duplicateSpotsCount: 0,
      reports: [_report('a', 'Done'), _report('b', 'Done')],
    );
    expect(check.openReportsCount, 0);
    expect(check.canDelete, isTrue);
  });

  test('an open report, a rating or a duplicate blocks deleting', () {
    expect(
      SpotDeleteCheck(
        ratingsCount: 0,
        duplicateSpotsCount: 0,
        reports: [_report('a', 'Done'), _report('b', 'Reviewing')],
      ).canDelete,
      isFalse,
    );
    expect(
      const SpotDeleteCheck(
        ratingsCount: 1,
        duplicateSpotsCount: 0,
        reports: [],
      ).canDelete,
      isFalse,
    );
    expect(
      const SpotDeleteCheck(
        ratingsCount: 0,
        duplicateSpotsCount: 1,
        reports: [],
      ).canDelete,
      isFalse,
    );
  });

  test('a failed check never allows deleting', () {
    const check = SpotDeleteCheck.failed();
    expect(check.failed, isTrue);
    expect(check.hasBlockingLinks, isFalse);
    expect(check.canDelete, isFalse);
  });

  test('reports are merged by id, open first, newest first', () {
    final sorted = sortSpotReportsForDeleteCheck([
      _report('old-done', 'Done', createdAt: DateTime(2026, 1, 1)),
      _report('new-done', 'Done', createdAt: DateTime(2026, 6, 1)),
      _report('old-open', 'New', createdAt: DateTime(2026, 2, 1)),
      _report('new-open', 'Reviewing', createdAt: DateTime(2026, 5, 1)),
      _report('old-open', 'New', createdAt: DateTime(2026, 2, 1)),
    ]);
    expect(sorted.map((r) => r.id), [
      'new-open',
      'old-open',
      'new-done',
      'old-done',
    ]);
  });

  group('fromCounts', () {
    const allZero = {
      'ratings': 0,
      'duplicateSpots': 0,
      'checkIns': 0,
      'trainingPlans': 0,
      'spotLists': 0,
      'events': 0,
      'visited': 0,
      'wantToVisit': 0,
    };

    test('all zero allows deleting', () {
      final check = SpotDeleteCheck.fromCounts(allZero, reports: const []);
      expect(check, isNotNull);
      expect(check!.canDelete, isTrue);
    });

    for (final key in allZero.keys) {
      test('$key blocks deleting', () {
        final check = SpotDeleteCheck.fromCounts({
          ...allZero,
          key: 2,
        }, reports: const []);
        expect(check!.hasBlockingLinks, isTrue);
        expect(check.canDelete, isFalse);
      });

      test('a missing $key is no answer', () {
        final counts = Map<String, Object?>.from(allZero)..remove(key);
        expect(SpotDeleteCheck.fromCounts(counts, reports: const []), isNull);
      });
    }

    test('a malformed answer is no answer', () {
      expect(SpotDeleteCheck.fromCounts(null, reports: const []), isNull);
      expect(
        SpotDeleteCheck.fromCounts({
          ...allZero,
          'checkIns': '3',
        }, reports: const []),
        isNull,
      );
      expect(
        SpotDeleteCheck.fromCounts({
          ...allZero,
          'spotLists': -1,
        }, reports: const []),
        isNull,
      );
    });
  });
}
