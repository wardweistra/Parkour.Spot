import '../models/supa_takeover_link.dart';

/// The takeover page with the same UTM tags as the ParkourScore links, so
/// SUPA Takeover can see the visits came from Parkour.Spot.
Uri supaTakeoverUri(SupaTakeoverLink link, {String? eventId}) {
  return link.url.replace(
    queryParameters: {
      ...link.url.queryParameters,
      'utm_source': 'parkourspot',
      'utm_medium': 'referral',
      'utm_campaign': 'event-card',
      if (eventId != null && eventId.isNotEmpty)
        'utm_content': 'event-$eventId',
    },
  );
}

/// Whether [url] points at supatakeover.co.uk (with or without www).
bool isSupaTakeoverUrl(String? url) {
  final trimmed = url?.trim();
  if (trimmed == null || trimmed.isEmpty) return false;
  final uri = Uri.tryParse(trimmed);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    return false;
  }
  final host = uri.host.toLowerCase();
  return host == 'supatakeover.co.uk' || host == 'www.supatakeover.co.uk';
}
