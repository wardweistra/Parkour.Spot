import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/models/parkour_event.dart';
import 'package:parkour_spot/utils/event_schedule_utils.dart';
import 'package:parkour_spot/utils/explore_search_autocomplete.dart';

void main() {
  group('formatEventCandidateSubtitle', () {
    Future<String> subtitle(WidgetTester tester, ParkourEvent event) async {
      late String result;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          home: Builder(
            builder: (context) {
              result = formatEventCandidateSubtitle(context, event);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('date-only events show the date range without times', (
      tester,
    ) async {
      final text = await subtitle(
        tester,
        ParkourEvent(
          id: 'e1',
          title: 'Takeover',
          startAt: EventScheduleUtils.dateStartToUtc(
            DateTime(2001, 6, 20),
            timeZone: 'Europe/London',
          ),
          endAt: EventScheduleUtils.dateEndToUtc(
            DateTime(2001, 6, 21),
            timeZone: 'Europe/London',
          ),
          isDateOnly: true,
          timeZone: 'Europe/London',
          city: 'Aberdeen',
          countryCode: 'GB',
        ),
      );
      expect(text, contains('Jun 20'));
      expect(text, contains('Jun 21'));
      expect(text, contains('–'));
      expect(text, isNot(contains(':')));
      expect(text, endsWith(' · Aberdeen, GB'));
    });

    testWidgets('timed events show start and end in the event time zone', (
      tester,
    ) async {
      final text = await subtitle(
        tester,
        ParkourEvent(
          id: 'e2',
          title: 'Ignite',
          // 14:00–17:00 BST.
          startAt: DateTime.utc(2001, 6, 13, 13),
          endAt: DateTime.utc(2001, 6, 13, 16),
          timeZone: 'Europe/London',
          city: 'Pendlebury',
          countryCode: 'GB',
        ),
      );
      expect(text, contains('2:00 PM – 5:00 PM BST'));
      expect(text, endsWith(' · Pendlebury, GB'));
    });
  });
}
