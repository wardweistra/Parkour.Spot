import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/models/user.dart' as app_user;
import 'package:parkour_spot/services/user_management_service.dart';
import 'package:parkour_spot/widgets/admin/user_picker_dialog.dart';
import 'package:provider/provider.dart';

final _me = app_user.User(id: 'me', email: 'me@x.org', displayName: 'Me');
final _ana = app_user.User(id: 'ana', email: 'ana@x.org', displayName: 'Ana');
final _old = app_user.User(id: 'old', email: 'old@x.org', displayName: 'Olga');

class _FakeUsers extends ChangeNotifier implements UserManagementService {
  @override
  List<app_user.User> get users => [_ana];
  @override
  bool get isLoading => false;
  @override
  bool get isLoadingMore => false;
  @override
  bool get hasMoreUsers => true;
  @override
  String? get error => null;
  @override
  Future<app_user.User?> loadUser(
    String userId, {
    bool forceRefresh = false,
  }) async => userId == 'me' ? _me : null;
  @override
  Future<List<app_user.User>> searchUsers(String query) async =>
      query == 'old' ? [_old] : [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late PickedUser? result;

  Future<void> open(
    WidgetTester tester, {
    String? initialUserId,
    bool allowNone = false,
  }) async {
    result = null;
    await tester.pumpWidget(
      ChangeNotifierProvider<UserManagementService>(
        create: (_) => _FakeUsers(),
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showDialog<PickedUser>(
                  context: context,
                  builder: (_) => UserPickerDialog(
                    title: 'Event drafts',
                    description: 'Whose drafts?',
                    confirmLabel: 'Save',
                    initialUserId: initialUserId,
                    allowNone: allowNone,
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the initial user', (tester) async {
    await open(tester, initialUserId: 'me');
    expect(find.text('Selected: Me'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result?.user?.id, 'me');
  });

  testWidgets('finds a user outside the loaded list', (tester) async {
    await open(tester, initialUserId: 'me');
    await tester.enterText(find.byType(TextField), 'old');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsNothing);
    await tester.tap(find.text('Olga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result?.user?.id, 'old');
  });

  testWidgets('needs a selection', (tester) async {
    await open(tester);
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.tap(find.text('Ana'));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(result?.user?.id, 'ana');
  });

  testWidgets('can unlink the initial user', (tester) async {
    await open(tester, initialUserId: 'me', allowNone: true);
    expect(find.text('Selected: Me'), findsOneWidget);
    await tester.tap(find.text('No user'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result, (user: null));
  });

  testWidgets('does not turn a user that fails to load into no user', (
    tester,
  ) async {
    await open(tester, initialUserId: 'gone', allowNone: true);
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });
}
