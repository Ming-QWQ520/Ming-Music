/// Mini 播放条（第三十四批重构：左右滑切歌 = 切换歌曲封面 + 紧凑球融入导航坞）：
///
///  - classic 经典条：无色液态玻璃圆角长条 —— 左圆形封面 + 单行
///    「歌名 - 歌手」+ 中心图形播放键 + 播放列表键；
///  - compact 紧凑极简：**主骨架时渲染为导航坞中央玻璃球**（与导航坞
///    同配方玻璃/同底色，不再是突兀的独立浮层），子页面全局弹出时为
///    悬浮玻璃圆球；
///  - 左右滑切歌（需求本批重定义）：滑动的是**歌曲封面** —— 封面在圆形
///    裁剪内 1:1 跟手滑出，下一首/上一首的封面从滑动方向的反方向跟手
///    出现（PageView 观感）；松手过阈值切歌并完成滑入动画，未过阈值
///    弹回（经典条与紧凑球一致）；
///  - 其余手势：点击/上滑 → 打开全屏播放页；可点区域按压缩放反馈
///    （0.97，120ms）；触控目标 ≥ 44dp；
///  - 底板统一 LiquidGlassBarPanel（与底部导航坞同一玻璃配方）；
///  - 进度：经典条=播放键外圈圆环，紧凑极简=封面周围圆环；
///  - 封面 Hero：与全屏播放页同 tag，路由转场无缝放大。
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' as pri;

import '../../../../core/router.dart' show openFullPlayer;
import '../../../../core/widgets/cover_image.dart';
import '../../../../core/widgets/liquid_glass_container.dart'
    show LiquidGlassBarPanel, asPriScheme;
import '../../../settings/providers/settings_providers.dart'
    show glassEnabledProvider;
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
    final MiniPlayerStyle style = ref.watch(
      npSettingsProvider.select((NpPlayerSettings s) => s.miniStyle),
    );
    return style == MiniPlayerStyle.compact
        ? const _FloatCompact()
        : const _FloatClassic();
  }
}

/// 主骨架专用：导航坞中央玻璃球（需求：紧凑极简时圆球显示在导航栏中央）。
///
/// 第三十四批需求「收起后显示在导航栏上不与导航栏兼容，很突兀」根治：
///  - 玻璃开启：圆球与导航坞**同配方玻璃**（LiquidGlassStyle.pill，
///    prism LiquidGlass 真玻璃），观感即坞上的一枚玻璃凸镜；
///  - 玻璃关闭：圆球取 prism Surface floatingOf 底色（与坞降级底完全
///    同色），不再是悬空的白圈浮层；
///  - 两个 destination 图标位于两侧，中央区域由圆球占据（dock 胶囊
///    最宽 188，图标 glyph 与中央球不重叠）。
class MiniNavCompact extends ConsumerWidget {
  const MiniNavCompact({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 主骨架已把底部栏包进 PriUltraGlassScope（玻璃开启时），此处直接
    // 读作用域即可：开=prism 真玻璃，关=floatingOf 实底（与坞同底色）。
    final bool glass =
        ref.watch(glassEnabledProvider) && pri.LiquidGlassScope.of(context);
    final pri.ColorScheme scheme = asPriScheme(Theme.of(context).colorScheme);

    final Widget body = SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          const Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(2),
              child: _MiniRingProgress(stroke: 2),
            ),
          ),
          Hero(
            tag: heroTagOf(
              ref.watch(
                playerProvider.select((PlayerState s) => s.currentTrack?.cover),
              ),
            ),
            child: const _SwipeSeekCover(size: 38, radius: 19),
          ),
        ],
      ),
    );

    if (glass) {
      return pri.LiquidGlass(
        style: pri.LiquidGlassStyle.pill(scheme),
        borderRadius: BorderRadius.circular(27),
        child: body,
      );
    }
    // 玻璃关闭：与导航坞降级底同色（prism floating 表面色），零玻璃层
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: pri.SurfaceLevel.floatingOf(scheme).colorOf(scheme),
      ),
      child: body,
    );
  }
}

/// 封面 Hero 标签（Mini 与全屏页共用；无封面时用固定 tag）
String heroTagOf(String? cover) => cover ?? 'cover-placeholder';

// ---------------------------------------------------------------- 手势系统

