/// Mini 播放条（本批重构：交互全面对齐「符合人类操作」）：
///
///  - classic 经典条：无色液态玻璃圆角长条 —— 左圆形封面 + 单行
///    「歌名 - 歌手」+ 中心图形播放键 + 播放列表键；
///  - compact 紧凑极简：**主骨架时渲染为导航坞中央玻璃球**（需求：圆球
///    显示在导航栏中央，「发现 ⇄ 我的」之间），子页面全局弹出时为悬浮
///    玻璃圆球；
///  - 手势系统（_MiniGestures 统一驱动，符合直觉操作）：
///     · 点击 → 打开全屏播放页；
///     · 上滑 → 打开全屏播放页（与点击等价，快速可达）；
///     · 经典条左右滑 → 上一首 / 下一首（跟手位移 + 松手回弹）；
///     · 所有可点区域按压缩放反馈（0.97，120ms）；
///     · 触控目标 ≥ 44dp（播放键/队列键热区加大）。
///  - 底板统一 LiquidGlassBarPanel（与底部导航坞同一玻璃配方）；
///  - 进度：经典条=播放键外圈圆环，紧凑极简=封面周围圆环；
///  - 封面 Hero：与全屏播放页同 tag，路由转场无缝放大。
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router.dart' show openFullPlayer;
import '../../../../core/widgets/cover_image.dart';
import '../../../../core/widgets/liquid_glass_container.dart'
    show LiquidGlassBarPanel;
import '../../../library/domain/track.dart';
import '../../domain/np_settings.dart';
import '../../providers/np_settings_providers.dart';
import '../../providers/player_providers.dart';
import 'queue_sheet.dart';

/// 主骨架用：当前样式是否嵌入底部导航栏（需求：仅紧凑极简嵌入）
bool miniInNavBar(MiniPlayerStyle style) => style == MiniPlayerStyle.compact;

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool hasQueue = ref.watch(hasQueueProvider);
    if (!hasQueue) return const SizedBox.shrink();

    // 悬浮形态随设置联动（紧凑极简弹出时也是紧凑样式，子页面全局宿主
    // 与平板栏共用本分支；主骨架的导航坞中央球由 MiniNavCompact 负责）
    final MiniPlayerStyle style = ref
        .watch(npSettingsProvider.select((NpPlayerSettings s) => s.miniStyle));
    return style == MiniPlayerStyle.compact
        ? const _FloatCompact()
        : const _FloatClassic();
  }
}

/// 主骨架专用：导航坞中央玻璃球（需求：紧凑极简时圆球显示在导航栏中央）。
///
/// 主骨架在 NavigationDock 外层套 Stack，把本组件居中叠加 ——
/// 两个 destination 图标位于两侧，中央区域由圆球占据（dock 胶囊
/// 最宽 188，图标 glyph 与中央球不重叠）；玻璃关闭时圆球为 70%
/// 半透明实底，玻璃开启时与导航坞同配方玻璃。
class MiniNavCompact extends ConsumerWidget {
  const MiniNavCompact({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const _MiniGestures(
      horizontalSeek: false,
      child: _NavCompactBody(),
    );
  }
}

/// 封面 Hero 标签（Mini 与全屏页共用；无封面时用固定 tag）
String heroTagOf(String? cover) => cover ?? 'cover-placeholder';

// ---------------------------------------------------------------- 手势系统

/// Mini 条统一手势包装（需求重构：符合人类操作）：
///  - 点击 → 打开全屏播放页（全部形态一致）；
///  - 垂直上滑（位移 ≥ 40px）→ 打开全屏播放页；
///  - 水平左右滑（经典条启用，位移 ≥ 56px）→ 上一首 / 下一首，
///    拖动期间整个条跟手平移、松手弹回；
///  - 按压反馈：按下 0.97 缩放（120ms easeOut），抬起恢复；
///  - child 需要被 InkWell 外的 GestureDetector 包裹时仍保持
///    HitTestBehavior.opaque（Hero flight 期间封面被 Overlay 取走
///    依旧可命中，第十三批结论沿用）。
class _MiniGestures extends ConsumerStatefulWidget {
  const _MiniGestures({
    required this.child,
    this.horizontalSeek = true,
  });

  final Widget child;

  /// true = 启用左右滑切歌（经典条）；false = 只有点击/上滑（紧凑球）
  final bool horizontalSeek;

  @override
  ConsumerState<_MiniGestures> createState() => _MiniGesturesState();
}

class _MiniGesturesState extends ConsumerState<_MiniGestures> {
  /// 上滑打开全屏的最小垂直速度（px/s）
  static const double _kUpSwipeVelocity = -400;

  /// 左右滑切歌的最小水平位移（px）与速度（px/s）
  static const double _kSeekSwipe = 56;
  static const double _kSeekVelocity = 800;

