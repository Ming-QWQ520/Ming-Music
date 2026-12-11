/// 条形液态玻璃底板（Glassmorphism 封装）。
///
/// ⚠️ 避坑指南 2 —— 性能深坑：
/// 玻璃层极度消耗 GPU，本组件**只允许**用于：
///   1. Mini 播放条
///   2. 底部弹出的详情 Sheet
/// 严禁在整页背景上使用。
///
/// 需求（第三十二批）：prism_ui 液态玻璃 —— 与 FlClash 同源。
/// 需求（第三十六批）：完全仿照 hobo 项目的液态玻璃体系 ——
///  - 渲染档全局固定 standard（hobo：「液态玻璃固定标准档，不再让用户
///    分级」），third-party crystal 配方自带 deepRefraction/keepDispersion，
///    标准档即保留完整折射与色散，不再需要 ultra 局部作用域 hack；
///  - Mini 条底板与导航坞同配方：dock 选择清透液态玻璃（crystal）时，
///    Mini 条同步切换 `LiquidGlassStyle.crystalBar(frost, refraction)`，
///    prism 磨砂档保持 `LiquidGlassStyle.pill`；
///  - 玻璃关闭（GlassMode.none）时回退 70% 半透明实底（需求第二十九批），
///    不创建任何玻璃层。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' as pri;

import '../../features/settings/providers/settings_providers.dart';

/// Material `ColorScheme` → prism_ui `ColorScheme` 最小适配（公开单源）。
///
/// prism_ui 的玻璃样式（LiquidGlassStyle.pill / crystalBar）与 fallback
/// Surface 的 colorOf 消费 brightness + surface 体系角色；其余角色直传
/// Material 同名角色，保证未来 prism 组件加深接入时角色语义一致。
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

/// 当前玻璃体系下与导航坞同配方的条形玻璃样式（crystal 时带磨砂/折射）。
///
/// dock（prism_ui NavigationDock 内部）与 Mini 条（本文件
/// [LiquidGlassBarPanel]）都消费同一颗 `pri.DockGlassPreset`，保证底栏两块
/// 玻璃观感完全一致 —— hobo 的底栏即该语义（dock crystalBar + 同源样式）。
pri.LiquidGlassStyle dockRecipeGlassStyle(
  BuildContext context,
  WidgetRef ref,
) {
  final pri.ColorScheme scheme = asPriScheme(Theme.of(context).colorScheme);
  final pri.DockGlassPreset preset = ref.watch(dockGlassStyleProvider);
  if (preset == pri.DockGlassPreset.crystal) {
    return pri.LiquidGlassStyle.crystalBar(
      scheme,
      frost: ref.watch(dockFrostAmountProvider),
      refraction: ref.watch(dockRefractionAmountProvider),
    );
  }
  return pri.LiquidGlassStyle.pill(scheme);
}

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
    //   1. 液态玻璃总开关开启（glassEnabledProvider，hobo「模糊效果」语义）；
    //   2. 处于 LiquidGlassScope 作用域内（app.dart 已全局接线；
    //      测试环境/未接线场景回退实底，防裸 pane 无采样层）。
    final bool scoped = pri.LiquidGlassScope.of(context);
    final bool glass = ref.watch(glassEnabledProvider) && scoped;

    if (glass) {
      // 与导航坞同配方：crystal 档为 crystalBar(frost, refraction)，
      // prism 磨砂档为 pill —— 底栏两块玻璃观感一致（hobo 同语义）。
      return pri.LiquidGlass(
        style: dockRecipeGlassStyle(context, ref),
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

/// 圆形按键（第三十六批需求：去除播放页面按键全面 FlClash 玻璃化 ——
/// 播放页统一回归半透明圆底裸键，不再接 prism 玻璃层）：
///  - 白 10% 半透明圆底（观感对齐 Apple Music 播放页按键），零 GPU 玻璃
///    开销；
///  - [busy] 时以转圈替代图标。
class GlassIconButton extends ConsumerWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    // 与 prism TonalButtonSize.bar 同规格 —— 键 44dp / 图标 24dp
    this.size = 44,
    this.iconSize = 24,
    this.iconColor,
    this.busy = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  /// 按键直径
  final double size;

  final double iconSize;

  /// 图标颜色（默认白，播放页深色模糊背景上可读）
  final Color? iconColor;

  /// 加载中：以转圈替代图标（尺寸随 iconSize 收缩）
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Color fg = iconColor ?? Colors.white;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.10),
      ),
      child: SizedBox(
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
      ),
    );
  }
}
