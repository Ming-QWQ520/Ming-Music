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
          )
        ],
      ),
      child: child,
    );
  }
}
