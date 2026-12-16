import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parkour_spot/widgets/reserved_regions.dart';

// iPhone Duo's outer display: 466×678 pt, with the status pill (margins
// included) in the top-right corner, as iOS 27 reports it.
const _screen = Size(466, 678);
const _pill = {'left': 382.0, 'top': 0.0, 'right': 466.0, 'bottom': 174.0};
const _channel = MethodChannel('parkour_spot/reserved_regions');

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    _channel,
    (call) async => [_pill],
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      null,
    ),
  );
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => ReservedRegions(child: child!),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets('app bar actions move out from under the pill', (tester) async {
    await _pump(
      tester,
      Scaffold(
        appBar: AppBar(
          title: const Text('Settings'),
          actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.save))],
        ),
      ),
    );
    final action = tester.getRect(find.byType(IconButton));
    expect(action.right, lessThanOrEqualTo(_pill['left']!));
  }, variant: iOS);

  testWidgets('a bar narrows to end before the pill', (tester) async {
    await _pump(
      tester,
      const Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: AvoidReservedRegions(
              child: SizedBox(key: Key('bar'), height: 48),
            ),
          ),
        ],
      ),
    );
    final bar = tester.getRect(find.byKey(const Key('bar')));
    expect(bar.left, 16);
    expect(bar.right, _pill['left']);
  }, variant: iOS);

  testWidgets('scrolled content starts below the pill', (tester) async {
    await _pump(
      tester,
      ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SizedBox(height: 80),
          AvoidReservedRegions(
            axis: Axis.vertical,
            child: SizedBox(key: Key('panel'), height: 200),
          ),
        ],
      ),
    );
    final panel = tester.getRect(find.byKey(const Key('panel')));
    expect(panel.top, _pill['bottom']);
    expect(panel.right, _screen.width - 16);
  }, variant: iOS);

  testWidgets('nothing moves where the system reserves nothing', (
    tester,
  ) async {
    await _pump(
      tester,
      const Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: AvoidReservedRegions(
              child: SizedBox(key: Key('bar'), height: 48),
            ),
          ),
        ],
      ),
    );
    expect(tester.getRect(find.byKey(const Key('bar'))).right, 450);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
