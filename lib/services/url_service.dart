import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import '../utils/http_url_utils.dart' as http_url;
import 'mobile_detection_service.dart';

class UrlService {
  static const String _baseUrl = 'https://parkour.spot';

  /// Marketing About site origin (mirrors `ABOUT_ORIGIN` in about/src/lib/urls.ts).
  static const String aboutOrigin = 'https://about.parkour.spot';

  /// About site home.
  static String get aboutHomeUrl => '$aboutOrigin/';

  /// About site How it works page.
  static String get aboutHowItWorksUrl => '$aboutOrigin/how-it-works';

  /// Privacy policy (also linked from the Play Store listing).
  static String get aboutPrivacyUrl => '$aboutOrigin/privacy';

  /// Terms of use.
  static String get aboutTermsUrl => '$aboutOrigin/terms';

  /// How to request account deletion (also the Play Data safety deletion URL).
  static String get aboutDeleteAccountUrl => '$aboutOrigin/delete-account';

  static final RegExp _instagramHandleRegex = RegExp(r'^[a-zA-Z0-9._]{1,30}$');

  static const Set<String> _instagramReservedPaths = {
    'about',
    'accounts',
    'blog',
    'challenge',
    'developer',
    'directory',
    'direct',
    'explore',
    'legal',
    'p',
    'reel',
    'reels',
    'stories',
    'tv',
  };

  /// Generate a shareable URL for a user profile
  /// Prefers username if available, otherwise uses user ID
  static String generateUserProfileUrl(String userIdOrUsername) {
    return '$_baseUrl/user/$userIdOrUsername';
  }

  /// Normalizes Instagram profile input to a canonical URL.
  /// Accepts full URLs, @handles, and plain handles.
  static String? normalizeInstagramProfileUrl(String input) {
    final handle = extractInstagramHandle(input);
    if (handle == null) {
      return null;
    }

    return 'https://www.instagram.com/$handle/';
  }

  /// Returns display-ready text for an Instagram URL (e.g. @handle or raw URL).
  static String getInstagramDisplayText(String instagramUrl) {
    final handle = extractInstagramHandle(instagramUrl);
    if (handle != null) {
      return '@$handle';
    }
    return instagramUrl;
  }

