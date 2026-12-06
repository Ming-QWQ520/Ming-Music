/// 条形液态玻璃底板（Glassmorphism 封装）。
///
/// ⚠️ 避坑指南 2 —— 性能深坑：
/// 玻璃层极度消耗 GPU，本组件**只允许**用于：
///   1. Mini 播放条
///   2. 底部弹出的详情 Sheet
/// 严禁在整页背景上使用。
///
/// 需求（第三十二批）：prism_ui 液态玻璃 —— 与 FlClash 同源。
/// 玻璃开启（三档设置非「关闭」且处于 LiquidGlassScope 作用域内）时接
/// prism_ui `LiquidGlass`（shader 折射玻璃，LiquidGlassStyle.pill 即
/// FlClash 导航坞同款配方）；关闭/未接线（测试环境）时回退 70% 半透明
/// 实底（需求第二十九批），不创建任何玻璃层。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' as pri;

import '../../features/settings/providers/settings_providers.dart';

/// Material `ColorScheme` → prism_ui `ColorScheme` 最小适配（公开单源）。
///
/// prism_ui 的玻璃样式（LiquidGlassStyle.pill）与 fallback Surface 的
/// colorOf 消费 brightness + surface 体系角色；其余角色直传 Material
/// 同名角色，保证未来 prism 组件加深接入时角色语义一致。
pri.ColorScheme asPriScheme(ColorScheme m) => pri.ColorScheme(
  brightness: m.brightness,
  primary: m.primary,
  onPrimary: m.onPrimary,
  secondary: m.secondary,
  onSecondary: m.onSecondary,
  tertiary: m.tertiary,
  onTertiary: m.onTertiary,
  error: m.error,
  onError: m.onError,
  surface: m.surface,
  onSurface: m.onSurface,
  onSurfaceVariant: m.onSurfaceVariant,
  outline: m.outline,
  surfaceDim: m.surfaceDim,
  surfaceBright: m.surfaceBright,
  surfaceContainerLowest: m.surfaceContainerLowest,
  surfaceContainerLow: m.surfaceContainerLow,
  surfaceContainer: m.surfaceContainer,
  surfaceContainerHigh: m.surfaceContainerHigh,
  surfaceContainerHighest: m.surfaceContainerHighest,
);

class LiquidGlassBarPanel extends ConsumerWidget {
  const LiquidGlassBarPanel({
    super.key,
    required this.child,
    this.borderRadius = 29,
  });

  final Widget child;

  final double borderRadius;

  /// 高亮描边透明度（玻璃态）
  static const double _kBorderAlpha = 0.10;

  /// 投影透明度（玻璃态）—— 高透明底上投影过重会形成一圈“黑边”，
  /// 第十一批已大幅弱化，本批延续该红线
  static const double _kShadowAlpha = 0.10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // prism_ui 玻璃生效条件（双保险）：
    //   1. 玻璃效果三档设置非「关闭」（glassEnabledProvider）；
    //   2. 处于 LiquidGlassScope 作用域内（app.dart 已全局接线；
    //      测试环境/未接线场景回退实底，防裸 pane 无采样层）。
    final bool scoped = pri.LiquidGlassScope.of(context);
    final bool glass = ref.watch(glassEnabledProvider) && scoped;

    if (glass) {
      return pri.LiquidGlass(
        style: pri.LiquidGlassStyle.pill(
          asPriScheme(Theme.of(context).colorScheme),
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        child: child,
      );
    }

    final bool dark = Theme.of(context).brightness == Brightness.dark;

    // 降级（玻璃关闭/未接线）：需求第二十九批透明度 70%（旧 0.90/0.96）
    final Color tint = dark ? const Color(0xFF14101B) : Colors.white;
    const double fillAlpha = 0.70;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: tint.withValues(alpha: fillAlpha),
        border: Border.all(
          color: Colors.white.withValues(alpha: _kBorderAlpha),
          width: 0.8,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: _kShadowAlpha),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// 圆形液态玻璃按键（第三十四批需求：播放页顶栏「收起 / 分享」改为
/// FlClash 同款液态玻璃按键）：
///  - 玻璃开启且处于 LiquidGlassScope 作用域内 → prism_ui [pri.LiquidGlass]
///    `LiquidGlassStyle.regular` 配方（FlClash 页内玻璃键同源），圆形裁剪；
///  - 玻璃关闭 / 未接线 → 白 10% 半透明圆底（观感对齐播放页 hover 反馈），
///    不创建任何玻璃层。
class GlassIconButton extends ConsumerWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    // 需求（第三十五批）：与 FlClash 工具栏按键同规格 —— 键 44dp /
    // 图标 24dp（prism TonalButtonSize.bar 同款数值）
    this.size = 44,
    this.iconSize = 24,
    this.iconColor,
    this.busy = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  /// 按键直径（含玻璃边缘）
  final double size;

  final double iconSize;

  /// 图标颜色（默认白，播放页深色模糊背景上可读）
  final Color? iconColor;

  /// 加载中：以转圈替代图标（尺寸随 iconSize 收缩）
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool scoped = pri.LiquidGlassScope.of(context);
    final bool glass = ref.watch(glassEnabledProvider) && scoped;
    final Color fg = iconColor ?? Colors.white;

    final Widget button = SizedBox(
      width: size,
      height: size,
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: busy
            ? SizedBox(
                width: iconSize * 0.8,
                height: iconSize * 0.8,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: iconSize, color: fg),
      ),
    );

    if (glass) {
      return pri.LiquidGlass(
        style: pri.LiquidGlassStyle.regular(
          asPriScheme(Theme.of(context).colorScheme),
        ),
        borderRadius: BorderRadius.circular(size / 2),
        child: button,
      );
    }

    // 降级：白 10% 半透明圆底（无玻璃层，零 GPU 开销）
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.10),
      ),
      child: button,
    );
  }
}

/// 底部栏玻璃 ultra 档局部作用域（第三十四批需求：FlClash 折射色散还原）。
///
/// prism_ui 在 `LiquidGlassQuality.standard` 档的 shader 前处理中丢弃
/// `dispersion`（`LiquidGlassStyle._standard` 分支），选中镜片的折射色散
/// 只在 ultra 档渲染。FlClash 的观感即 ultra —— 首页底部栏（导航坞 +
/// Mini 条）在此局部作用域内固定按 ultra 渲染，不再随「玻璃效果」
/// 三档设置降档；玻璃关闭时透传（内层不建 scope，防覆盖外层语义）。
class PriUltraGlassScope extends ConsumerWidget {
  const PriUltraGlassScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool on = ref.watch(glassEnabledProvider);
    if (!on) return child;
    return pri.LiquidGlassScope(
      enabled: true,
      quality: pri.LiquidGlassQuality.ultra,
      child: child,
    );
  }
}
