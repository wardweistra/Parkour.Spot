import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../utils/person_name.dart';

/// What `publicProfiles/{uid}` says about someone: enough to show their name
/// and to decide whether their profile can be opened.
@immutable
class PublicProfileSummary {
  const PublicProfileSummary({
    required this.exists,
    this.isPublic = false,
    this.displayName,
    this.username,
  });

  /// No public profile: the account was deleted (or never had one).
  static const missing = PublicProfileSummary(exists: false);

  factory PublicProfileSummary.fromData(Map<String, dynamic> data) {
    return PublicProfileSummary(
      exists: true,
      // Profiles without the flag predate the setting and default to public,
      // as in functions/lib/public-profile.js.
      isPublic: data['isPublicProfile'] != false,
      displayName: knownPersonName(data['displayName']),
      username: knownPersonName(data['username']),
    );
  }

  final bool exists;

  /// Others can open the profile page. Private profiles still show their
  /// display name and username on content; only the page is closed.
  final bool isPublic;
  final String? displayName;
  final String? username;

  /// Display name, else username, else null.
  String? get name => displayName ?? username;
}

/// Loads [PublicProfileSummary]s for up to [ProfileLinkService.batchSize] user
/// IDs. IDs without a profile can be left out of the result.
typedef PublicProfileLookup =
    Future<Map<String, PublicProfileSummary>> Function(List<String> userIds);

/// Decides whether a person's name links to their profile.
///
/// A name links only when the profile can be opened: `publicProfiles/{uid}`
/// exists (the account wasn't deleted) and is public. Your own profile always
/// opens. Unknown profiles are looked up in batches and cached for
/// [maxAge]. Until the first lookup is done, [canOpen] is false and
/// [summaryFor] null: a link can appear a moment later, but never shows up
/// first and then goes away.
///
/// Read it with `context.watch<ProfileLinkService>()` during build: lookups
/// that finish notify listeners.
class ProfileLinkService extends ChangeNotifier {
  ProfileLinkService({
    this.currentUserId,
    PublicProfileLookup? lookup,
    this.maxAge = const Duration(minutes: 10),
    @visibleForTesting DateTime Function()? now,
  }) : _lookup = lookup ?? _firestoreLookup,
       _now = now ?? DateTime.now;

  /// Firestore allows at most 30 values in a `whereIn`.
  static const int batchSize = 30;

  /// After a failed lookup, try again no sooner than this.
  static const Duration _retryAfter = Duration(minutes: 1);

  /// The signed-in user, whose own profile always opens.
  final String? Function()? currentUserId;
  final PublicProfileLookup _lookup;
  final DateTime Function() _now;
  final Duration maxAge;

  final Map<String, _CacheEntry> _cache = {};
  final Set<String> _queued = {};
  final Set<String> _inFlight = {};
  bool _flushScheduled = false;
  bool _disposed = false;

  /// Whether a tap on this person should open their profile.
  bool canOpen(String? userId) {
    final id = _normalize(userId);
    if (id == null) return false;
    final me = currentUserId?.call();
    if (me != null && id == me) return true;
    return summaryFor(id)?.isPublic ?? false;
  }

  /// The person's public profile, or null while it's being looked up.
  /// [PublicProfileSummary.missing] when there is none.
  PublicProfileSummary? summaryFor(String? userId) {
    final id = _normalize(userId);
    if (id == null) return null;
    if (_isPlaceholderId(id)) return PublicProfileSummary.missing;
    final entry = _cache[id];
    if (entry == null || entry.isStale(_now())) _enqueue(id);
    return entry?.summary;
  }

  /// Looks up [userIds] that aren't cached yet; completes when done.
  Future<void> prefetch(Iterable<String?> userIds) async {
    for (final userId in userIds) {
      summaryFor(userId);
    }
    await _flush();
  }

  void _enqueue(String id) {
    if (_inFlight.contains(id) || !_queued.add(id)) return;
    if (_flushScheduled) return;
    _flushScheduled = true;
    // Gather every name built in this frame into as few lookups as possible.
    scheduleMicrotask(_flush);
  }

  Future<void> _flush() async {
    _flushScheduled = false;
    if (_queued.isEmpty) return;
    final ids = _queued.toList(growable: false);
    _queued.clear();
    _inFlight.addAll(ids);
    try {
      for (var i = 0; i < ids.length; i += batchSize) {
        final chunk = ids.sublist(
          i,
          i + batchSize > ids.length ? ids.length : i + batchSize,
        );
        final fetchedAt = _now();
        try {
          final found = await _lookup(chunk);
          for (final id in chunk) {
            _cache[id] = _CacheEntry(
              found[id] ?? PublicProfileSummary.missing,
              fetchedAt.add(maxAge),
            );
          }
        } catch (e) {
          debugPrint('ProfileLinkService: lookup failed: $e');
          for (final id in chunk) {
            // Keep what we knew (else show the name unlinked) and retry
            // later, not on every build.
            _cache[id] = _CacheEntry(
              _cache[id]?.summary ?? PublicProfileSummary.missing,
              fetchedAt.add(_retryAfter),
            );
          }
        }
      }
    } finally {
      _inFlight.removeAll(ids);
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  static String? _normalize(String? userId) {
    final id = userId?.trim();
    return (id == null || id.isEmpty) ? null : id;
  }

  /// IDs like `__anonymous__` (guest suggestions) are no accounts, and
  /// Firestore rejects them as document IDs.
  static bool _isPlaceholderId(String id) =>
      id.startsWith('__') && id.endsWith('__');

  static Future<Map<String, PublicProfileSummary>> _firestoreLookup(
    List<String> userIds,
  ) async {
    final snap = await FirebaseFirestore.instance
        .collection('publicProfiles')
        .where(FieldPath.documentId, whereIn: userIds)
        .get();
    return {
      for (final doc in snap.docs)
        doc.id: PublicProfileSummary.fromData(doc.data()),
    };
  }
}

class _CacheEntry {
  _CacheEntry(this.summary, this.staleAt);

  final PublicProfileSummary summary;
  final DateTime staleAt;

  bool isStale(DateTime now) => !now.isBefore(staleAt);
}
