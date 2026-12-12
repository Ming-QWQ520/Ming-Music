/// 背景系统渲染端（BackgroundProvider 的 UI 侧）：
///  - 三种背景：动态高斯模糊封面 / **流体背景（需求：替代纯色渐变）** / 本地图片；
///  - AnimatedSwitcher 平滑切换；
///  - 模糊封面使用 ImageFiltered（对源图模糊）而非全屏 BackdropFilter，
///    严格遵守避坑指南 2 的性能红线；
///  - 流体背景用多枚径向渐变光斑做 Lissajous 漂移，零滤镜成本（老机型安全）。
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/cover_image.dart';
import '../../../library/domain/track.dart';
import '../../../settings/domain/settings_models.dart';
import '../../../settings/providers/settings_providers.dart';
import '../../domain/np_settings.dart';
import '../../providers/np_settings_providers.dart';
import '../../providers/player_providers.dart';
import '../../services/dominant_color.dart' show dominantColorProvider;

class PlayerBackground extends ConsumerWidget {
  const PlayerBackground({super.key, this.blurFactor = 1, this.dimFactor = 1});

  /// 入场动画系数（0→1）：随全屏播放页打开渐进模糊（Hero + 背景模糊动画）
  final double blurFactor;

  /// 入场动画系数（0→1）：随全屏播放页打开渐进压暗
  final double dimFactor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BackgroundConfig config = ref.watch(backgroundProvider);
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    // 播放页自定义：模糊强度 / 变暗程度（仅对封面模糊与自定义图片背景生效）
    final double bgBlur = ref.watch(
      npSettingsProvider.select((NpPlayerSettings s) => s.bgBlur),
    );
    final double bgDim = ref.watch(
      npSettingsProvider.select((NpPlayerSettings s) => s.bgDim),
    );
    // 需求（第三十五批）：封面主色取色开关
    final bool dominantOn = ref.watch(
      npSettingsProvider.select((NpPlayerSettings s) => s.useDominantColor),
    );
    // 需求（第十九批）：取色时不修改播放页背景 —— 开启（默认）时背景
    // 保持用户设置的模糊封面/流体/图片，主色仅用于叠层与进度条；
    // 关闭时背景本身即主色纵向渐变（第十八批行为）。
    final bool keepsBackground = ref.watch(
      npSettingsProvider.select(
        (NpPlayerSettings s) => s.dominantColorKeepsBackground,
      ),
    );
    // 需求（第十八批）：开启主色取色时播放页背景 = 取色后的颜色背景
    //（Apple Music 同款：背景即封面主色的纵向渐变，替代模糊封面/流体/图片），
    // 进度条已播段仍同源主色。无主色/未开启/背景保持时回落原三种背景。
    final bool colorAsBackground = dominantOn && !keepsBackground;
    final Color? dominant = dominantOn
        ? ref.watch(dominantColorProvider).value
        : null;

    final double f = blurFactor.clamp(0.0, 1.0);
    final double df = dimFactor.clamp(0.0, 1.0);

    final Widget child;
    if (dominant != null && colorAsBackground) {
      child = _DominantColorBackground(
        color: dominant,
        dim: (bgDim / 100) * df,
      );
    } else {
      child = switch (config.type) {
        BackgroundType.blurCover => _BlurCoverBackground(
          cover: track?.cover,
          blurSigma: (bgBlur * f).clamp(0, 40),
          dim: (bgDim / 100) * df,
        ),
        BackgroundType.fluid => _FluidBackground(dim: (bgDim / 100) * df),
        BackgroundType.image => _ImageBackground(
          path: config.imagePath,
          dim: (bgDim / 100) * df,
        ),
      };
    }

    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // 需求（第三十八批）「切歌时短暂显示首页」根治：**永不透明的不透底垫层**
          // 垫在背景层之下 —— 播放页路由 opaque:false，首页在路由下方常驻
          // 绘制，背景层任何一帧半透明（AnimatedSwitcher 交叉淡化/主色切换）
          // 首页就会透出。垫层恒不参与任何动画，保证底层永不露底。
          const ColoredBox(color: Color(0xFF0B0A14)),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 650),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (Widget child, Animation<double> anim) =>
                FadeTransition(opacity: anim, child: child),
            layoutBuilder: (Widget? current, List<Widget> previousChildren) =>
                Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ...previousChildren,
                    if (current != null) current,
                  ],
                ),
            child: Container(
              // 需求「切换歌曲时短暂显示首页」修复：key 不再包含 track.id ——
              // 换歌时不重建背景层（旧实现整层交叉淡化，新图加载期间露出
              // 深色兜底与页面下方路由的叠影，观感像闪回首页）；封面变化由
              // _BlurCoverBackground 内部 CoverImage keepOldWhileLoading
              // 无缝换图（旧图保留到新图就绪），背景类型/自定义图片变化仍走
              // AnimatedSwitcher 平滑过渡。
              // 第三十八批：主色背景不再按颜色值做 key —— 颜色变化由
              // _DominantColorBackground 内部 TweenAnimationBuilder 原位
              // 渐变（不再整层交叉淡化产生透明窗口），key 恒定。
              key: ValueKey<Object>(
                dominant != null && colorAsBackground
                    ? 'dominant-bg'
                    : config.identityKey,
              ),
              color: const Color(0xFF0B0A14),
              child: child,
            ),
          ),
          // 需求（第三十五批）：封面主色渐变叠层（随播放页入场动画同步渐入）。
          // 第十八批：主色已是背景本身时不再叠加（避免双重上色）；
          // 第十九批：背景保持模式下主色叠层恢复生效（第三十五批观感）。
          if (!(dominant != null && colorAsBackground))
            _DominantTintOverlay(dim: df),
        ],
      ),
    );
  }
}

