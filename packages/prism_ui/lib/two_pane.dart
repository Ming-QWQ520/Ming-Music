import 'package:flutter/widgets.dart';

import 'adaptive.dart';
import 'shape.dart';
import 'theme_data.dart';

const double _dividerHitWidth = 12;

/// A master list beside the detail it opens, with a divider the finger can
/// drag to rebalance them and a double tap to put it back where it started.
///
/// Below [BuildContext.canShowTwoPane] only [master] is laid out: a phone keeps
/// pushing its details over the list, so the caller routes there instead.
class TwoPaneScaffold extends StatefulWidget {
  const TwoPaneScaffold({
    super.key,
    required this.master,
    required this.detail,
    this.initialMasterWidth = 380,
    this.minMasterWidth = 320,
    this.maxMasterWidth = 460,
    this.onMasterWidthChanged,
  });

  final Widget master;
  final Widget detail;
  final double initialMasterWidth;
  final double minMasterWidth;
  final double maxMasterWidth;
  final ValueChanged<double>? onMasterWidthChanged;

  @override
  State<TwoPaneScaffold> createState() => _TwoPaneScaffoldState();
}

class _TwoPaneScaffoldState extends State<TwoPaneScaffold> {
  double? _masterWidth;

  double _clampWidth(double value, double maxWidth) => value.clamp(
    widget.minMasterWidth,
    maxWidth < widget.minMasterWidth ? widget.minMasterWidth : maxWidth,
  );

  @override
  Widget build(BuildContext context) {
    if (!context.canShowTwoPane) {
      return widget.master;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        // The master never takes more than half: the detail is the part that
        // has to stay readable.
        final ceiling = constraints.maxWidth * 0.5;
        final width = _clampWidth(
          _masterWidth ?? widget.initialMasterWidth,
          ceiling,
        );
        return Row(
          children: [
            SizedBox(width: width, child: widget.master),
            _PaneDivider(
              onDrag: (delta) {
                setState(
                  () => _masterWidth = _clampWidth(width + delta, ceiling),
                );
                widget.onMasterWidthChanged?.call(_masterWidth ?? width);
              },
              onReset: () {
                setState(() => _masterWidth = widget.initialMasterWidth);
                widget.onMasterWidthChanged?.call(widget.initialMasterWidth);
              },
            ),
            Expanded(child: widget.detail),
          ],
        );
      },
    );
  }
}

class _PaneDivider extends StatefulWidget {
  const _PaneDivider({required this.onDrag, required this.onReset});

  final ValueChanged<double> onDrag;
  final VoidCallback onReset;

  @override
  State<_PaneDivider> createState() => _PaneDividerState();
}

class _PaneDividerState extends State<_PaneDivider> {
  bool _hovered = false;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => setState(() => _dragging = true),
        onHorizontalDragUpdate: (details) => widget.onDrag(details.delta.dx),
        onHorizontalDragEnd: (_) => setState(() => _dragging = false),
        onHorizontalDragCancel: () => setState(() => _dragging = false),
        onDoubleTap: widget.onReset,
        child: SizedBox(
          width: _dividerHitWidth,
          child: Center(
            child: SizedBox(
              width: 1,
              height: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _hovered || _dragging
                      ? scheme.outline
                      : scheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The rounded panel a pane's own content sits on, when a host wants the two
/// halves visibly separated rather than merely divided.
class PaneSurface extends StatelessWidget {
  const PaneSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: Theme.of(context).colorScheme.surface,
        shape: AppShape.all(AppCorner.lg),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppCorner.lg),
        child: child,
      ),
    );
  }
}
