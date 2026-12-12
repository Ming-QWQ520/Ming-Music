/// Mini 播放条（第三十五批重构：只保留经典条 + 缩小紧贴导航坞 +
/// 整条滑动切歌单步限制）：
///
///  - **只保留经典条**：「紧凑极简」样式与设置项整体移除（miniStyle
///    字段/选择项/坞中央球/悬浮圆球全清），经典条悬浮导航坞上方、
///    紧贴坞顶（左右 21 与坞对齐）；
///  - 缩小一号：条高 58→50、封面 44→38、播放键 40→36、列表键 44→32；
///  - 左右滑切歌 = 切换歌曲封面（第三十四批语义保留）：**触发区域 =
///    整个播放条**（手势监听包住整块玻璃底板，不再是封面区域）——拖动时
///    当前封面在圆形裁剪内 1:1 跟手滑出，邻曲封面（右滑=上一首/左滑=
///    下一首）从滑动方向**反方向**跟手出现；**单次手势至多切一首** ——
///    拖动偏移钳制在一个封面位内，邻曲封面完全滑入后不再变化；松手过
///    阈值（位移 ≥26px 或速度 ≥800px/s）真正切歌并收尾，未过阈值弹回；
///  - 其余手势：点击/上滑 → 打开全屏播放页；整条按压缩放反馈（0.97）；
///  - 底板统一 LiquidGlassBarPanel（与导航坞同一玻璃配方）；
///  - 进度：播放键外圈圆环；封面 Hero 与全屏播放页同 tag。
library;

import 'dart:async' show unawaited;
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router.dart' show openFullPlayer;
import '../../../../core/widgets/cover_image.dart';
import '../../../../core/widgets/liquid_glass_container.dart'
    show LiquidGlassBarPanel;
import '../../../library/domain/track.dart';
import '../../domain/np_settings.dart' show NpPlayerSettings;
import '../../providers/np_settings_providers.dart' show npSettingsProvider;
import '../../providers/player_providers.dart';
import '../../services/dominant_color.dart' show dominantColorProvider;
import 'queue_sheet.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool hasQueue = ref.watch(hasQueueProvider);
    if (!hasQueue) return const SizedBox.shrink();
    return const _FloatClassic();
  }
}

/// 封面 Hero 标签（Mini 与全屏页共用；无封面时用固定 tag）
String heroTagOf(String? cover) => cover ?? 'cover-placeholder';

// ---------------------------------------------------------------- 圆环进度

/// 播放键四周的圆环进度：顶部中心为起点，顺时针。
/// RepaintBoundary 隔离，只订阅 position/duration 两个流。
/// 需求（第十六批）：开启封面主色取色时进度弧同步变色（与全屏播放页
/// 进度条同源 dominantColorProvider），关闭/无主色回退白系。
class _MiniRingProgress extends ConsumerWidget {
  const _MiniRingProgress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double position =
        ref.watch(positionProvider).value?.inMilliseconds.toDouble() ?? 0;
    final double duration =
        ref.watch(durationProvider).value?.inMilliseconds.toDouble() ?? 1;
    final double progress = duration > 0
        ? (position / duration).clamp(0.0, 1.0)
        : 0.0;
    // 需求（第十六批）：封面取色联动（与 PlayerProgressBar 同一开关/主色）
    final bool useDominant = ref.watch(
      npSettingsProvider.select((NpPlayerSettings s) => s.useDominantColor),
    );
    final Color? dominant = useDominant
        ? ref.watch(dominantColorProvider).value
        : null;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _RingPainter(
          progress,
          stroke: 2.2,
          progressColor: dominant ?? Colors.white.withValues(alpha: 0.85),
        ),
        size: const Size(44, 44),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress, {required this.stroke, this.progressColor});

  final double progress;
  final double stroke;

  /// 进度弧颜色（null = 白 85% 旧默认；封面取色开启时传主色）
  final Color? progressColor;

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
      ..color = progressColor ?? Colors.white.withValues(alpha: 0.85);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.stroke != stroke ||
      oldDelegate.progressColor != progressColor;
}

// ---------------------------------------------------------------- 出入动画

/// Mini 条统一出现/消失动画（需求：消失时向下移动缩小，出现时向上移动放大；
/// 第十三批需求：动画时长定稿 700ms）：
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

