import '../models/parkour_event.dart';
import '../models/supa_takeover_link.dart';

/// The SUPA Takeover link to show on [event]: its own, else one from the
/// [duplicates] merged into it. An original gains no copy of the link when an
/// import is merged into it, so the import's sync keeps the challenge count
/// current and undoing the merge takes the link away again. Hidden duplicates
/// don't count; with several, the lowest event id wins, so the choice is
/// stable.
SupaTakeoverLink? supaTakeoverLinkFor(
  ParkourEvent event, {
  Iterable<ParkourEvent> duplicates = const <ParkourEvent>[],
}) {
  final own = event.supaTakeover;
  if (own != null) return own;
  final candidates =
      duplicates
          .where(
            (duplicate) =>
                !duplicate.hidden &&
                duplicate.supaTakeover != null &&
                duplicate.duplicateOf?.trim() == event.id,
          )
          .toList()
        ..sort((a, b) => (a.id ?? '').compareTo(b.id ?? ''));
  return candidates.isEmpty ? null : candidates.first.supaTakeover;
}

/// The takeover's challenges page (its page plus `/challenges`), with the
/// same UTM tags as the ParkourScore links, so SUPA Takeover can see the
/// visits came from Parkour.Spot.
Uri supaTakeoverUri(SupaTakeoverLink link, {String? eventId}) {
  final segments = [
    ...link.url.pathSegments.where((segment) => segment.isNotEmpty),
  ];
  if (segments.isEmpty || segments.last != 'challenges') {
    segments.add('challenges');
  }
  return link.url.replace(
    pathSegments: segments,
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
