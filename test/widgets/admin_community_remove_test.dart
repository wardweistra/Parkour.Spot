import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/models/spot_check_in.dart';
import 'package:parkour_spot/models/spot_training_plan.dart';
import 'package:parkour_spot/services/auth_service.dart';
import 'package:parkour_spot/services/profile_link_service.dart';
import 'package:parkour_spot/widgets/spot_check_in_presence.dart';
import 'package:parkour_spot/widgets/training_plan_presence.dart';
import 'package:provider/provider.dart';

class _FakeAuthService extends ChangeNotifier implements AuthService {
  _FakeAuthService(this.uid, {this.admin = false});

  final String uid;
  final bool admin;

  @override
  firebase_auth.User? get currentUser => _FakeUser(uid);

  @override
  bool get isAuthenticated => true;

  @override
  bool get isAdmin => admin;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements firebase_auth.User {
  _FakeUser(this.uid);

  @override
  final String uid;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(
  WidgetTester tester, {
  required String uid,
  required bool admin,
  required Widget Function(BuildContext context) card,
}) {
  return tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthService>.value(
          value: _FakeAuthService(uid, admin: admin),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileLinkService(lookup: (_) async => const {}),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Builder(builder: card)),
      ),
    ),
  );
}

SpotCheckIn _checkIn(String userId) {
  final now = DateTime.now();
  return SpotCheckIn(
    id: 'c-$userId',
    userId: userId,
    spotId: 's1',
    checkedInAt: now,
    expectedEndAt: now.add(const Duration(hours: 1)),
    isPrivate: false,
    displayName: 'Ann',
  );
}

Widget _checkInCard(BuildContext context, String ownerId) => CheckInUserCard(
  entry: CheckInAvatarEntry(_checkIn(ownerId)),
  hostContext: context,
);

void main() {
  group('CheckInUserCard admin remove', () {
    testWidgets('admins see it on someone else\'s check-in', (tester) async {
      await _pump(
        tester,
        uid: 'admin',
        admin: true,
        card: (context) => _checkInCard(context, 'ann'),
      );
      expect(find.byTooltip('Remove check-in'), findsOneWidget);
    });

    testWidgets('admins do not see it on their own check-in', (tester) async {
      await _pump(
        tester,
        uid: 'admin',
        admin: true,
        card: (context) => _checkInCard(context, 'admin'),
      );
      expect(find.byTooltip('Remove check-in'), findsNothing);
    });

    testWidgets('others do not see it', (tester) async {
      await _pump(
        tester,
        uid: 'bob',
        admin: false,
        card: (context) => _checkInCard(context, 'ann'),
      );
      expect(find.byTooltip('Remove check-in'), findsNothing);
    });

    testWidgets('asks for confirmation naming the person', (tester) async {
      await _pump(
        tester,
        uid: 'admin',
        admin: true,
        card: (context) => _checkInCard(context, 'ann'),
      );
      await tester.tap(find.byTooltip('Remove check-in'));
      await tester.pumpAndSettle();
      expect(find.text('Remove this check-in?'), findsOneWidget);
      expect(
        find.text(
          "This removes Ann's check-in from this spot. This can't be undone.",
        ),
        findsOneWidget,
      );
      // Cancelling closes the dialog without touching the check-in service
      // (none is provided here, so a delete attempt would throw).
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Remove this check-in?'), findsNothing);
    });
  });

  group('TrainingPlanUserCard admin remove', () {
    // A private plan skips the Join button, which needs live services.
    SpotTrainingPlan plan(String userId) {
      final start = DateTime.now().add(const Duration(hours: 2));
      return SpotTrainingPlan(
        id: 'p-$userId',
        userId: userId,
        spotId: 's1',
        plannedStartAt: start,
        plannedEndAt: start.add(const Duration(hours: 1)),
        isPrivate: true,
        displayName: 'Ann',
      );
    }

    testWidgets('admins see it on someone else\'s plan', (tester) async {
      await _pump(
        tester,
        uid: 'admin',
        admin: true,
        card: (context) => TrainingPlanUserCard(
          entry: TrainingPlanAvatarEntry(plan('ann')),
          hostContext: context,
        ),
      );
      expect(find.byTooltip('Remove planned session'), findsOneWidget);
    });

    testWidgets('others do not see it', (tester) async {
      await _pump(
        tester,
        uid: 'bob',
        admin: false,
        card: (context) => TrainingPlanUserCard(
          entry: TrainingPlanAvatarEntry(plan('ann')),
          hostContext: context,
        ),
      );
      expect(find.byTooltip('Remove planned session'), findsNothing);
    });
  });
}
