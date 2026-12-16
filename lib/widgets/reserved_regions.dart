import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Screen areas the system covers that the safe area leaves out.
///
/// On iPhone Duo's outer display the clock, battery and connection pill sits
/// in the top-right corner and grows for Live Activities. iOS 27.1 reports it
/// as an occlusion region instead of a safe-area inset, and Flutter reads only
/// the safe area. `ios/Runner/RunnerViewController.swift` sends the regions.
///
/// Apple's guidance is to keep controls out of the region itself, not to give
/// up the whole edge, so the region stays out of [MediaQuery.padding]:
/// [AvoidReservedRegions] moves the controls that sit under it, and this
/// widget moves every [AppBar]'s actions out from under it.
class ReservedRegions extends StatefulWidget {
  const ReservedRegions({super.key, required this.child});

  final Widget child;

  static const _channel = MethodChannel('parkour_spot/reserved_regions');

  /// The active regions, in the coordinates of the app's view.
  static List<Rect> of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_ReservedRegionsScope>()
          ?.regions ??
      const [];

  /// How far content at [rect] (in the view's coordinates) must stay from its
  /// own sides, or from its top with [Axis.vertical], to clear [regions].
  static EdgeInsets insetsFor(
    List<Rect> regions,
    Rect rect, {
    Axis axis = Axis.horizontal,
  }) {
    var left = 0.0, top = 0.0, right = 0.0;
    for (final region in regions) {
      if (!region.overlaps(rect)) continue;
      if (axis == Axis.vertical) {
        top = top > region.bottom - rect.top ? top : region.bottom - rect.top;
      } else if (region.center.dx >= rect.center.dx) {
        right = right > rect.right - region.left
            ? right
            : rect.right - region.left;
      } else {
        left = left > region.right - rect.left
            ? left
            : region.right - rect.left;
      }
    }
    return EdgeInsets.fromLTRB(left, top, right, 0);
  }

  @override
  State<ReservedRegions> createState() => _ReservedRegionsState();
}

class _ReservedRegionsState extends State<ReservedRegions> {
  List<Rect> _regions = const [];

  @override
  void initState() {
    super.initState();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
    ReservedRegions._channel.setMethodCallHandler((call) async {
      if (call.method == 'update') _update(call.arguments);
    });
    ReservedRegions._channel
        .invokeMethod<List<Object?>>('get')
        .then(_update)
        .catchError((Object _) {}); // Not on this platform or engine.
  }

  @override
  void dispose() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      ReservedRegions._channel.setMethodCallHandler(null);
    }
    super.dispose();
  }

  void _update(Object? raw) {
    if (!mounted || raw is! List) return;
    final regions = [
      for (final r in raw.whereType<Map<Object?, Object?>>())
        Rect.fromLTRB(
          (r['left'] as num).toDouble(),
          (r['top'] as num).toDouble(),
          (r['right'] as num).toDouble(),
          (r['bottom'] as num).toDouble(),
        ),
    ];
    if (listEquals(regions, _regions)) return;
    setState(() => _regions = regions);
  }

  @override
  Widget build(BuildContext context) {
    Widget child = widget.child;
    if (_regions.isNotEmpty) {
      // An app bar's toolbar sits right under the top safe area.
      final media = MediaQuery.of(context);
      final toolbar = Rect.fromLTWH(
        0,
        media.padding.top,
        media.size.width,
        kToolbarHeight,
      );
      final insets = ReservedRegions.insetsFor(_regions, toolbar);
      if (insets.right > 0) {
        final theme = Theme.of(context);
        child = Theme(
          data: theme.copyWith(
            appBarTheme: theme.appBarTheme.copyWith(
              actionsPadding: EdgeInsets.only(right: insets.right),
            ),
          ),
          child: child,
        );
      }
    }
    return _ReservedRegionsScope(regions: _regions, child: child);
  }
}

class _ReservedRegionsScope extends InheritedWidget {
  const _ReservedRegionsScope({required this.regions, required super.child});

  final List<Rect> regions;

  @override
  bool updateShouldNotify(_ReservedRegionsScope oldWidget) =>
      !listEquals(regions, oldWidget.regions);
}

/// Pads [child] so it stays clear of [ReservedRegions] where it sits.
///
/// With [Axis.horizontal] (the default) [child] narrows on the side a region
/// covers: use it for a bar or header row that fills its width. With
/// [Axis.vertical] [child] moves down below the region. Inside a scroll view
/// it uses its position when scrolled to the top.
class AvoidReservedRegions extends StatefulWidget {
  const AvoidReservedRegions({
    super.key,
    this.axis = Axis.horizontal,
    required this.child,
  });

  final Axis axis;
  final Widget child;

  @override
  State<AvoidReservedRegions> createState() => _AvoidReservedRegionsState();
}

class _AvoidReservedRegionsState extends State<AvoidReservedRegions> {
  EdgeInsets _insets = EdgeInsets.zero;
  List<Rect> _regions = const [];
  Animation<double>? _routeAnimation;
  Rect? _lastRect;
  bool _measuring = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _regions = ReservedRegions.of(context);
    MediaQuery.sizeOf(context); // Measure again when the view resizes.
    final animation = ModalRoute.of(context)?.animation;
    if (animation != _routeAnimation) {
      _routeAnimation?.removeStatusListener(_onRouteStatus);
      _routeAnimation = animation?..addStatusListener(_onRouteStatus);
    }
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    super.dispose();
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status.isCompleted) _scheduleMeasure();
  }

  void _scheduleMeasure() {
    if (_measuring || _regions.isEmpty) return;
    _measuring = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => _measure())
      ..scheduleFrame();
  }

  /// Where the child rests: its place on screen, scrolled back to the top.
  Rect? _restingRect() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    var rect = box.localToGlobal(Offset.zero) & box.size;
    final scroll = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (scroll != null &&
        scroll.hasPixels &&
        scroll.axisDirection == AxisDirection.down) {
      rect = rect.shift(Offset(0, scroll.pixels));
    }
    return rect.isFinite ? rect : null;
  }

  // Page transitions and sheets move the child without rebuilding it, so
  // measure each frame until it holds still, then pad for that place.
  void _measure() {
    _measuring = false;
    if (!mounted) return;
    final rect = _restingRect();
    final last = _lastRect;
    _lastRect = rect;
    if (rect == null) return; // Off screen: measure on the next build.
    if (last == null || !_near(rect.topLeft, last.topLeft)) {
      _scheduleMeasure();
      return;
    }
    final insets = ReservedRegions.insetsFor(_regions, rect, axis: widget.axis);
    if (_near(
          Offset(insets.left, insets.top),
          Offset(_insets.left, _insets.top),
        ) &&
        (insets.right - _insets.right).abs() < 0.5) {
      return;
    }
    setState(() => _insets = insets);
  }

  static bool _near(Offset a, Offset b) => (a - b).distance < 0.5;

  @override
  Widget build(BuildContext context) {
    if (_regions.isEmpty) {
      _insets = EdgeInsets.zero;
    } else {
      _lastRect = null;
      _scheduleMeasure();
    }
    // Always a Padding, so the child keeps its state when regions appear.
    return Padding(padding: _insets, child: widget.child);
  }
}
