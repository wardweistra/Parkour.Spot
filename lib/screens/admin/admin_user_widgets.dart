import 'package:material_ui/material_ui.dart';

import '../../models/user.dart' as app_user;

/// Profile photo, or initials when the user has none.
class AdminUserAvatar extends StatelessWidget {
  const AdminUserAvatar({super.key, required this.user, this.radius = 20});

  final app_user.User user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final String? photoUrl = user.photoURL;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(photoUrl),
      );
    }

    final String initials = _computeInitials(user.displayName ?? user.email);
    return CircleAvatar(radius: radius, child: Text(initials.toUpperCase()));
  }

  String _computeInitials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      final segment = parts.first;
      if (segment.length >= 2) {
        return segment.substring(0, 2);
      }
      return segment.isNotEmpty ? segment : '?';
    }
    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final last = parts.last.isNotEmpty ? parts.last[0] : '';
    final initials = '$first$last';
    return initials.trim().isNotEmpty ? initials : value.substring(0, 1);
  }
}

/// Public profile path for [user]: `/user/<username or id>`.
String adminProfilePathForUser(app_user.User user) {
  final username = user.username?.trim();
  final identifier = username != null && username.isNotEmpty
      ? username
      : user.id;
  return '/user/$identifier';
}
