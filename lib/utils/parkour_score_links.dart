import '../models/parkour_event.dart';
import '../models/supa_takeover_link.dart';
import 'supa_takeover_links.dart';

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

/// Whether the event page shows [ParkourEvent.websiteUrl] as a link. A link to
/// ParkourScore or SUPA Takeover itself gives way to that site's card.
/// [supaTakeover] is the link the page shows, which can come from a merged
/// duplicate; it defaults to the event's own.
bool showsEventWebsiteLink(
  ParkourEvent event, {
  SupaTakeoverLink? supaTakeover,
}) {
  final url = event.websiteUrl?.trim();
  if (url == null || url.isEmpty) return false;
  if (parkourScoreIdsOf(event).isNotEmpty && isParkourScoreUrl(url)) {
    return false;
  }
  final link = supaTakeover ?? event.supaTakeover;
  return !(link != null && isSupaTakeoverUrl(url));
}