/// 封面主色叠层（第三十五批需求）：主色从上到下渐变压在三种背景之上，
/// 播放页背景颜色取自主色；开关关闭/无主色时零占位；
/// [dim] 为播放页入场动画系数（0→1），叠层同步渐入。
class _DominantTintOverlay extends ConsumerWidget {
  const _DominantTintOverlay({required this.dim});

  final double dim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool enabled = ref.watch(
      npSettingsProvider.select((NpPlayerSettings s) => s.useDominantColor),
    );
    final Color? color = enabled
        ? ref.watch(dominantColorProvider).value
        : null;
    if (color == null || dim <= 0) return const SizedBox.shrink();
    final double a = dim.clamp(0.0, 1.0);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              color.withValues(alpha: 0.30 * a),
              color.withValues(alpha: 0.16 * a),
              color.withValues(alpha: 0.42 * a),
            ],
            stops: const <double>[0.0, 0.5, 1.0],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 主色背景

/// 封面主色背景（第十八批需求：开启取色时播放页背景即主色颜色背景，
/// Apple Music 同款观感 —— 参考图中整页棕色调来自专辑封面主色）：
///  - 纵向三段渐变：上段亮化 +6%、中段主色、下段压暗 -22%；
///  - 变暗纱罩（bgDim）保证白色前景可读性；
///  - 零滤镜成本（纯渐变）；
///  - 需求（第三十八批）：切歌主色变化不再由外层 AnimatedSwitcher
///    整层交叉淡化（透明窗口会透出路由下方的首页），改由本组件内
///    TweenAnimationBuilder 对基色原位渐变（450ms easeOutCubic），
///    上/下段颜色由基色连续派生，全程不透明。
class _DominantColorBackground extends StatelessWidget {
  const _DominantColorBackground({required this.color, required this.dim});

  final Color color;

  /// 变暗程度 0 - 1（与其它背景同源 bgDim）
  final double dim;

