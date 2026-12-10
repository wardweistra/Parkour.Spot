/// The SUPA Takeover an imported event stands for. Written only by the event
/// sync; clients read it to link back to the takeover.
class SupaTakeoverLink {
  const SupaTakeoverLink({
    required this.id,
    required this.url,
    required this.challengeCount,
  });

  /// SUPA Takeover's takeover id.
  final String id;

  /// Public takeover page.
  final Uri url;

  /// Challenges that are live, as of the last sync. Grows as challenges go
  /// live, so it can be 0 before the takeover starts.
  final int challengeCount;

  /// Null when [value] is not a usable link: no id, or no http(s) page.
  static SupaTakeoverLink? fromMap(Object? value) {
    if (value is! Map) return null;
    final id = value['id']?.toString().trim() ?? '';
    final rawUrl = value['url'];
    final url = rawUrl is String ? Uri.tryParse(rawUrl.trim()) : null;
    if (id.isEmpty ||
        url == null ||
        url.host.isEmpty ||
        (url.scheme != 'https' && url.scheme != 'http')) {
      return null;
    }
    final count = value['challengeCount'];
    return SupaTakeoverLink(
      id: id,
      url: url,
      challengeCount: count is num && count >= 0 ? count.toInt() : 0,
    );
  }
}
