import 'package:flutter/widgets.dart';
import 'package:prism_ui/theme_data.dart';

/// Shifts [base] by [delta] weight steps (1 step = 100 in CSS weight units),
/// clamped to `FontWeight.w100`..`FontWeight.w900`. Zero returns [base] as-is.
FontWeight shiftFontWeight(FontWeight base, int delta) {
  if (delta == 0) return base;
  final current = (base.value ~/ 100) - 1;
  final next = (current + delta).clamp(0, FontWeight.values.length - 1);
  return FontWeight.values[next];
}

/// Propagates an app-wide or preview-scoped font weight offset without touching
/// [ThemeData] (so adjusting weight never triggers [ThemeCrossFade]).
class FontWeightScope extends InheritedWidget {
  const FontWeightScope({
    super.key,
    required this.delta,
    required super.child,
  });

  final int delta;

  static int of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FontWeightScope>()?.delta ?? 0;

  static FontWeight resolve(BuildContext context, FontWeight base) =>
      shiftFontWeight(base, of(context));

  @override
  bool updateShouldNotify(FontWeightScope oldWidget) =>
      delta != oldWidget.delta;
}

/// Apple's iOS Dynamic Type scale at its default size, a dp per point, with
/// two steps it lacks: [display] for a dashboard figure, [pageTitle] for an app
/// bar.
enum AppTextStyle {
  display(40, 44, emphasizedWeight: FontWeight.w700),
  largeTitle(34, 41, emphasizedWeight: FontWeight.w700),
  title1(28, 34, emphasizedWeight: FontWeight.w700),
  pageTitle(24, 30, weight: FontWeight.w600, emphasizedWeight: FontWeight.w700),
  title2(22, 28, emphasizedWeight: FontWeight.w700),
  title3(20, 25),
  headline(17, 22, weight: FontWeight.w600),
  body(17, 22),
  callout(16, 21),
  subheadline(15, 20),
  footnote(13, 18),
  caption1(12, 16),
  caption2(11, 13);

  const AppTextStyle(
    this.size,
    this.leading, {
    this.weight = FontWeight.w400,
    this.emphasizedWeight = FontWeight.w600,
  });

  final double size;
  final double leading;
  final FontWeight weight;
  final FontWeight emphasizedWeight;

  TextStyle of(BuildContext context, {bool emphasized = false}) {
    final theme = Theme.of(context);
    final delta = FontWeightScope.of(context);
    return _apply(
      size < title3.size ? theme.bodyTextStyle : theme.displayTextStyle,
      emphasized: emphasized,
      weightDelta: delta,
    );
  }

  /// For text sized to the shape it marks, such as a letter in an icon.
  static TextStyle custom(
    BuildContext context, {
    required double size,
    required double leading,
    FontWeight weight = FontWeight.w400,
  }) {
    final theme = Theme.of(context);
    final base = size < title3.size
        ? theme.bodyTextStyle
        : theme.displayTextStyle;
    final delta = FontWeightScope.of(context);
    return base.copyWith(
      fontSize: size,
      height: leading / size,
      fontWeight: shiftFontWeight(weight, delta),
      letterSpacing: 0,
    );
  }

  TextStyle _apply(
    TextStyle base, {
    required bool emphasized,
    int weightDelta = 0,
  }) => base.copyWith(
    fontSize: size,
    height: leading / size,
    fontWeight: shiftFontWeight(
      emphasized ? emphasizedWeight : weight,
      weightDelta,
    ),
    letterSpacing: 0,
  );
}
