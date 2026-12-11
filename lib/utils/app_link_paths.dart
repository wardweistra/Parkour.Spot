/// Paths under `https://parkour.spot` that Hosting answers with something
/// other than the Flutter app: Firebase reserved URLs (`/__/auth/action` for
/// email verification and password reset), Cloud Function rewrites from
/// `firebase.json`, and static files.
///
/// The Android app is the verified App Links handler for the whole host, so
/// these URLs reach the app too. They must not be sent to the router.
/// The iOS app excludes the same paths in
/// web/.well-known/apple-app-site-association: keep the two in step.
bool isNonAppLinkPath(String path) {
  final p = path.toLowerCase();
  if (_exactPaths.contains(p)) return true;
  if (_prefixes.any(p.startsWith)) return true;
  // Year-in-review share images (`/year/<y>/<user>/story.jpg`); the review
  // page itself is an app route.
  return p.startsWith('/year/') && p.endsWith('.jpg');
}

const _exactPaths = {
  '/mcp',
  '/email/unsubscribe',
  '/sitemap.xml',
  '/robots.txt',
  '/manifest.json',
  '/favicon.ico',
};

const _prefixes = [
  '/__/',
  '/api/',
  '/calendar/',
  '/mcp/',
  '/sitemaps/',
  '/.well-known/',
];
