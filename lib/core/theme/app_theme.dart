/// Material Design 3 主题构建。
///
/// 设计语言：深邃沉浸底色 + 紫罗兰主色 + 大圆角 + 轻微表面渐变，
/// 呼应 Zephyr-Music 的高级感方向。
library;

import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

class AppTheme {
  AppTheme._();

  static const Color seedColor = AppConstants.brandColor;

  /// 未启用图片背景时的页面底色（亮/暗）
  static const Color lightScaffold = Color(0xFFF6F5FB);
  static const Color darkScaffoldFallback = Color(0xFF121212);

  // 需求（第三十六批）：深色模式不要棕色 —— M3 fromSeed(品牌红) 的暗色
  // 中性色盘带暖色调（surface 容器偏棕）。深色模式整体改为**黑偏灰**的
  // 纯中性色阶（不随种子色相偏移），主色/强调色仍用品牌红不变。
  static const Color darkSurfaceLowest = Color(0xFF0C0C0D);
  static const Color darkSurfaceDim = Color(0xFF0E0E0F);
  static const Color darkSurfaceLow = Color(0xFF171718);
  static const Color darkSurfaceBase = Color(0xFF121213);
  static const Color darkSurfaceContainer = Color(0xFF1C1C1E);
  static const Color darkSurfaceHigh = Color(0xFF242426);
  static const Color darkSurfaceHighest = Color(0xFF2C2C2F);
  static const Color darkSurfaceBright = Color(0xFF262628);
  static const Color darkOnSurfaceVariant = Color(0xFFC6C6C8);
  static const Color darkOutlineVariant = Color(0xFF3A3A3C);

  /// [transparentScaffold]：需求「全局图片背景（除播放页外）」启用时，
  /// 页面底色透明化以透出 builder 层的背景图；未启用时保持实色底。
  static ThemeData light({bool transparentScaffold = false}) =>
      _base(Brightness.light, transparentScaffold: transparentScaffold);

  static ThemeData dark({bool transparentScaffold = false}) =>
      _base(Brightness.dark, transparentScaffold: transparentScaffold);

  static ThemeData _base(
    Brightness brightness, {
    bool transparentScaffold = false,
  }) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    final bool isDark = brightness == Brightness.dark;

    // 需求（第三十六批）：深色模式中性色阶改为黑偏灰（去种子暖棕调）。
    // 只覆盖中性角色（surface 系/描边/次要文字），主色强调色保持品牌红。
    final ColorScheme effectiveScheme = isDark
        ? scheme.copyWith(
            surface: darkSurfaceBase,
            surfaceDim: darkSurfaceDim,
            surfaceBright: darkSurfaceBright,
            surfaceContainerLowest: darkSurfaceLowest,
            surfaceContainerLow: darkSurfaceLow,
            surfaceContainer: darkSurfaceContainer,
            surfaceContainerHigh: darkSurfaceHigh,
            surfaceContainerHighest: darkSurfaceHighest,
            onSurface: Colors.white,
            onSurfaceVariant: darkOnSurfaceVariant,
            outline: const Color(0xFF8C8C8E),
            outlineVariant: darkOutlineVariant,
            inverseSurface: const Color(0xFFE8E8EA),
          )
        : scheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: effectiveScheme,
      scaffoldBackgroundColor: transparentScaffold
          ? Colors.transparent
          : (isDark ? darkScaffoldFallback : lightScaffold),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
          letterSpacing: 0.2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface.withValues(alpha: 0.85),
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(
          color: scheme.onSurface.withValues(alpha: 0.55),
        ),
        selectedLabelTextStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: scheme.onSurface.withValues(alpha: 0.55),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark
            ? Colors.white.withValues(alpha: 0.055)
            : Colors.white.withValues(alpha: 0.9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 3.5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      // 需求：全部弹出框（不限类型）透明度统一 50% —— AlertDialog
      // 本体背景取 surface 的 50% 透明；底部 Sheet 由 GlassSheet 统一
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.onSurface.withValues(alpha: 0.08),
        thickness: 1,
        space: 1,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
