import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/services/event_draft_service.dart';

void main() {
  test('keeps the order of the form and photos it has not seen', () {
    expect(
      mergeDraftPhotoPaths(
        stored: ['a', 'b', 'c', 'added'],
        inForm: ['c', 'a', 'new'],
        known: {'a', 'b', 'c', 'new'},
      ),
      ['c', 'a', 'new', 'added'],
    );
  });

  test('stores just the form for a new draft', () {
    expect(mergeDraftPhotoPaths(stored: [], inForm: ['a'], known: {}), ['a']);
  });
}