/// Mini 条统一手势包装：
///  - 点击 → 打开全屏播放页（全部形态一致）；
///  - 垂直上滑（位移 ≥ 40px / 快速上甩）→ 打开全屏播放页；
///  - 按压反馈：按下 0.97 缩放（120ms easeOut），抬起恢复；
///  - 左右滑切歌已移交封面本体（[_SwipeSeekCover]：滑动即切换歌曲封面，
///    第三十四批需求）—— 条体不再整体平移，避免与封面切换观感打架；
///  - HitTestBehavior.opaque（Hero flight 期间封面被 Overlay 取走
///    依旧可命中，第十三批结论沿用）。
class _MiniGestures extends ConsumerStatefulWidget {
  const _MiniGestures({required this.child});

  final Widget child;

  @override
  ConsumerState<_MiniGestures> createState() => _MiniGesturesState();
}

class _MiniGesturesState extends ConsumerState<_MiniGestures> {
  /// 上滑打开全屏的最小垂直速度（px/s）
  static const double _kUpSwipeVelocity = -400;

  bool _pressed = false;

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
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ---------------------------------------------------- 封面滑动切歌（圆形裁剪）

/// 封面滑动切歌本体（第三十四批需求：左右滑动切歌 = 切换歌曲封面）：
///
///  - 拖动：当前封面在圆形裁剪内 1:1 跟手滑出，邻曲封面（右滑=上一首/
///    左滑=下一首）从滑动方向**反方向**跟手出现（PageView 观感）；
///  - 松手过阈值（位移 ≥56px 或速度 ≥800px/s）：立即切歌，收尾动画
///    旧封面沿拖动方向滑出裁剪、新封面从松手位置滑入归位（期间冻结
///    新旧封面画面，provider 已切歌也不跳变）；
///  - 未过阈值：整体弹回（新封面退回裁剪外，无瞬跳）；
///  - 无队列/单曲队列：仅跟手 + 弹回，不切歌。
class _SwipeSeekCover extends ConsumerStatefulWidget {
  const _SwipeSeekCover({required this.size, required this.radius});

  /// 封面直径与圆角（radius = size/2 即正圆）
  final double size;
  final double radius;

