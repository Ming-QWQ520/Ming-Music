import 'package:flutter/widgets.dart';
import 'package:prism_ui/text_selection_controls.dart' show isDesktopPlatform;

/// The window's size class in Material 3's terms, cut where a page's own
/// column fits: [SideSheet] holds 360..560 and the navigation sidebar 48 or
/// 220, so from 600 up a page has room to stand beside something.
enum WindowSize { compact, medium, expanded, large }

const double compactMaxWidth = 600;
const double mediumMaxWidth = 840;
const double expandedMaxWidth = 1200;

/// A real tablet, or an unfolded foldable: wide and tall at once, whichever
/// way it is turned. A phone on its side is wide but its shortest side stays
/// in the 360s, so it is not one of these.
///
/// On a desktop window the shortest side says nothing useful (a 1280×720
/// window would be "a phone on its side"), so there the width decides: a
/// window narrower than this reads as a phone, wider as a tablet.
const double tabletMinShortestSide = 600;

/// Two columns take the master's 320..460 and still leave the detail a
/// comfortable reading width.
const double twoPaneMinWidth = 720;

/// Which shape a window is drawn in, when a host pins it instead of letting the
/// size decide.
///
/// A pin changes the *shape* only — sidebar, content column, two panes. It does
/// not touch the dialog metric a touch platform uses (`ViewScope.isMobile`
/// stays the host's own call), so a phone pinned to the tablet shape keeps the
/// same full-height sheets a real tablet gets.
enum AdaptiveLayout {
  /// Whatever the window is: a phone keeps the dock, a tablet the sidebar.
  auto,

  /// The tablet shape on any window: a sidebar down the start edge and, once
  /// the window is at least [twoPaneMinWidth] wide, two panes.
  tablet,

  /// The phone shape on any window: the dock across the foot, one full column.
  phone,
}

/// Pins [AdaptiveLayout] for every widget below it.
///
/// Optional by design: a host that installs none keeps the size-driven
/// behaviour, and so do `prism_ui`'s own widget tests.
class AdaptiveLayoutScope extends InheritedWidget {
  const AdaptiveLayoutScope({
    super.key,
    required this.layout,
    required super.child,
  });

  final AdaptiveLayout layout;

  /// The pin in force, or [AdaptiveLayout.auto] when no scope is above
  /// [context].
  static AdaptiveLayout of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AdaptiveLayoutScope>()
          ?.layout ??
      AdaptiveLayout.auto;

  @override
  bool updateShouldNotify(AdaptiveLayoutScope oldWidget) =>
      layout != oldWidget.layout;
}

/// Whether [size] alone asks for the tablet shape.
///
/// A touch device rotates, so its shortest side decides; a desktop window is
/// resized instead of rotated, so its width does.
bool isTabletSized(Size size) => isDesktopPlatform
    ? size.width >= tabletMinShortestSide
    : size.shortestSide >= tabletMinShortestSide;

/// The shape [size] gets once [layout] has had its say.
bool usesTabletLayoutFor(
  Size size, {
  AdaptiveLayout layout = AdaptiveLayout.auto,
}) => switch (layout) {
  AdaptiveLayout.auto => isTabletSized(size),
  AdaptiveLayout.tablet => true,
  AdaptiveLayout.phone => false,
};

/// The widest a picture or a video is drawn in a content column, so a wide
/// column does not turn a 4:3 photo into something a screen tall.
const double mediaMaxWidth = 720;

const double _mediumContentWidth = 680;
const double _expandedContentWidth = 760;
const double _largeContentWidth = 840;

WindowSize windowSizeOf(double width) {
  if (width < compactMaxWidth) {
    return WindowSize.compact;
  }
  if (width < mediumMaxWidth) {
    return WindowSize.medium;
  }
  if (width < expandedMaxWidth) {
    return WindowSize.expanded;
  }
  return WindowSize.large;
}

/// Whether navigation takes a sidebar.
///
/// A tablet keeps one whichever way it is turned, so its shortest side
/// decides it; a desktop window is resized instead of rotated, so its width
/// does (`isTabletSized`, and `isDesktopPlatform` is `defaultTargetPlatform`-
/// based, so widget tests keep the touch rule).
extension AdaptiveView on BuildContext {
  WindowSize get windowSize => windowSizeOf(MediaQuery.sizeOf(this).width);

  /// A host's [AdaptiveLayoutScope] wins over the size: that is how a
  /// "tablet mode" switch keeps a tablet in the phone shape, or gives a phone
  /// the sidebar.
  bool get usesNavigationRail => usesTabletLayoutFor(
    MediaQuery.sizeOf(this),
    layout: AdaptiveLayoutScope.of(this),
  );

  /// Whether a page can stand beside its own list. A pinned tablet shape still
  /// needs the width: two columns at 412 cannot be read.
  bool get canShowTwoPane =>
      usesNavigationRail && MediaQuery.sizeOf(this).width >= twoPaneMinWidth;

  /// The width a page centres its content within. A phone, including one on
  /// its side, gets the whole screen, so nothing moves from where it is now.
  double get contentMaxWidth {
    if (!usesNavigationRail) {
      return double.infinity;
    }
    return switch (windowSize) {
      WindowSize.compact => double.infinity,
      WindowSize.medium => _mediumContentWidth,
      WindowSize.expanded => _expandedContentWidth,
      WindowSize.large => _largeContentWidth,
    };
  }

  /// A page's horizontal inset. A phone keeps the 14 it has; a content column
  /// opens up as it grows.
  double get pageHorizontalPadding {
    if (!usesNavigationRail) {
      return 14;
    }
    return switch (windowSize) {
      WindowSize.compact => 14,
      WindowSize.medium => 20,
      WindowSize.expanded => 24,
      WindowSize.large => 32,
    };
  }
}

/// How many tiles a grid fits across [availableWidth], so a count fixed for a
/// phone does not leave a tablet with tiles a phone wide.
int gridColumnsFor(
  double availableWidth, {
  double minTile = 160,
  int min = 1,
  int max = 6,
}) {
  if (!availableWidth.isFinite || availableWidth <= 0) {
    return min;
  }
  return (availableWidth / minTile).floor().clamp(min, max);
}

/// The width a picture or a video may take inside [availableWidth].
double mediaMaxWidthFor(double availableWidth) {
  if (!availableWidth.isFinite) {
    return mediaMaxWidth;
  }
  return availableWidth.clamp(0, mediaMaxWidth);
}

/// Centres [child] in a content column no wider than the page may use, filling
/// what is left over with [backgroundColor] when one is given.
///
/// A page keeps the width it has today on a phone ([contentMaxWidth] is
/// infinite there), so this only narrows a real tablet. The child still gets
/// tight constraints, as it would have had full width: a `PrismScaffold` frame
/// is a `Stack` of `Positioned` children and collapses under loose ones.
class ContentColumn extends StatelessWidget {
  const ContentColumn({super.key, required this.child, this.backgroundColor});

  final Widget child;

  /// Paints the gutters beside the column, for a page that would otherwise
  /// show through to whatever it was pushed over.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final maxWidth = context.contentMaxWidth;
    final background = backgroundColor;
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final width = maxWidth < available ? maxWidth : available;
        final column = Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
            child: child,
          ),
        );
        if (background == null || width >= available) {
          return column;
        }
        return ColoredBox(color: background, child: column);
      },
    );
  }
}
