import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'adaptive.dart';
import 'inherited.dart';
import 'navigation_dock.dart';
import 'sidebar.dart';
import 'view_scope.dart';

/// A shell that swaps its navigation for the room it has: a dock across the
/// foot on a phone, a sidebar down the start edge on a tablet.
///
/// Both forms report the same three gestures. The dock's own tap handling is
/// left alone and the other two are worked out from the bar's layout, which is
/// why [dockIndexAt] and [railIndexAt] live next to the widgets they measure.
class AdaptiveShellScaffold extends StatefulWidget {
  const AdaptiveShellScaffold({
    super.key,
    required this.body,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.onDoubleTap,
    this.onLongPress,
    this.onRailToggle,
    this.railExpanded,
    this.dockWrapper,
    this.glassStyle,
    this.tintSelection = false,
    this.capped = true,
  });

  /// The pages, which are centred in a [ContentColumn] over what the
  /// navigation leaves.
  final Widget body;

  /// Whether [body] is centred in a content column. A host already showing two
  /// panes turns this off: each pane is narrow enough on its own, and capping
  /// the pair would waste the room the tablet has.
  final bool capped;

  final List<NavigationDockDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// A second tap on the same destination inside [doubleTapWindow]. On the
  /// sidebar this is the only way to ask again for the page already showing.
  final ValueChanged<int>? onDoubleTap;

  /// A press held on a destination for [longPressDelay].
  final ValueChanged<int>? onLongPress;

  /// Told after the sidebar's toggle was pressed, for a host that keeps the
  /// choice itself. It is still called when [railExpanded] is null, and then
  /// the scaffold has already flipped its own.
  final VoidCallback? onRailToggle;

  /// Null lets the scaffold keep the sidebar's width itself; give a value to
  /// drive it from outside through [onRailToggle].
  final bool? railExpanded;

  /// Decorates the dock before it is placed, for a host that hides it as its
  /// pages scroll. The sidebar has no counterpart: a rail that slid away would
  /// take the only navigation with it.
  final Widget Function(BuildContext context, Widget dock)? dockWrapper;

  final NavigationDockGlassStyle? glassStyle;
  final bool tintSelection;

  static const Duration doubleTapWindow = Duration(milliseconds: 320);
  static const Duration longPressDelay = Duration(milliseconds: 480);

  @override
  State<AdaptiveShellScaffold> createState() => _AdaptiveShellScaffoldState();
}

class _AdaptiveShellScaffoldState extends State<AdaptiveShellScaffold> {
  bool _expanded = false;

  bool get _railExpanded => widget.railExpanded ?? _expanded;

  void _toggleRail() {
    widget.onRailToggle?.call();
    if (widget.railExpanded == null) {
      setState(() => _expanded = !_expanded);
    }
  }

  @override
  Widget build(BuildContext context) {
    return context.usesNavigationRail ? _rail(context) : _dock(context);
  }

  Widget _dock(BuildContext context) {
    final count = widget.destinations.length;
    final dock = _NavProbe(
      indexAt: (local, size) => dockIndexAt(local, count, size),
      onDoubleTap: widget.onDoubleTap,
      onLongPress: widget.onLongPress,
      child: NavigationDock(
        destinations: widget.destinations,
        selectedIndex: widget.selectedIndex,
        onSelected: widget.onSelected,
        tintSelection: widget.tintSelection,
        glassStyle: widget.glassStyle,
      ),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: BottomInsetScope(
            inset: NavigationDock.insetOf(context),
            child: _maybeCapped(widget.body),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: widget.dockWrapper?.call(context, dock) ?? dock,
        ),
      ],
    );
  }

  Widget _rail(BuildContext context) {
    final count = widget.destinations.length;
    return Row(
      children: [
        _NavProbe(
          indexAt: (local, size) => railIndexAt(
            local,
            count: count,
            paneWidth: size.width,
            textScaler: MediaQuery.textScalerOf(context),
            windowControls: ViewScope.windowControlsOf(context),
            // 侧栏自己套了 SafeArea，状态栏那一段也在探针盒子里。
            safeArea: MediaQuery.paddingOf(context),
          ),
          onDoubleTap: widget.onDoubleTap,
          onLongPress: widget.onLongPress,
          child: NavigationSidebar(
            destinations: [
              for (final destination in widget.destinations)
                SidebarDestination(
                  glyph: destination.glyph,
                  label: destination.label,
                  icon: destination.icon,
                ),
            ],
            selectedIndex: widget.selectedIndex,
            expanded: _railExpanded,
            onSelected: widget.onSelected,
            // 没接 onRailToggle 时默认自己收起/展开，别把开关做成死按钮。
            onToggle: _toggleRail,
            windowControls: ViewScope.windowControlsOf(context),
          ),
        ),
        Expanded(child: _maybeCapped(widget.body)),
      ],
    );
  }

  Widget _maybeCapped(Widget child) =>
      widget.capped ? ContentColumn(child: child) : child;
}