  /// Opens an Instagram profile URL in an external app. Shows error snackbar on failure.
  static Future<void> openInstagramProfile(
    String instagramUrl,
    BuildContext context,
  ) async {
    final normalizedUrl =
        normalizeInstagramProfileUrl(instagramUrl) ?? instagramUrl.trim();
    final uri = Uri.tryParse(normalizedUrl);
    if (uri == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid Instagram link'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not open Instagram link'),
        backgroundColor: Colors.red,
      ),
    );
  }

  /// Extracts an Instagram handle from URL/handle input.
  static String? extractInstagramHandle(String input) {
    final raw = input.trim();
    if (raw.isEmpty) {
      return null;
    }

    if (raw.startsWith('@')) {
      return _normalizeInstagramHandle(raw.substring(1));
    }

    final hasScheme = raw.startsWith('http://') || raw.startsWith('https://');
    final looksLikeInstagramUrl =
        hasScheme ||
        raw.startsWith('instagram.com/') ||
        raw.startsWith('www.instagram.com/') ||
        raw.startsWith('m.instagram.com/');

    if (!looksLikeInstagramUrl) {
      return _normalizeInstagramHandle(raw);
    }

    final normalizedInput = hasScheme ? raw : 'https://$raw';
    final uri = Uri.tryParse(normalizedInput);
    if (uri == null || uri.host.isEmpty || uri.pathSegments.isEmpty) {
      return null;
    }

    final host = uri.host.toLowerCase();
    if (host != 'instagram.com' &&
        host != 'www.instagram.com' &&
        host != 'm.instagram.com') {
      return null;
    }

    final pathSegments = uri.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList();
    if (pathSegments.isEmpty) {
      return null;
    }

    String segment = pathSegments.first;
    if (segment == '_u' && pathSegments.length > 1) {
      segment = pathSegments[1];
    }

    if (segment.isEmpty) {
      return null;
    }

    if (_instagramReservedPaths.contains(segment.toLowerCase())) {
      return null;
    }

    return _normalizeInstagramHandle(segment);
  }

  static String? _normalizeInstagramHandle(String input) {
    final cleanedHandle = input.trim().replaceFirst('@', '');
    if (cleanedHandle.isEmpty) {
      return null;
    }

    if (!_instagramHandleRegex.hasMatch(cleanedHandle)) {
      return null;
    }

    return cleanedHandle;
  }

  /// Generate a shareable URL for a spot
  /// Uses format: parkour.spot/nl/amsterdam/&lt;spot-id&gt;
  /// Falls back to /spot/&lt;id&gt; when country/city cannot form a usable path
  /// (e.g. missing city, or a city name that slugifies to empty).
  static String generateSpotUrl(
    String spotId, {
    String? countryCode,
    String? city,
  }) {
    final path = generateNavigationUrl(
      spotId,
      countryCode: countryCode,
      city: city,
    );
    return '$_baseUrl$path';
  }

  /// Generate a shareable URL for an event (`/event/:eventId`).
  static String generateEventUrl(String eventId) {
    return '$_baseUrl/event/$eventId';
  }

  /// Share a spot URL using clipboard (web-compatible)
  static Future<void> shareSpot(
    String spotId,
    String spotName, {
    String? countryCode,
    String? city,
  }) async {
    final url = generateSpotUrl(spotId, countryCode: countryCode, city: city);
    final text = 'Check out this parkour spot: $spotName\n\n$url';

    try {
      // Copy to clipboard (works on both web and mobile)
      await Clipboard.setData(ClipboardData(text: text));

      // Show success feedback
      if (kIsWeb) {
        debugPrint('URL copied to clipboard: $url');
        // In a real web app, you might want to show a toast notification
      } else {
        // On mobile, you could show a snackbar or other feedback
        debugPrint('URL copied to clipboard: $url');
      }
    } catch (e) {
      debugPrint('Error sharing spot: $e');
    }
  }

  /// Copy spot URL to clipboard
  static Future<void> copySpotUrl(
    String spotId, {
    String? countryCode,
    String? city,
  }) async {
    final url = generateSpotUrl(spotId, countryCode: countryCode, city: city);
    await Clipboard.setData(ClipboardData(text: url));
  }

  /// True if [input] is a non-empty string that normalizes to an http(s) URL.
  static bool isValidHttpOrHttpsUrl(String input) =>
      http_url.isValidHttpOrHttpsUrl(input);

  /// Normalizes user input to an `http` or `https` URL using [validators]
  /// and Dart [Uri]. See [normalizeHttpOrHttpsUrl] in `http_url_utils.dart`.
  static String? normalizeHttpOrHttpsUrl(String input) =>
      http_url.normalizeHttpOrHttpsUrl(input);

  /// Host (and non-default port) for UI labels. See `displayHttpUrlHost` in `http_url_utils.dart`.
  static String displayHttpUrlHost(String url) =>
      http_url.displayHttpUrlHost(url);

  /// Opens an external web URL in the browser or another app.
  static Future<void> openHttpOrHttpsUrl(
    String input,
    BuildContext context,
  ) async {
    final normalized = http_url.normalizeHttpOrHttpsUrl(input);
    if (normalized == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid link'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final uri = Uri.parse(normalized);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not open link'),
        backgroundColor: Colors.red,
      ),
    );
  }

  /// Open spot URL in browser
  static Future<void> openSpotInBrowser(
    String spotId, {
    String? countryCode,
    String? city,
  }) async {
    final url = generateSpotUrl(spotId, countryCode: countryCode, city: city);
    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch $url');
    }
  }

  /// Open spot URL in app (for deep linking)
  static Future<void> openSpotInApp(
    String spotId, {
    String? countryCode,
    String? city,
  }) async {
    final url = generateSpotUrl(spotId, countryCode: countryCode, city: city);
    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.inAppWebView);
    } else {
      throw Exception('Could not launch $url');
    }
  }

  /// Extract spot ID from URL
  /// Supports format: parkour.spot/&lt;xx&gt;/&lt;anything&gt;/&lt;spot-id&gt;
  /// where xx is a 2-letter country code
  static String? extractSpotIdFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;

      // Format: /nl/amsterdam/&lt;spot-id&gt; or any /&lt;xx&gt;/&lt;anything&gt;/&lt;spot-id&gt;
      if (pathSegments.length == 3) {
        // Check if first segment is 2 letters (country code) and third is the spot ID
        if (pathSegments[0].length == 2 &&
            RegExp(r'^[a-zA-Z]{2}$').hasMatch(pathSegments[0])) {
          return pathSegments[2];
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Check if URL is a valid spot URL
  static bool isValidSpotUrl(String url) {
    return extractSpotIdFromUrl(url) != null;
  }

  static String _slugify(String input) {
    // First, normalize special characters to ASCII equivalents
    final normalized = _normalizeToAscii(input);
    final lowered = normalized.toLowerCase();
    final replaced = lowered
        .replaceAll(RegExp(r"[^a-z0-9\s_-]"), '')
        .replaceAll(RegExp(r"[\s_]+"), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return replaced;
  }

  /// Normalize special characters to their ASCII equivalents
  /// e.g., é -> e, É -> e, ñ -> n, Ηράκλειο -> Irakleio, etc.
  static String _normalizeToAscii(String input) {
    // Latin accents + modern Greek (ELOT 743 / ISO 843-ish) for URL slugs.
    const Map<String, String> replacements = {
      'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
      'À': 'A', 'Á': 'A', 'Â': 'A', 'Ã': 'A', 'Ä': 'A', 'Å': 'A',
      'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
      'È': 'E', 'É': 'E', 'Ê': 'E', 'Ë': 'E',
      'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
      'Ì': 'I', 'Í': 'I', 'Î': 'I', 'Ï': 'I',
      'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
      'Ò': 'O', 'Ó': 'O', 'Ô': 'O', 'Õ': 'O', 'Ö': 'O',
      'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
      'Ù': 'U', 'Ú': 'U', 'Û': 'U', 'Ü': 'U',
      'ý': 'y', 'ÿ': 'y',
      'Ý': 'Y', 'Ÿ': 'Y',
      'ñ': 'n', 'Ñ': 'N',
      'ç': 'c', 'Ç': 'C',
      'ß': 'ss',
      // Greek lowercase
      'α': 'a', 'ά': 'a',
      'β': 'v',
      'γ': 'g',
      'δ': 'd',
      'ε': 'e', 'έ': 'e',
      'ζ': 'z',
      'η': 'i', 'ή': 'i',
      'θ': 'th',
      'ι': 'i', 'ί': 'i', 'ϊ': 'i', 'ΐ': 'i',
      'κ': 'k',
      'λ': 'l',
      'μ': 'm',
      'ν': 'n',
      'ξ': 'x',
      'ο': 'o', 'ό': 'o',
      'π': 'p',
      'ρ': 'r',
      'σ': 's', 'ς': 's',
      'τ': 't',
      'υ': 'y', 'ύ': 'y', 'ϋ': 'y', 'ΰ': 'y',
      'φ': 'f',
      'χ': 'ch',
      'ψ': 'ps',
      'ω': 'o', 'ώ': 'o',
      // Greek uppercase
      'Α': 'A', 'Ά': 'A',
      'Β': 'V',
      'Γ': 'G',
      'Δ': 'D',
      'Ε': 'E', 'Έ': 'E',
      'Ζ': 'Z',
      'Η': 'I', 'Ή': 'I',
      'Θ': 'Th',
      'Ι': 'I', 'Ί': 'I', 'Ϊ': 'I',
      'Κ': 'K',
      'Λ': 'L',
      'Μ': 'M',
      'Ν': 'N',
      'Ξ': 'X',
      'Ο': 'O', 'Ό': 'O',
      'Π': 'P',
      'Ρ': 'R',
      'Σ': 'S',
      'Τ': 'T',
      'Υ': 'Y', 'Ύ': 'Y', 'Ϋ': 'Y',
      'Φ': 'F',
      'Χ': 'Ch',
      'Ψ': 'Ps',
      'Ω': 'O', 'Ώ': 'O',
    };

    String result = input;
    replacements.forEach((char, replacement) {
      result = result.replaceAll(char, replacement);
    });

    return result;
  }

  /// Open location in external maps app
  /// On mobile: tries to open in native maps app (Google Maps, Apple Maps, etc.)
  /// On web: opens in Google Maps web
  /// On web + mobile device: tries to open in native maps app first
  static Future<void> openLocationInMaps(
    double latitude,
    double longitude, {
    double? zoom,
    bool isSatellite = false,
  }) async {
    try {
      Uri uri;

      if (kIsWeb) {
        // Check if we're on a mobile device in the web version
        if (MobileDetectionService.isMobileDevice) {
          // Try to open in native maps app first
          uri = _getNativeMapsUri(
            latitude,
            longitude,
            zoom: zoom,
            isSatellite: isSatellite,
          );
        } else {
          // Desktop web - use Google Maps web
          uri = _buildGoogleMapsUri(
            latitude,
            longitude,
            zoom: zoom,
            isSatellite: isSatellite,
          );
        }
      } else {
        // Native mobile app - use native maps
        uri = _getNativeMapsUri(
          latitude,
          longitude,
          zoom: zoom,
          isSatellite: isSatellite,
        );
      }

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to Google Maps web if native app can't be launched
        final fallbackUri = _buildGoogleMapsUri(
          latitude,
          longitude,
          zoom: zoom,
          isSatellite: isSatellite,
        );
        if (await canLaunchUrl(fallbackUri)) {
          await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
        } else {
          throw Exception('Could not launch any maps app');
        }
      }
    } catch (e) {
      debugPrint('Error opening location in maps: $e');
      rethrow;
    }
  }

  /// Build Google Maps URL in the format: https://maps.google.com/?q=lat,lon&z=zoom&t=type
  static Uri _buildGoogleMapsUri(
    double latitude,
    double longitude, {
    double? zoom,
    bool isSatellite = false,
  }) {
    final queryParams = <String, String>{'q': '$latitude,$longitude'};

    if (zoom != null) {
      queryParams['z'] = zoom.toStringAsFixed(0);
    }

    queryParams['t'] = isSatellite ? 'k' : 'm';

    return Uri.https('maps.google.com', '/', queryParams);
  }

  /// Build Apple Maps URL in the format: http://maps.apple.com/?q=lat,lon&z=zoom&t=type
  static Uri _buildAppleMapsUri(
    double latitude,
    double longitude, {
    double? zoom,
    bool isSatellite = false,
  }) {
    final queryParams = <String, String>{'q': '$latitude,$longitude'};

    if (zoom != null) {
      queryParams['z'] = zoom.toStringAsFixed(0);
    }

    queryParams['t'] = isSatellite ? 'k' : 'm';

    return Uri.http('maps.apple.com', '/', queryParams);
  }

  /// Get the appropriate native maps URI based on device type
  static Uri _getNativeMapsUri(
    double latitude,
    double longitude, {
    double? zoom,
    bool isSatellite = false,
  }) {
    final preferredApp = MobileDetectionService.preferredMapsApp;

    if (preferredApp == 'apple_maps') {
      return _buildAppleMapsUri(
        latitude,
        longitude,
        zoom: zoom,
        isSatellite: isSatellite,
      );
    } else {
      return _buildGoogleMapsUri(
        latitude,
        longitude,
        zoom: zoom,
        isSatellite: isSatellite,
      );
    }
  }

  /// Generate a full URL for the explore page with a spot to locate on the map.
  /// Use with launchUrl to open in a new tab.
  static String generateExploreLocateUrl(String spotId) {
    return '$_baseUrl/explore?locateSpotId=$spotId';
  }

  /// Generate a navigation URL for a spot (for internal navigation)
  /// Uses the same format as share URLs: /countryCode/city/spotId
  /// Falls back to /spot/&lt;id&gt; when country/city cannot form a usable path
  /// (e.g. missing city, or a city name that slugifies to empty).
  static String generateNavigationUrl(
    String spotId, {
    String? countryCode,
    String? city,
  }) {
    if (countryCode != null && countryCode.length == 2) {
      final cc = countryCode.toLowerCase();
      final citySegment = (city != null && city.trim().isNotEmpty)
          ? _slugify(city)
          : '';
      if (citySegment.isNotEmpty) {
        return '/$cc/$citySegment/$spotId';
      }
    }
    return '/spot/$spotId';
  }

  /// Check if the current device can open native maps apps
  static bool get canOpenNativeMaps {
    if (!kIsWeb) return true; // Native mobile apps can always open maps
    return MobileDetectionService.isMobileDevice;
  }

  /// Get device information for debugging and user experience
  static Map<String, dynamic> get deviceInfo {
    return {
      'platform': 'web',
      'isMobileDevice': MobileDetectionService.isMobileDevice,
      'isIOS': MobileDetectionService.isIOS,
      'isAndroid': MobileDetectionService.isAndroid,
      'canOpenNativeMaps': MobileDetectionService.isMobileDevice,
      'preferredMapsApp': MobileDetectionService.preferredMapsApp,
    };
  }
}