/// 进度圆环播放键（需求：圆形播放按钮 + 进度环）
class _MiniPlayButton extends ConsumerWidget {
  const _MiniPlayButton({
    this.size = 36,
    this.iconSize = 20,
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
  const _MiniQueueButton({this.size = 32, this.iconSize = 20});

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

// ---------------------------------------------------------------- 悬浮：经典条

/// 切歌时内容淡入刷新（flutter_animate）
Widget _navAnimated(Widget child, Object key) => child
    .animate(key: ValueKey<Object>(key))
    .fadeIn(duration: 260.ms, curve: Curves.easeOut)
    .slideY(begin: 0.05, end: 0, duration: 260.ms, curve: Curves.easeOut);

/// 经典条（第三十五批重构：只保留本样式，缩小一号并紧贴导航坞）：
///  - 左侧圆形封面（左右滑 = 封面切换，整条可触发）；
///  - 中间单行「歌名 - 歌手」；
///  - 右侧进度圆环播放键 + 播放列表键；
///  - 底板：LiquidGlassBarPanel（与底部导航坞同一配方）。
class _FloatClassic extends ConsumerStatefulWidget {
  const _FloatClassic();

  @override
  ConsumerState<_FloatClassic> createState() => _FloatClassicState();
}

class _FloatClassicState extends ConsumerState<_FloatClassic>
    with SingleTickerProviderStateMixin {
  /// 松手触发切歌的最小位移（px）与速度（px/s）
  static const double _kCommitDistance = 26;
  static const double _kCommitVelocity = 800;

  /// 拖动偏移（负 = 左滑向下一首，正 = 右滑向上一首），钳制 ±封面位
  double _dx = 0;
  bool _animating = false;
  bool _pressed = false;

  /// 收尾模式：true = 切歌（新封面归位），false = 回弹（全部退回）
  bool _switching = false;
  int _dir = 1;

  /// 收尾期间冻结的画面（provider 已切歌也不跳变）
  String? _oldCover;
  String? _inCover;
  double _releaseDx = 0;

  /// 上滑打开全屏的最小垂直速度（px/s）
  static const double _kUpSwipeVelocity = -400;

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

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------- 手势

  /// 拖动方向的邻曲；无队列/单曲返回 null
  Track? _neighborTrack(double dx) {
    if (dx == 0) return null;
    final PlayerState ps = ref.read(playerProvider);
    if (!ps.hasQueue || ps.queue.length <= 1) return null;
    final int len = ps.queue.length;
    final bool backward = dx > 0;
    final int neighborIndex = backward
        ? (ps.index - 1 + len) % len
        : (ps.index + 1) % len;
    return ps.queue[neighborIndex];
  }

  void _onDragUpdate(DragUpdateDetails d, double coverSide) {
    if (_animating) return;
    final PlayerState ps = ref.read(playerProvider);
    if (!ps.hasQueue || ps.queue.length <= 1) {
      // 无相邻歌曲：阻尼半程回弹（有跟手感但永远拉不满，不误切）
      setState(
        () => _dx = (_dx + d.delta.dx * 0.35).clamp(
          -coverSide * 0.18,
          coverSide * 0.18,
        ),
      );
      return;
    }
    // 需求：单次手势至多切一首 —— 偏移钳制在一个封面位内（贴合位
    // = 封面宽度），邻曲封面完全滑入后不再变化
    setState(
      () => _dx = (_dx + d.delta.dx).clamp(-coverSide, coverSide),
    );
    _prefetchNeighbors();
  }

  void _onDragEnd(DragEndDetails d) {
    if (_animating) return;
    final double dx = _dx;
    final double v = d.velocity.pixelsPerSecond.dx;
    final bool commit =
        dx.abs() >= _kCommitDistance || v.abs() >= _kCommitVelocity;
    final bool backward = dx > 0 || (dx == 0 && v > 0);
    final Track? neighbor = _neighborTrack(dx);
    final String? outCover = ref.read(playerProvider).currentTrack?.cover;
    setState(() {
      _animating = true;
      _switching = commit && neighbor != null;
      _dir = backward ? 1 : -1;
      _oldCover = outCover;
      _inCover = neighbor?.cover;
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

  /// 预取相邻封面（条内小图档位），命中内存缓存后滑入无空档
  void _prefetchNeighbors() {
    final PlayerState ps = ref.read(playerProvider);
    if (!ps.hasQueue || ps.queue.length <= 1) return;
    final int len = ps.queue.length;
    for (final int idx in <int>[
      (ps.index + 1) % len,
      (ps.index - 1 + len) % len,
    ]) {
      final String? c = ps.queue[idx].cover;
      if (c != null && c.startsWith('http')) {
        unawaited(fetchBytes(c, CoverSize.small));
      }
    }
  }

  // -------------------------------------------------------------- 封面槽

  /// 封面滑动槽（圆形裁剪内 1:1 跟手 + 邻曲封面**贴合无缝**跟手出现 +
  /// 收尾动画）。邻曲封面静止位 = 恰好一个封面宽度（size），两个封面
  /// 边缘相接 —— 需求第三十六批：上/下一首封面与当前封面左右贴合
  /// 无缝隙。手势监听在外层整条 GestureDetector（触发区域 = 整个
  /// 播放条），本槽只负责按 [_dx]/收尾状态渲染画面。
  Widget _buildCoverSlot(Track? track, double size) {
    final double side = size + 14; // 完全滑出圆形裁剪所需距离（滑出侧）
    final double radius = size / 2;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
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
              // 需求：邻曲封面贴合位 = 一个封面宽度（两封面边缘相接）
              final double inRest = -_dir * size;
              final double inStart = _releaseDx - _dir * size;
              final double inEnd = _switching ? 0.0 : inRest;
              return Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: Transform.translate(
                      offset: Offset(outX, 0),
                      child: CoverImage(
                        src: _oldCover,
                        size: size,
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
                          size: size,
                          radius: 0,
                          keepOldWhileLoading: true,
                        ),
                      ),
                    ),
                ],
              );
            }

            // ---- 跟手态：当前封面跟手滑出 + 邻曲封面反方向跟手出现
            final Track? neighbor = _dx == 0 ? null : _neighborTrack(_dx);
            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(_dx, 0),
                    child: CoverImage(
                      src: track?.cover,
                      size: size,
                      radius: 0,
                      keepOldWhileLoading: true,
                    ),
                  ),
                ),
                if (neighbor != null && _dx.abs() > 2)
                  Positioned.fill(
                    child: Transform.translate(
                      // 需求（第三十六批）：邻曲封面贴合位 = 一个封面宽度
                      // → 与当前封面左右贴合无缝隙
                      offset: Offset(_dx - (_dx > 0 ? 1 : -1) * size, 0),
                      child: CoverImage(
                        src: neighbor.cover,
                        size: size,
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
    );
  }

  // -------------------------------------------------------------- 渲染

  @override
  Widget build(BuildContext context) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final String? cover = track?.cover;
    const double coverSize = 38;
    // 需求（第三十六批）：播放条形状 —— 经典（圆角矩形）/ 椭圆（胶囊，
    // 圆角 = 条高一半），在播放页自定义面板中切换
    final bool ellipse = ref.watch(
      npSettingsProvider.select((NpPlayerSettings s) => s.miniBarEllipse),
    );

    return Padding(
      // 第三十五批需求：向下移动紧贴导航坞（坞自带 8px 顶部阴影室 +
      // 21px 侧边距，条自身只留 2px 呼吸缝），左右与坞同宽对齐
      padding: const EdgeInsets.fromLTRB(21, 2, 21, 2),
      child: LayoutBuilder(
        builder: (BuildContext ctx, BoxConstraints cons) {
          // 滑动钳制位：贴合位 = 一个封面宽度（38px）
          const double coverSide = coverSize;
          return GestureDetector(
            // 需求：切换歌曲的触发区域 = 整个播放条（手势包住整块玻璃底板）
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
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _onDragUpdate(d, coverSide),
            onHorizontalDragEnd: _onDragEnd,
            child: AnimatedScale(
              scale: _pressed ? 0.97 : 1.0,
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              child: LiquidGlassBarPanel(
                // 需求（第三十六批）：椭圆样式 = 胶囊圆角（条高 50/2）
                borderRadius: ellipse ? 25 : 29,
                child: SizedBox(
                  height: 50,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 6, 5, 6),
                    child: Row(
                      children: <Widget>[
                        // 左：圆形封面（Hero + 整条触发的封面切换画面）
                        Hero(
                          tag: heroTagOf(cover),
                          child: _buildCoverSlot(track, coverSize),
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
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            track?.id ?? 'empty',
                          ),
                        ),
                        // 右：进度圆环播放键 + 播放列表键（缩小一号）
                        const _MiniPlayButton(
                          size: 36,
                          iconSize: 20,
                          showRing: true,
                        ),
                        const _MiniQueueButton(size: 32, iconSize: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