  bool _pressed = false;
  double _dragDx = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openFullPlayer(context),
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onVerticalDragEnd: (DragEndDetails d) {
        // 上滑（快速向上甩）→ 打开全屏播放页
        final double vy = d.velocity.pixelsPerSecond.dy;
        if (vy < _kUpSwipeVelocity) {
          openFullPlayer(context);
        }
      },
      onHorizontalDragUpdate: widget.horizontalSeek ? _onSeekUpdate : null,
      onHorizontalDragEnd: widget.horizontalSeek ? _onSeekEnd : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Transform.translate(
          offset: Offset(_dragDx, 0),
          child: widget.child,
        ),
      ),
    );
  }

  void _onSeekUpdate(DragUpdateDetails d) {
    setState(() => _dragDx += d.delta.dx);
  }

  void _onSeekEnd(DragEndDetails d) {
    final double dx = _dragDx;
    final double v = d.velocity.pixelsPerSecond.dx;
    if (dx == 0 && v.abs() < _kSeekVelocity) return;
    final bool backward = dx > _kSeekSwipe || v > _kSeekVelocity;
    final bool forward = dx < -_kSeekSwipe || v < -_kSeekVelocity;
    if (!backward && !forward) {
      // 未达阈值：弹回原位
      setState(() => _dragDx = 0);
      return;
    }
    setState(() => _dragDx = 0);
    // 左右滑切歌：右滑上一首，左滑下一首（与网易云官方一致）
    if (backward) {
      ref.read(playerProvider.notifier).previous();
    } else {
      ref.read(playerProvider.notifier).next();
    }
  }
}

// ---------------------------------------------------------------- 圆环进度

/// 播放键四周的圆环进度：顶部中心为起点，顺时针。
/// RepaintBoundary 隔离，只订阅 position/duration 两个流。
class _MiniRingProgress extends ConsumerWidget {
  const _MiniRingProgress({this.stroke = 2.4});

  final double stroke;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double position =
        ref.watch(positionProvider).value?.inMilliseconds.toDouble() ?? 0;
    final double duration =
        ref.watch(durationProvider).value?.inMilliseconds.toDouble() ?? 1;
    final double progress =
        duration > 0 ? (position / duration).clamp(0.0, 1.0) : 0.0;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _RingPainter(progress, stroke: stroke),
        size: const Size(48, 48),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress, {required this.stroke});

  final double progress;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.shortestSide - stroke) / 2;

    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    // 底环
    final Paint bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = Colors.white.withValues(alpha: 0.16);
    canvas.drawArc(rect, 0, math.pi * 2, false, bg);

    // 进度弧：顶部中心（-90°）起始，顺时针
    final Paint fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.92);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.stroke != stroke;
}

// ---------------------------------------------------------------- 出入动画

/// Mini 条统一出现/消失动画（需求：消失时向下移动缩小，出现时向上移动放大；
/// 第十三批需求：动画时长定稿 700ms —— 第十二批的 1.36s 偏拖沓，回调为
/// 介于原 360ms 与 +1s 之间的从容节奏）：
///  - 出现：从下方 1.35 倍高度处上滑 + 0.72 → 1.0 放大，easeOutCubic；
///  - 消失：反向播放（下滑 + 缩小），easeInCubic；
///  - AnimatedSwitcher 同时驱动新旧 child，退出动画期间旧条仍在移动，
///    不会闪没。全局宿主（app.dart）与主骨架悬浮条共用。
class MiniBarSwitcher extends StatelessWidget {
  const MiniBarSwitcher({
    super.key,
    required this.visible,
    required this.child,
  });

  /// false 时收起（向下缩小退出）；true 时展开（向上放大进入）
  final bool visible;

  final Widget child;

  /// 需求（第十三批）：出入场动画定稿 700ms
  static const Duration _kDuration = Duration(milliseconds: 700);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: _kDuration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget child, Animation<double> anim) {
        // 进出共用一套插值：进入 0→1（上滑放大），退出 1→0（下滑缩小）
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1.35),
            end: Offset.zero,
          ).animate(anim),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.72, end: 1).animate(anim),
            child: child,
          ),
        );
      },
      child: visible
          ? KeyedSubtree(key: const ValueKey<bool>(true), child: child)
          : const SizedBox.shrink(key: ValueKey<bool>(false)),
    );
  }
}

// ---------------------------------------------------------------- 通用按钮

/// 进度圆环播放键（需求：圆形播放按钮 + 进度环；触控目标 ≥44）
class _MiniPlayButton extends ConsumerWidget {
  const _MiniPlayButton({
    this.size = 44,
    this.iconSize = 24,
    this.showRing = true,
  });

  final double size;
  final double iconSize;
  final bool showRing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool playing =
        ref.watch(playerProvider.select((PlayerState s) => s.playing));
    final bool busy = ref.watch(playerProvider.select((PlayerState s) =>
        s.processing == AppProcessingState.loading ||
        s.processing == AppProcessingState.buffering));

