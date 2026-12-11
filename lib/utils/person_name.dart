/// A person's name as stored on content (creator, contributor, rater, actor),
/// or null when there is none: the account has no display name, or it was
/// deleted (account deletion clears the name and keeps the user ID).
///
/// When this returns null, show "Someone"
/// (`AppLocalizations.communityStreamAnonymousActor`) and don't link to a
/// profile: there may be none to open.
String? knownPersonName(Object? name) {
  final trimmed = name?.toString().trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}