  @override
  Widget build(BuildContext context) {
    final double d = dim.clamp(0.0, 0.85);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        TweenAnimationBuilder<Color?>(
          tween: ColorTween(begin: color, end: color),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, Color? c, _) {
            final Color base = c ?? color;
            final HSLColor hsl = HSLColor.fromColor(base);
            final Color top = hsl
                .withLightness((hsl.lightness + 0.06).clamp(0.0, 1.0))
                .toColor();
            final Color bottom = hsl
                .withLightness((hsl.lightness - 0.22).clamp(0.0, 1.0))
                .toColor();
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[top, base, bottom],
                  stops: const <double>[0.0, 0.42, 1.0],
                ),
              ),
            );
          },
        ),
        // 暗色纱罩保证前景可读性（强度可调，同其它背景）
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.black.withValues(alpha: d * 0.55),
                Colors.black.withValues(alpha: d * 0.35),
                Colors.black.withValues(alpha: (d * 0.85).clamp(0.0, 0.9)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- 模糊封面

class _BlurCoverBackground extends StatelessWidget {
  const _BlurCoverBackground({
    this.cover,
    this.blurSigma = 46,
    this.dim = 0.42,
  });

  final String? cover;

  /// 模糊半径（播放页自定义滑杆 4 - 40）
  final double blurSigma;

  /// 变暗程度 0 - 1
  final double dim;

  @override
  Widget build(BuildContext context) {
    final double d = dim.clamp(0.0, 0.85);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // 对源图做模糊（ImageFiltered），避免全屏 BackdropFilter 的 GPU 开销
        // 入场时 sigma 从 0 渐入（blurFactor 驱动，见 PlayerBackground）
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Transform.scale(
            scale: 1.35, // 放大避免模糊边缘露黑
            // keepOldWhileLoading：切歌时保留旧模糊图直到新图就绪（无缝）
            child: CoverImage(
              src: cover,
              size: 1024,
              radius: 0,
              keepOldWhileLoading: true,
            ),
          ),
        ),
        // 暗色纱罩保证前景可读性（强度可调）
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.black.withValues(alpha: d),
                Colors.black.withValues(alpha: d * 0.7),
                Colors.black.withValues(alpha: (d * 1.35).clamp(0.0, 0.9)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- 流体背景

/// 流体背景（需求：播放页去除纯色渐变，增加流体背景）：
///  - 深色底 + 5 枚大尺寸径向渐变光斑，各自沿 Lissajous 轨迹缓慢漂移；
///  - 光斑为 RadialGradient 圆（色→透明），**零滤镜成本**，
///    老机型（Skia/GLES）也能稳 60fps；
///  - 24s 一个循环，相位错开，观感是连续流动的彩色流体而非跳变动画。
class _FluidBackground extends StatefulWidget {
  const _FluidBackground({this.dim = 0.45});

  /// 变暗程度 0 - 1
  final double dim;

  @override
  State<_FluidBackground> createState() => _FluidBackgroundState();
}

class _FluidBackgroundState extends State<_FluidBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// 光斑配置：颜色 / 基准位置（Alignment） / 漂移幅度 / 速度与相位
  static const List<
    ({Color color, Alignment base, Offset drift, double speed, double phase})
  >
  _blobs =
      <
        ({
          Color color,
          Alignment base,
          Offset drift,
          double speed,
          double phase,
        })
      >[
        (
          color: Color(0xFFE2483D), // 品牌红
          base: Alignment(-0.55, -0.55),
          drift: Offset(0.45, 0.30),
          speed: 0.9,
          phase: 0.00,
        ),
        (
          color: Color(0xFF7B4DFF), // 紫
          base: Alignment(0.65, -0.35),
          drift: Offset(0.35, 0.40),
          speed: 0.7,
          phase: 1.35,
        ),
        (
          color: Color(0xFF2E7CF6), // 蓝
          base: Alignment(0.45, 0.60),
          drift: Offset(0.50, 0.28),
          speed: 0.8,
          phase: 2.60,
        ),
        (
          color: Color(0xFF17B8A6), // 青
          base: Alignment(-0.60, 0.55),
          drift: Offset(0.30, 0.42),
          speed: 0.6,
          phase: 4.10,
        ),
        (
          color: Color(0xFFFF8A3D), // 暖橙
          base: Alignment(0.05, 0.05),
          drift: Offset(0.55, 0.50),
          speed: 0.5,
          phase: 5.20,
        ),
      ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double d = widget.dim.clamp(0.0, 0.85);
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double t = _controller.value;
        final Size size = MediaQuery.sizeOf(context);
        final double base = size.shortestSide;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // 深色底（流体需要暗底衬托光斑的流动感）
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0xFF151226), Color(0xFF0B0A14)],
                ),
              ),
            ),
            for (int i = 0; i < _blobs.length; i++)
              Align(
                alignment: Alignment(
                  _blobs[i].base.x +
                      _blobs[i].drift.dx *
                          math.sin(
                            2 *
                                math.pi *
                                (t * _blobs[i].speed + _blobs[i].phase),
                          ),
                  _blobs[i].base.y +
                      _blobs[i].drift.dy *
                          math.cos(
                            2 *
                                math.pi *
                                (t * _blobs[i].speed * 0.83 + _blobs[i].phase),
                          ),
                ),
                child: _FluidBlob(
                  size: base * (0.62 + 0.10 * i),
                  color: _blobs[i].color.withValues(alpha: 0.30),
                ),
              ),
            // 暗色纱罩保证前景可读性（强度可调）
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.black.withValues(alpha: d),
                    Colors.black.withValues(alpha: d * 0.7),
                    Colors.black.withValues(alpha: (d * 1.3).clamp(0.0, 0.9)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 单枚流体光斑：径向渐变圆（色 → 透明），无需 BackdropFilter/ImageFilter
class _FluidBlob extends StatelessWidget {
  const _FluidBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[color, color.withValues(alpha: 0)],
              stops: const <double>[0.0, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 本地图片

class _ImageBackground extends StatelessWidget {
  const _ImageBackground({this.path, this.dim = 0.45});

  final String? path;

  /// 变暗程度 0 - 1
  final double dim;

  @override
  Widget build(BuildContext context) {
    final String? p = path;
    final File? file = (p != null && File(p).existsSync()) ? File(p) : null;

    if (file == null) {
      // 图片缺失 → 回退流体背景（需求：渐变已移除）
      return const _FluidBackground();
    }

    final double d = dim.clamp(0.0, 0.85);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const _FluidBackground(),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.black.withValues(alpha: d),
                Colors.black.withValues(alpha: d * 0.75),
                Colors.black.withValues(alpha: (d * 1.3).clamp(0.0, 0.9)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