    final Widget button = SizedBox(
      width: size,
      height: size,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: () => ref.read(playerProvider.notifier).playPause(),
        icon: busy
            ? SizedBox(
                width: iconSize * 0.7,
                height: iconSize * 0.7,
                child: const CircularProgressIndicator(strokeWidth: 2.2),
              )
            : AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  key: ValueKey<bool>(playing),
                  size: iconSize,
                  color: Colors.white,
                ),
              ),
      ),
    );

    if (!showRing) return button;
    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: const _MiniRingProgress(),
            ),
          ),
          button,
        ],
      ),
    );
  }
}

class _MiniQueueButton extends ConsumerWidget {
  const _MiniQueueButton({this.size = 44, this.iconSize = 24});

  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: () => showQueueSheet(context),
        icon: Icon(Icons.queue_music_rounded,
            size: iconSize, color: Colors.white),
      ),
    );
  }
}

// ------------------------------------------------------- 导航坞中央（紧凑极简）

/// 紧凑极简主体（需求：像 kgka_Music_hl 那样只显示歌曲封面，
/// 周围显示歌曲进度）—— 仅封面 + 圆环进度，无播放/列表键。
///
/// 需求：进度环离封面的距离增加 3px —— 外框 46→54（环内缘
/// 20→23，封面 38 不变，间距 1px→4px），环也更饱满。
///
/// 使用位置：
///  - 主骨架 NavigationDock 中央（MiniNavCompact → 本体）；
///  - 悬浮形态（_FloatCompact）同构复用。
class _NavCompactBody extends ConsumerWidget {
  const _NavCompactBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track =
        ref.watch(playerProvider.select((PlayerState s) => s.currentTrack));
    final String? cover = track?.cover;
    return SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          const Positioned.fill(
              child: Padding(
            padding: EdgeInsets.all(2),
            child: _MiniRingProgress(stroke: 2),
          )),
          Hero(
            tag: heroTagOf(cover),
            child: CoverImage(src: cover, size: 38, radius: 19),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- 悬浮：紧凑圆球

/// 紧凑极简的悬浮形态（第十四批需求：Mini 条设置为紧凑极简时，子页面
/// 弹出的样式也应是紧凑极简而非经典长条）—— 玻璃圆球：
///  - 与导航坞中央球同构：圆环进度 + 圆形封面；
///  - 底板 LiquidGlassBarPanel（borderRadius = 半径 → 正圆，同一配方）；
///  - 手势：点击进全屏 + 上滑进全屏 + 按压缩放反馈（无左右滑切歌：
///    圆球太小，横滑极易误触页面返回手势）。
class _FloatCompact extends ConsumerWidget {
  const _FloatCompact();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track =
        ref.watch(playerProvider.select((PlayerState s) => s.currentTrack));
    final String? cover = track?.cover;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: _MiniGestures(
          horizontalSeek: false,
          child: LiquidGlassBarPanel(
            borderRadius: 30,
            child: SizedBox(
              width: 60,
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  const Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: _MiniRingProgress(stroke: 2.2),
                    ),
                  ),
                  Hero(
                    tag: heroTagOf(cover),
                    child: CoverImage(src: cover, size: 46, radius: 23),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 悬浮：经典条

/// 切歌时内容淡入刷新（flutter_animate）
Widget _navAnimated(Widget child, Object key) => child
    .animate(key: ValueKey<Object>(key))
    .fadeIn(duration: 260.ms, curve: Curves.easeOut)
    .slideY(begin: 0.05, end: 0, duration: 260.ms, curve: Curves.easeOut);

/// 经典条（需求重构：无色液态玻璃圆角长条，第十二批起颜色/透明度
/// 不再可配置，底板统一中性玻璃）：
///  - 左侧圆形封面；
///  - 中间单行「歌名 - 歌手」；
///  - 右侧进度圆环播放键 + 播放列表键；
///  - 底板：LiquidGlassBarPanel（与底部导航坞同一配方）；
///  - 手势（_MiniGestures）：点击/上滑进全屏 + 左右滑切歌 + 按压反馈。
class _FloatClassic extends ConsumerWidget {
  const _FloatClassic();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track =
        ref.watch(playerProvider.select((PlayerState s) => s.currentTrack));
    final String? cover = track?.cover;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: _MiniGestures(
        horizontalSeek: true,
        child: LiquidGlassBarPanel(
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 7, 6, 7),
              child: Row(
                children: <Widget>[
                  // 左：圆形封面（Hero）
                  Hero(
                    tag: heroTagOf(cover),
                    child: CoverImage(src: cover, size: 44, radius: 22),
                  ),
                  const SizedBox(width: 10),
                  // 中：单行「歌名 - 歌手」
                  Expanded(
                    child: _navAnimated(
                      Text(
                        track == null
                            ? '未在播放'
                            : '${track.title} - ${track.artist}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      track?.id ?? 'empty',
                    ),
                  ),
                  // 右：进度圆环播放键 + 播放列表键（触控目标 44）
                  const _MiniPlayButton(size: 40, iconSize: 22, showRing: true),
                  const _MiniQueueButton(size: 44, iconSize: 21),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