  @override
  ConsumerState<_SwipeSeekCover> createState() => _SwipeSeekCoverState();
}

class _SwipeSeekCoverState extends ConsumerState<_SwipeSeekCover>
    with SingleTickerProviderStateMixin {
  /// 触发切歌的最小水平位移（px）与速度（px/s）
  static const double _kCommitDistance = 56;
  static const double _kCommitVelocity = 800;

  double _dx = 0;
  bool _animating = false;

  /// 收尾模式：true = 切歌（新封面归位），false = 回弹（全部退回）
  bool _switching = false;
  int _dir = 1;

  /// 收尾期间冻结的画面（provider 已切歌也不跳变）
  String? _oldCover;
  String? _inCover;
  double _releaseDx = 0;

  late final AnimationController _anim =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 320),
        value: 1,
      )..addStatusListener((AnimationStatus st) {
        if (st == AnimationStatus.completed && mounted) {
          setState(() {
            _animating = false;
            _dx = 0;
            _oldCover = null;
            _inCover = null;
            _releaseDx = 0;
          });
        }
      });

  /// 拖动方向的邻曲封面；无队列/单曲返回 null
  String? _neighborCover(double dx) {
    final PlayerState ps = ref.read(playerProvider);
    if (!ps.hasQueue || ps.queue.length <= 1) return null;
    final int len = ps.queue.length;
    final bool backward = dx > 0;
    final int neighborIndex = backward
        ? (ps.index - 1 + len) % len
        : (ps.index + 1) % len;
    return ps.queue[neighborIndex].cover;
  }

  void _onDragUpdate(DragUpdateDetails d) {
    if (_animating) return;
    setState(() => _dx += d.delta.dx);
  }

  void _onDragEnd(DragEndDetails d) {
    if (_animating) return;
    final double dx = _dx;
    final double v = d.velocity.pixelsPerSecond.dx;
    final bool commit =
        dx.abs() >= _kCommitDistance || v.abs() >= _kCommitVelocity;
    final bool backward = dx > 0 || (dx == 0 && v > 0);
    final String? neighbor = _neighborCover(dx);
    setState(() {
      _animating = true;
      _switching = commit && neighbor != null;
      _dir = backward ? 1 : -1;
      _oldCover = ref.read(playerProvider).currentTrack?.cover;
      _inCover = neighbor;
      _releaseDx = dx;
      _dx = 0;
    });
    if (_switching) {
      // 左右滑切歌：右滑上一首，左滑下一首（与网易云官方一致）
      final PlayerNotifier notifier = ref.read(playerProvider.notifier);
      if (backward) {
        notifier.previous();
      } else {
        notifier.next();
      }
    }
    _anim.forward(from: 0);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final double side = widget.size + 14; // 完全滑出圆形裁剪所需距离

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _anim,
            builder: (BuildContext ctx, Widget? _) {
              final double ease = Curves.easeOutCubic.transform(
                _anim.value.clamp(0.0, 1.0),
              );

              // ---- 收尾态：切歌（新归位）/ 回弹（退回裁剪外）
              if (_animating) {
                final double outEnd = _switching ? _dir * side : 0.0;
                final double outX = lerpDouble(_releaseDx, outEnd, ease)!;
                final double inRest = -_dir * side;
                final double inStart = _releaseDx - _dir * side;
                final double inEnd = _switching ? 0.0 : inRest;
                return Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: Transform.translate(
                        offset: Offset(outX, 0),
                        child: CoverImage(
                          src: _oldCover,
                          size: widget.size,
                          radius: 0,
                          keepOldWhileLoading: true,
                        ),
                      ),
                    ),
                    if (_inCover != null)
                      Positioned.fill(
                        child: Transform.translate(
                          offset: Offset(lerpDouble(inStart, inEnd, ease)!, 0),
                          child: CoverImage(
                            src: _inCover,
                            size: widget.size,
                            radius: 0,
                            keepOldWhileLoading: true,
                          ),
                        ),
                      ),
                  ],
                );
              }

              // ---- 跟手态：当前封面跟手滑出 + 邻曲封面反方向跟手出现
              final String? neighbor = _dx == 0 ? null : _neighborCover(_dx);
              return Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: Transform.translate(
                      offset: Offset(_dx, 0),
                      child: CoverImage(
                        src: track?.cover,
                        size: widget.size,
                        radius: 0,
                        keepOldWhileLoading: true,
                      ),
                    ),
                  ),
                  if (neighbor != null && _dx.abs() > 2)
                    Positioned.fill(
                      child: Transform.translate(
                        offset: Offset(_dx - (_dx > 0 ? 1 : -1) * side, 0),
                        child: CoverImage(
                          src: neighbor,
                          size: widget.size,
                          radius: 0,
                          keepOldWhileLoading: true,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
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
    final double progress = duration > 0
        ? (position / duration).clamp(0.0, 1.0)
        : 0.0;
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
      ..color = Colors.white.withValues(alpha: 0.85);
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
    final bool playing = ref.watch(
      playerProvider.select((PlayerState s) => s.playing),
    );
    final bool busy = ref.watch(
      playerProvider.select(
        (PlayerState s) =>
            s.processing == AppProcessingState.loading ||
            s.processing == AppProcessingState.buffering,
      ),
    );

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
        icon: Icon(
          Icons.queue_music_rounded,
          size: iconSize,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ------------------------------------------------------- 导航坞中央（紧凑极简）
// （MiniNavCompact 见文件顶部；此处为悬浮紧凑球与经典条）

// ---------------------------------------------------------------- 悬浮：紧凑圆球

/// 紧凑极简的悬浮形态（第十四批需求：Mini 条设置为紧凑极简时，子页面
/// 弹出的样式也应是紧凑极简而非经典长条）—— 玻璃圆球：
///  - 与导航坞中央球同构：圆环进度 + 封面（滑动切歌同 [_SwipeSeekCover]）；
///  - 底板 LiquidGlassBarPanel（borderRadius = 半径 → 正圆，同一配方）；
///  - 手势：点击进全屏 + 上滑进全屏 + 按压缩放反馈 + 左右滑切歌（封面）。
class _FloatCompact extends ConsumerWidget {
  const _FloatCompact();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final String? cover = track?.cover;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: _MiniGestures(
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
                    child: _SwipeSeekCover(size: 46, radius: 23),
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
///  - 左侧圆形封面（左右滑 = 封面切换，[_SwipeSeekCover]）；
///  - 中间单行「歌名 - 歌手」；
///  - 右侧进度圆环播放键 + 播放列表键；
///  - 底板：LiquidGlassBarPanel（与底部导航坞同一配方）；
///  - 手势（_MiniGestures）：点击/上滑进全屏 + 按压反馈。
class _FloatClassic extends ConsumerWidget {
  const _FloatClassic();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final String? cover = track?.cover;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: _MiniGestures(
        child: LiquidGlassBarPanel(
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 7, 6, 7),
              child: Row(
                children: <Widget>[
                  // 左：圆形封面（Hero + 左右滑切歌封面切换）
                  Hero(
                    tag: heroTagOf(cover),
                    child: _SwipeSeekCover(size: 44, radius: 22),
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
