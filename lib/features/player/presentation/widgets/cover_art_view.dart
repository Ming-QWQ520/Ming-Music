/// 播放页封面视图：按 NpCoverStyle 渲染两种样式（需求收敛）——
///  - square：正方形大图（无圆角，Apple Music 风格）；
///  - rounded：正方形带圆角（**默认样式**）。
///（需求：圆形/黑胶等其它样式已全部移除）
///
/// 第十八批需求：自定义封面大小与封面投影设置项移除 ——
/// 封面固定比例缩放（[kCoverScale]，第十九批定为 106%）、投影恒开。
///
/// 方形封面动态（需求加大幅度）：
///  - 播放时封面保持尺寸（scale 1.0）；
///  - 暂停时明显缩小（AnimatedScale 平滑过渡，950ms，第三十五批）；
///
/// Hero（需求）：与 Mini 播放条同 tag —— 路由转场时封面从底部无缝放大。
library;

import 'package:flutter/material.dart';

import '../../../../core/widgets/cover_image.dart';
import '../../domain/np_settings.dart';
import 'mini_player.dart' show heroTagOf;

/// 方形封面圆角比例（与封面边长的比值，观感对齐 Apple Music）
const double kSquareCoverRadiusRatio = 0.055;

/// 封面尺寸比例（第十九批需求：封面大小固定 106%，自定义项已移除；
/// 第十八批曾为 110%，按用户反馈回调）。乘 0.92 呼吸收窄后实际渲染
/// ≈ 0.975 × 基准尺寸。
const double kCoverScale = 1.06;

class CoverArtView extends StatelessWidget {
  const CoverArtView({
    super.key,
    required this.style,
    required this.playing,
    required this.size,
    this.cover,
    this.scale = kCoverScale,
    this.shadow = true,
    this.onLongPress,
    this.hero = true,
  });

  final NpCoverStyle style;
  final bool playing;
  final double size;
  final String? cover;
  final double scale;
  final bool shadow;

  /// 长按封面 → 全屏查看 + 保存（需求）
  final VoidCallback? onLongPress;

  /// 是否包 Hero（列表轮播中同封面出现多份时无需关；默认开）
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final double s = size * scale.clamp(0.70, 1.20);

    // 需求：方形/方形圆角两种样式（圆角比例 5.5%），暂停时明显缩小
    Widget child = _FlatCover(
      cover: cover,
      size: s * 0.92,
      radius: style == NpCoverStyle.rounded
          ? s * 0.92 * kSquareCoverRadiusRatio
          : 0,
      shadow: shadow,
      shrinkOnPause: true,
      playing: playing,
    );

    if (hero) {
      child = Hero(tag: heroTagOf(cover), child: child);
    }

    if (onLongPress == null) return child;
    return GestureDetector(onLongPress: onLongPress, child: child);
  }
}

class _FlatCover extends StatelessWidget {
  const _FlatCover({
    required this.cover,
    required this.size,
    required this.radius,
    required this.shadow,
    required this.playing,
    this.shrinkOnPause = false,
  });

  final String? cover;
  final double size;
  final double radius;
  final bool shadow;
  final bool playing;

  /// 方形样式专属：暂停时缩小（需求：加大幅度 → scale 0.90）
  final bool shrinkOnPause;

  @override
  Widget build(BuildContext context) {
    final double effRadius = radius.clamp(0.0, size / 2);

    final Widget content = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: effRadius > 0 ? BorderRadius.circular(effRadius) : null,
        boxShadow: shadow
            ? <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: effRadius > 0
            ? BorderRadius.circular(effRadius)
            : BorderRadius.zero,
        // keepOldWhileLoading：切歌时保留旧封面直到新封面就绪（防闪占位；
        // 本组件仅用于播放页大封面）
        child: CoverImage(
          src: cover,
          size: size,
          radius: 0,
          coverSize: CoverSize.large,
          keepOldWhileLoading: true,
        ),
      ),
    );

    if (!shrinkOnPause) return content;
    // 需求：暂停时明显缩小（播放 scale 1.0 ↔ 暂停 scale 0.90）
    // 需求（本批）：缩放过渡减慢 —— 旧 300ms 太快显得突兀，改为 1s
    // 从容过渡（easeOutCubic 起步快收尾缓，观感自然）。
    return AnimatedScale(
      scale: playing ? 1.0 : 0.90,
      // 第三十五批需求：暂停/播放缩放动画时间减少 0.05s（1000→950ms）
      duration: const Duration(milliseconds: 950),
      curve: Curves.easeOutCubic,
      child: content,
    );
  }
}
