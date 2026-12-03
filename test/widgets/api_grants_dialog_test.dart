import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/services/api_client_service.dart';
import 'package:parkour_spot/widgets/admin/api_grants_dialog.dart';

void main() {
  test('parses known grants and ignores the rest', () {
    expect(ApiGrant.parse(['events', 'spots', 'admin']), {
      ApiGrant.spots,
      ApiGrant.events,
    });
    expect(ApiGrant.parse(null), isEmpty);
  });

  testWidgets('returns the chosen grants', (tester) async {
    Set<ApiGrant>? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showDialog<Set<ApiGrant>>(
                context: context,
                builder: (_) => const ApiGrantsDialog(
                  clientName: 'ParkourScore',
                  initialGrants: {ApiGrant.spots},
                  confirmLabel: 'Save',
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spots'));
    await tester.pumpAndSettle();
    expect(find.text('With no grants, every call is refused.'), findsOneWidget);
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result, {ApiGrant.events});
  });
}