/// Reports the two gestures [NavigationDock] and [NavigationSidebar] leave to
/// their host: a repeated tap and a held press.
class _NavProbe extends StatefulWidget {
  const _NavProbe({
    required this.indexAt,
    required this.onDoubleTap,
    required this.onLongPress,
    required this.child,
  });

  final int Function(Offset local, Size size) indexAt;
  final ValueChanged<int>? onDoubleTap;
  final ValueChanged<int>? onLongPress;
  final Widget child;

  @override
  State<_NavProbe> createState() => _NavProbeState();
}

class _NavProbeState extends State<_NavProbe> {
  /// A finger that slides further than this is dragging the bar, not tapping.
  static const double _moveCancelDistance = 12;

  Timer? _longPress;
  Offset? _start;
  int _pressIndex = -1;
  int _lastIndex = -1;
  DateTime? _lastAt;

  @override
  void dispose() {
    _longPress?.cancel();
    super.dispose();
  }

  int _indexOf(Offset global) {
    final box = context.findRenderObject();
    if (box is! RenderBox) {
      return -1;
    }
    return widget.indexAt(box.globalToLocal(global), box.size);
  }

  void _cancelPress() {
    _longPress?.cancel();
    _longPress = null;
    _start = null;
    _pressIndex = -1;
  }

  void _handleDown(PointerDownEvent event) {
    _cancelPress();
    final index = _indexOf(event.position);
    if (index < 0) {
      return;
    }
    _start = event.position;
    _pressIndex = index;
    if (widget.onLongPress == null) {
      return;
    }
    _longPress = Timer(AdaptiveShellScaffold.longPressDelay, () {
      _longPress = null;
      final pressed = _pressIndex;
      _cancelPress();
      if (pressed >= 0) {
        unawaited(HapticFeedback.mediumImpact());
        widget.onLongPress!(pressed);
      }
    });
  }

  void _handleMove(PointerMoveEvent event) {
    final start = _start;
    if (start == null) {
      return;
    }
    if ((event.position - start).distance > _moveCancelDistance) {
      _cancelPress();
    }
  }

  void _handleUp(PointerUpEvent event) {
    final index = _pressIndex;
    _cancelPress();
    if (index < 0 || widget.onDoubleTap == null) {
      return;
    }
    final now = DateTime.now();
    final lastAt = _lastAt;
    if (_lastIndex == index &&
        lastAt != null &&
        now.difference(lastAt) <= AdaptiveShellScaffold.doubleTapWindow) {
      _lastIndex = -1;
      _lastAt = null;
      unawaited(HapticFeedback.lightImpact());
      widget.onDoubleTap!(index);
      return;
    }
    _lastIndex = index;
    _lastAt = now;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _handleDown,
      onPointerMove: _handleMove,
      onPointerUp: _handleUp,
      onPointerCancel: (_) => _cancelPress(),
      child: widget.child,
    );
  }
}
