import '../models/parkour_event.dart';
import 'event_schedule_utils.dart';

/// Where an event stands in time, for links to its live results or
/// challenges elsewhere (ParkourScore, SUPA Takeover).
enum EventLivePhase { upcoming, live, finished }

/// Live runs from the start until the end. Without an end it lasts until the
/// end of the start day in the event's time zone.
EventLivePhase eventLivePhase(ParkourEvent event, {DateTime? now}) {
  final instant = (now ?? DateTime.now()).toUtc();
  final start = event.startAt.toUtc();
  if (instant.isBefore(start)) return EventLivePhase.upcoming;
  final end =
      event.endAt?.toUtc() ??
      EventScheduleUtils.dateEndToUtc(
        EventScheduleUtils.toDisplayDateTime(start, timeZone: event.timeZone),
        timeZone: event.timeZone,
      );
  return instant.isAfter(end) ? EventLivePhase.finished : EventLivePhase.live;
}
