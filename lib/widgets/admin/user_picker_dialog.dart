import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/user.dart' as app_user;
import '../../screens/admin/admin_user_widgets.dart';
import '../../services/user_management_service.dart';

/// What a [UserPickerDialog] pops. A null [user] means "No user".
typedef PickedUser = ({app_user.User? user});

/// Lets an admin choose one user account. Pops a [PickedUser].
class UserPickerDialog extends StatefulWidget {
  const UserPickerDialog({
    super.key,
    required this.title,
    required this.description,
    required this.confirmLabel,
    this.initialUserId,
    this.allowNone = false,
  });

  final String title;
  final String description;
  final String confirmLabel;

  /// Selected on opening and listed first.
  final String? initialUserId;

  /// Offers "No user" as a choice.
  final bool allowNone;

  @override
  State<UserPickerDialog> createState() => _UserPickerDialogState();
}

class _UserPickerDialogState extends State<UserPickerDialog> {
  app_user.User? _initialUser;
  app_user.User? _selected;

  /// Off until something is chosen, so that an initial user who is still
  /// loading, or can't be loaded, isn't saved as "No user".
  late bool _hasChoice = widget.allowNone && widget.initialUserId == null;
  String _query = '';
  List<app_user.User> _found = const [];
  bool _searching = false;
  bool _searchFailed = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final service = context.read<UserManagementService>();
    if (service.users.isEmpty && !service.isLoading) {
      unawaited(service.fetchUsers());
    }
    final initialUserId = widget.initialUserId;
    if (initialUserId == null) return;
    final user = await service.loadUser(initialUserId);
    if (!mounted || user == null) return;
    setState(() {
      _initialUser = user;
      if (!_hasChoice) _select(user);
    });
  }

  void _select(app_user.User? user) {
    _selected = user;
    _hasChoice = true;
  }

  void _onQueryChanged(String value) {
    final query = value.trim();
    if (query == _query) return;
    _debounce?.cancel();
    setState(() {
      _query = query;
      _found = const [];
      _searching = query.isNotEmpty;
      _searchFailed = false;
    });
    if (query.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(query));
  }

  Future<void> _search(String query) async {
    final service = context.read<UserManagementService>();
    var found = const <app_user.User>[];
    var failed = false;
    try {
      found = await service.searchUsers(query);
    } catch (e) {
      debugPrint('UserPickerDialog: search failed: $e');
      failed = true;
    }
    if (!mounted || query != _query) return;
    setState(() {
      _found = found;
      _searching = false;
      _searchFailed = failed;
    });
  }

  bool _matches(app_user.User user) {
    final query = _query.toLowerCase();
    return [
      user.displayName,
      user.username,
      user.email,
      user.id,
    ].any((value) => value != null && value.toLowerCase().contains(query));
  }

  List<app_user.User> _visibleUsers(List<app_user.User> loaded) {
    final candidates = [?_initialUser, ...loaded];
    final byId = <String, app_user.User>{
      for (final user in candidates)
        if (_query.isEmpty || _matches(user)) user.id: user,
      for (final user in _found) user.id: user,
    };
    return byId.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        height: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.description),
            const SizedBox(height: 12),
            TextField(
              onChanged: _onQueryChanged,
              autocorrect: false,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Search users',
                hintText: 'Name, username or email',
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Consumer<UserManagementService>(
                builder: (context, service, _) => _buildList(service),
              ),
            ),
            const SizedBox(height: 8),
            // Stays visible when a search hides the selected row.
            Text(
              !_hasChoice
                  ? 'Nothing selected'
                  : 'Selected: ${selected == null ? 'No user' : _nameOf(selected)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _hasChoice
              ? () => Navigator.of(context).pop((user: selected))
              : null,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }

  Widget _buildList(UserManagementService service) {
    final users = _visibleUsers(service.users);
    final busy = _query.isEmpty
        ? service.isLoading || service.isLoadingMore
        : _searching;
    final error = _query.isEmpty
        ? service.error
        : (_searchFailed ? 'Search failed' : null);
    final canLoadMore =
        _query.isEmpty && service.users.isNotEmpty && service.hasMoreUsers;
    return ListView(
      children: [
        if (widget.allowNone && _query.isEmpty)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: const CircleAvatar(child: Icon(Icons.person_off_outlined)),
            title: const Text('No user'),
            selected: _hasChoice && _selected == null,
            trailing: _hasChoice && _selected == null
                ? const Icon(Icons.check)
                : null,
            onTap: () => setState(() => _select(null)),
          ),
        for (final user in users)
          ListTile(
            key: ValueKey(user.id),
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: AdminUserAvatar(user: user),
            title: Text(
              _nameOf(user),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              user.email.isNotEmpty ? user.email : user.id,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            selected: user.id == _selected?.id,
            trailing: user.id == _selected?.id ? const Icon(Icons.check) : null,
            onTap: () => setState(() => _select(user)),
          ),
        if (busy)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (error != null)
          Padding(padding: const EdgeInsets.all(16), child: Text(error))
        else if (users.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No users found'),
          ),
        if (canLoadMore && !busy)
          TextButton(
            onPressed: service.loadMoreUsers,
            child: const Text('Load more'),
          ),
      ],
    );
  }

  String _nameOf(app_user.User user) {
    for (final name in [user.displayName, user.username, user.email]) {
      if (name != null && name.trim().isNotEmpty) return name.trim();
    }
    return user.id;
  }
}
