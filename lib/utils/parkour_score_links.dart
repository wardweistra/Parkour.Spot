import '../models/parkour_event.dart';
import 'event_schedule_utils.dart';

/// Where an event stands relative to its ParkourScore scores.
enum ParkourScorePhase { upcoming, live, finished }

/// ParkourScore's public redirect to an event page, built from its ID.
/// Carries the same UTM tags as the Jumpflix links, so ParkourScore can see
/// the visits came from Parkour.Spot.
Uri parkourScoreEventUri(String parkourScoreEventId, {String? eventId}) =>
    Uri.https('parkourscore.com', '/api/v1/event-link', {
      'id': parkourScoreEventId,
      'utm_source': 'parkourspot',
      'utm_medium': 'referral',
      'utm_campaign': 'event-card',
      if (eventId != null && eventId.isNotEmpty)
        'utm_content': 'event-$eventId',
    });

/// Whether [url] points at parkourscore.com (with or without www).
bool isParkourScoreUrl(String? url) {
  final trimmed = url?.trim();
  if (trimmed == null || trimmed.isEmpty) return false;
  final uri = Uri.tryParse(trimmed);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    return false;
  }
  final host = uri.host.toLowerCase();
  return host == 'parkourscore.com' || host == 'www.parkourscore.com';
}

/// Unique, non-empty ParkourScore IDs of [event], in stored order.
List<String> parkourScoreIdsOf(ParkourEvent event) {
  final seen = <String>{};
  return [
    for (final id in event.parkourScoreEventIds)
      if (id.trim().isNotEmpty && seen.add(id.trim())) id.trim(),
  ];
}

/// Live runs from the start until the end. Without an end it lasts until the
/// end of the start day in the event's time zone.
ParkourScorePhase parkourScorePhase(ParkourEvent event, {DateTime? now}) {
  final instant = (now ?? DateTime.now()).toUtc();
  final start = event.startAt.toUtc();
  if (instant.isBefore(start)) return ParkourScorePhase.upcoming;
  final end =
      event.endAt?.toUtc() ??
      EventScheduleUtils.dateEndToUtc(
        EventScheduleUtils.toDisplayDateTime(start, timeZone: event.timeZone),
        timeZone: event.timeZone,
      );
  return instant.isAfter(end)
      ? ParkourScorePhase.finished
      : ParkourScorePhase.live;
}

/// Whether the event page shows [ParkourEvent.websiteUrl] as a link. A link to
/// ParkourScore itself gives way to the ParkourScore card.
bool showsEventWebsiteLink(ParkourEvent event) {
  final url = event.websiteUrl?.trim();
  if (url == null || url.isEmpty) return false;
  return !(parkourScoreIdsOf(event).isNotEmpty && isParkourScoreUrl(url));
}
