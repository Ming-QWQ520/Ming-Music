/// 全屏播放页（第十九批：封面页样式回退上一轮 + 飞行动画崩溃根治）：
///
///  - 显示模式（NpDisplayMode）：自适应（平板双列 / 手机可切换）/ 仅封面 / 仅歌词；
///  - 封面区（需求）：单击封面 → 切换歌词视图；左右滑动切换歌曲封面
///    （旧封面跟手滑出 / 邻曲封面从滑动方向反方向跟手出现，松手过阈值切歌），
///    切换中显示加载圈；长按封面全屏查看 + 保存；
///  - 封面 Hero 与 Mini 播放条同 tag —— 路由转场时无缝放大，配合背景模糊渐入；
///  - 方形封面：播放时保持尺寸，暂停时明显缩小；固定 106% 缩放（第十九批）；
///  - 封面页⇄歌词页切换：Overlay + **RectTween** 封面飞行动画（420ms）——
///    第十九批根治 Tween&lt;Rect&gt; 每帧 NoSuchMethodError 崩溃（实证日志
///    连续 190 次 BuildError）；
///  - 信息区（第十九批回退）：歌名/歌手/喜欢/评论回到**封面下方**的底部
///    浮层（第十八批曾上移至顶部，按用户反馈回退至上一轮样式）；
///    歌名过长平滑跑马灯；移除按键上方数量角标；
///  - 顶栏（第三十六批）：收起键 + 居中标题 + 右上角**单菜单键**——
///    MV 与分享按键移除并收进菜单（player_more_sheet），
///    按键全面去玻璃化（Apple Music 裸键形态）；
///  - 底部（第三十六批）：**功能区整条移除，只保留音量条**
///    （Apple Music 音量行：静音键 + 拖动条），媒体输出/下载等入口
///    移入菜单；
///  - 歌词页：单击切换封面/歌词；双击歌词行 seek；左右滑切歌；
///    顶部信息栏滑动切封面 = 播放条同款（裁剪框内切换、歌名不动，第十九批）；
///    底部行 = 歌词设置键 + 翻译按键（开启带 √，第十九批）+ 喜欢/评论；
///  - 红心：喜欢切换；切歌时节流刷新喜欢列表；
///  - 手势：下滑收起播放页。
library;

import 'dart:async' show unawaited;
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:ui' as ui show lerpDouble;

import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart' show DeviceOrientation, SystemChrome;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/karaoke_scroll.dart'
    show
        kKaraokeTailRevealPad,
        karaokeOverflowScrollX,
        karaokePostSingSettle,
        unionTextBoxes;
import '../../../core/utils/lyrics.dart' show LyricLine, activeLyricIndex;
import '../../../core/utils/yrc_lyrics.dart'
    show
        YrcLine,
        YrcWord,
        activeYrcIndex,
        yrcAllSungAt,
        yrcLineNaturalEndMs,
        yrcWordProgress;
import '../../../core/widgets/cover_image.dart'
    show CoverImage, CoverSize, fetchBytes;
import '../../../core/widgets/marquee_text.dart';
import '../../../core/widgets/sheet_host.dart' show GlassSheet, showMingSheet;
import '../../auth/providers/auth_providers.dart';
import '../../library/domain/track.dart';
import '../../settings/domain/settings_models.dart'
    show AudioQuality, AudioQualityX;
import '../../settings/providers/settings_providers.dart'
    show audioQualityProvider;
import '../domain/np_settings.dart';
import '../../../core/utils/platform_actions.dart';
import '../providers/lyrics_providers.dart'
    show ParsedLyrics, currentLyricsProvider;
import '../providers/np_settings_providers.dart';
import '../providers/player_providers.dart';
import 'player_more_sheet.dart';
import 'widgets/cover_art_view.dart'
    show CoverArtView, kCoverScale, kSquareCoverRadiusRatio;
import 'widgets/cover_viewer.dart';
import 'widgets/desktop_player_body.dart';
import 'widgets/karaoke_lyrics_view.dart';
import 'widgets/player_background.dart';
import 'widgets/progress_bar.dart';
import 'widgets/quality_sheet.dart';
import 'widgets/queue_sheet.dart';

import '../../../core/widgets/app_notify.dart';

class FullPlayerPage extends ConsumerStatefulWidget {
  const FullPlayerPage({super.key});

  @override
  ConsumerState<FullPlayerPage> createState() => _FullPlayerPageState();
}

class _FullPlayerPageState extends ConsumerState<FullPlayerPage> {
  @override
  void initState() {
    super.initState();
    // 需求（第十六批）：横屏播放 —— 进入播放页临时解锁全部方向
    //（手机/平板均可旋转），退出播放页恢复全局竖屏。
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    // 需求：设置「播放页始终亮屏」—— 进入播放页按开关点亮
    // FLAG_KEEP_SCREEN_ON；开关变化实时同步；离开播放页（dispose）恢复。
    ref.listenManual(npSettingsProvider, (
      NpPlayerSettings? _,
      NpPlayerSettings next,
    ) {
      unawaited(PlatformActions.keepScreenOn(next.playerKeepScreenOn));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          PlatformActions.keepScreenOn(
            ref.read(npSettingsProvider).playerKeepScreenOn,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    // 无论开关状态如何，离开播放页必须恢复自动熄屏 + 全局竖屏
    unawaited(PlatformActions.keepScreenOn(false));
    SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  /// 手机端封面/歌词切换：null = 跟随显示模式（both 默认封面）
  bool? _paneOverride;

  // ---------------------------------------------------------------- gestures

  void _onHorizontalDragEnd(DragEndDetails details) {
    final double vx = details.velocity.pixelsPerSecond.dx;
    // 歌词区域左右滑切歌（封面区域由 PageView 自己处理）
    if (vx < -AppConstants.dismissVelocityThreshold * 0.7) {
      ref.read(playerProvider.notifier).next();
    } else if (vx > AppConstants.dismissVelocityThreshold * 0.7) {
      ref.read(playerProvider.notifier).previous();
    }
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    _dragDy += details.delta.dy > 0 ? details.delta.dy : 0;
  }

  double _dragDy = 0;

  void _onVerticalDragEnd(DragEndDetails details) {
    final double vy = details.velocity.pixelsPerSecond.dy;
    final bool shouldDismiss =
        _dragDy > AppConstants.dismissDragThreshold ||
        vy > AppConstants.dismissVelocityThreshold;
    _dragDy = 0;
    if (shouldDismiss && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final NpPlayerSettings cfg = ref.watch(npSettingsProvider);
    final Size mqSize = MediaQuery.sizeOf(context);
    final bool isWide = mqSize.width >= AppConstants.wideBreakpoint;
    // 需求（第十六批）：横屏播放 —— 横屏（宽 > 高）时适配播放布局；
    // 需求（第十八批）：手机横屏改用图中 Apple Music 样式
    //（左封面右信息，点击歌词键进入歌词页），平板保持双列。
    final bool landscape = mqSize.width > mqSize.height;
    final bool landscapePhone = landscape && !isWide;
    final bool useTabletLayout = isWide;

    // 播放错误提示（监听而非 watch，避免 rebuild 风暴）
    ref.listen<String?>(playerProvider.select((PlayerState s) => s.error), (
      String? prev,
      String? next,
    ) {
      if (next != null && next.isNotEmpty) {
        AppNotify.show(next);
        ref.read(playerProvider.notifier).clearError();
      }
    });

    // 手机横屏（第十八批）：双列按图重排，歌词页切换为列内局部状态
    //（与手机竖屏的 _paneOverride 分离，避免旋转时互相残留）
    if (landscapePhone) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onVerticalDragUpdate: _onVerticalDragUpdate,
          onVerticalDragEnd: _onVerticalDragEnd,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 480),
                curve: Curves.easeOutCubic,
                builder: (BuildContext ctx, double t, Widget? child) =>
                    PlayerBackground(blurFactor: t, dimFactor: t),
              ),
              SafeArea(child: _LandscapePhoneBody(mode: cfg.displayMode)),
            ],
          ),
        ),
      );
    }

    final bool switchable;
    final bool showLyrics;
    switch (cfg.displayMode) {
      case NpDisplayMode.both:
        // 手机竖屏：单列可切换（默认封面）；平板：双列
        switchable = !isWide;
        showLyrics = _paneOverride ?? false;
      case NpDisplayMode.cover:
        switchable = false;
        showLyrics = false;
      case NpDisplayMode.lyrics:
        switchable = false;
        showLyrics = true;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      // 需求（第三十六批）：去除播放页按键全面 FlClash 玻璃化 ——
      // 撤 PriUltraGlassScope，播放页回归 Apple Music 裸键形态，
      // 不再创建任何玻璃层（全局玻璃作用域仍驱动弹层底板）。
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: _onHorizontalDragEnd,
        onVerticalDragUpdate: _onVerticalDragUpdate,
        onVerticalDragEnd: _onVerticalDragEnd,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // 背景模糊随页面入场动画渐进（需求：Hero + 背景模糊动画）
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 480),
              curve: Curves.easeOutCubic,
              builder: (BuildContext ctx, double t, Widget? child) =>
                  PlayerBackground(blurFactor: t, dimFactor: t),
            ),
            SafeArea(
              // 需求（第三十六批）：Windows/桌面端播放页 = YesPlayMusic 布局
              //（黑胶唱片 + 右侧歌词 + 底部控制行），与移动端/平板布局解耦
              child: Platform.isWindows || Platform.isLinux || Platform.isMacOS
                  ? const DesktopPlayerBody()
                  : useTabletLayout
                  ? _TabletBody(mode: cfg.displayMode)
                  : _PhoneBody(
                      showLyrics: showLyrics,
                      switchable: switchable,
                      onToggleLyrics: switchable
                          ? () => setState(() {
                              _paneOverride = !showLyrics;
                            })
                          : null,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 手机

class _PhoneBody extends ConsumerStatefulWidget {
  const _PhoneBody({
    required this.showLyrics,
    required this.switchable,
    required this.onToggleLyrics,
  });

  final bool showLyrics;
  final bool switchable;
  final VoidCallback? onToggleLyrics;

  @override
  ConsumerState<_PhoneBody> createState() => _PhoneBodyState();
}

class _PhoneBodyState extends ConsumerState<_PhoneBody> {
  double _coverSize(BuildContext context) {
    final double h = MediaQuery.sizeOf(context).height;
    final double w = MediaQuery.sizeOf(context).width;
    // 需求（第十九批）：封面页样式回退上一轮 —— 信息区回到封面下方，
    // 封面基准高度占比恢复 0.42（歌词模式 0.36），叠加 106% 封面缩放。
    return (h * (widget.showLyrics ? 0.36 : 0.42)).clamp(200.0, w * 0.88);
  }

  // ---- 封面⇄歌词 Hero 飞行动画（第十八批需求）----

  /// 封面页大封面（常态渲染块）与歌词页顶部小封面的定位锚点
  final GlobalKey _bigCoverKey = GlobalKey();
  final GlobalKey _headerCoverKey = GlobalKey();

  /// 飞行动画进行中（期间忽略再次切换，防抖）；
  /// 需求（第三十八批）：飞行期间**双侧真实封面全部隐藏**（Opacity 0），
  /// 只渲染飞行封層 —— 修复「切换时封面提前出现」（旧实现终点封面随
  /// 页面淡入提前显形，与飞行封層重叠成双重影像）。
  bool _flightActive = false;

  Rect? _rectOf(GlobalKey key) {
    final BuildContext? ctx = key.currentContext;
    final RenderObject? ro = ctx?.findRenderObject();
    if (ro is RenderBox && ro.hasSize && ro.attached) {
      // 第三十八批：用 getTransformTo(null) 变换整个矩形 —— 暂停缩小
      //（AnimatedScale）是绘制期变换，只取 localToGlobal(原点)+布局尺寸
      // 会漏掉缩放，暂停态矩形偏大（观感即「回至播放状态再缩小」）。
      // MatrixUtils.transformRect 把四角都过祖先绘制变换链，得到
      // 含缩放/平移的实时视觉矩形。
      final Matrix4 transform = ro.getTransformTo(null);
      return MatrixUtils.transformRect(transform, Offset.zero & ro.size);
    }
    return null;
  }

  void _handleToggleLyrics() {
    if (!widget.switchable || _flightActive) return;
    final bool toLyrics = !widget.showLyrics;
    final Track? track = ref.read(playerProvider).currentTrack;
    final String? coverUrl = track?.cover;
    // 起点矩形：切换前捕获（目标锚点此刻尚未挂树）。
    // 第三十八批：锚点直接落在 CoverArtView 渲染盒上（含 106% 缩放与
    // 暂停缩小 0.90 的实时视觉矩形）—— 旧实现锚在 Stack 盒上，暂停态
    // 飞行起点比可见封面大 → 观感「先回到播放态再缩小」。
    final Rect? fromRect = _rectOf(toLyrics ? _bigCoverKey : _headerCoverKey);
    widget.onToggleLyrics?.call();
    if (coverUrl == null || fromRect == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final Rect? toRect = _rectOf(toLyrics ? _headerCoverKey : _bigCoverKey);
      if (toRect == null) return;
      _runCoverFlight(from: fromRect, to: toRect, cover: coverUrl);
    });
  }

  /// 封面移动 Hero 飞行（第十八批需求：封面页⇄歌词页切换时封面平滑
  /// 移动到新位置）：Overlay 内 RectTween 驱动一枚封面图从起点矩形
  /// 飞向终点矩形，圆角随尺寸收敛；落地即移除（真实封面已就位）。
  void _runCoverFlight({
    required Rect from,
    required Rect to,
    required String cover,
  }) {
    // 第三十八批：先隐藏双侧真实封面（下一帧生效），再插入飞行封層 ——
    // 飞行期间唯一可见的封面就是封層本身，落地时真实封面原位浮现
    //（位置/尺寸与封層终点一致，无跳变）。
    setState(() => _flightActive = true);
    final OverlayEntry entry = OverlayEntry(
      builder: (BuildContext ctx) => TweenAnimationBuilder<Rect?>(
        // ⚠️ 必须用 RectTween 而非 Tween<Rect>：Tween.lerp 对 Rect 执行
        // `end - begin` 运算，Rect 无该运算符 —— 飞行动画每帧抛
        // NoSuchMethodError（用户实证日志：连续 190 次 BuildError 崩溃
        // 21 秒后触发错误页）。RectTween 用 Rect.lerp 正确插值。
        tween: RectTween(begin: from, end: to),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        builder: (BuildContext ctx, Rect? rect, _) {
          if (rect == null) return const SizedBox.shrink();
          final double side = rect.shortestSide;
          final double radius =
              side * (side > 80 ? kSquareCoverRadiusRatio : 0.175);
          return Positioned.fromRect(
            rect: rect,
            child: IgnorePointer(
              child: CoverImage(
                src: cover,
                size: side,
                radius: radius.clamp(0.0, side / 2),
                coverSize: CoverSize.large,
              ),
            ),
          );
        },
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(entry);
    Future<void>.delayed(const Duration(milliseconds: 440), () {
      if (entry.mounted) entry.remove();
      if (mounted) {
        setState(() => _flightActive = false);
      } else {
        _flightActive = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final NpPlayerSettings cfg = ref.watch(npSettingsProvider);

    // 需求「歌曲名称整块区域应透明可见歌词」：
    //  歌词视图铺满整个可视区，歌名/进度/控制区以透明浮层压在其上，
    //  歌词滚动时从歌名区域背后穿过；封面模式保持原有上下排布，
    //  仅把封面区向上避让浮层高度。
    // 需求（第十九批）：封面页样式回退上一轮 —— 歌曲信息区
    //（歌名/歌手/喜欢/评论）回到封面下方的底部浮层（第十八批曾上移
    // 至顶部，按用户反馈回退）；歌词模式底部浮层 = 歌词设置行
    //（设置键 + 翻译按键 + 喜欢/评论，设置键点击展开内联设置面板）。
    final Widget bottomOverlay = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.showLyrics) const _LyricsModeBottomBar() else _InfoSection(),
        const _ProgressSection(),
        const _ControlBar(),
        // 需求（第三十六批）：底部功能区整条移除，只保留音量条
        //（Apple Music 音量行：静音键 + 拖动条）。
        const _VolumeStrip(),
      ],
    );

    return Column(
      children: <Widget>[
        // 需求（第十六批）：顶栏恒显示歌曲来源（歌词模式不再变歌手名）
        const _TopBar(),
        // 需求（第十九批）：仅歌词页显示紧凑歌曲头部行；封面页信息区
        // 回到底部浮层（上一轮样式）；
        // 需求（第三十八批）：信息条可在设置中开关显示（showLyricsHeader），
        // 飞行期间封面槽隐藏（_flightActive）
        if (widget.showLyrics && cfg.showLyricsHeader)
          _LyricsModeHeader(
            onToggleLyrics: widget.switchable ? _handleToggleLyrics : null,
            coverKey: _headerCoverKey,
            hidden: _flightActive,
          ),
        Expanded(
          child: _PlayerStackLayout(
            showLyrics: widget.showLyrics,
            cfg: cfg,
            coverSize: _coverSize(context),
            onToggleLyrics: widget.switchable ? _handleToggleLyrics : null,
            bottomOverlay: bottomOverlay,
            bigCoverKey: _bigCoverKey,
            hideCover: _flightActive,
          ),
        ),
      ],
    );
  }
}

/// 手机横屏 Apple Music 布局（第十八批需求，参考图样式）：
///  - 左列：大封面（占屏高 ~62%，支持左右滑动切歌/长按查看）；
///  - 右列：歌名（跑马灯）+ 喜欢/评论 → 歌手 → 进度条（时间/音质居中）
///    → 上一首/播放/下一首 → 音量条 → 底部三键（歌词/隔空播放/列表）；
///  - 需求「点击即可进入歌词页」：底部歌词键（引用气泡）点击切换到
///    歌词页（右列整列替换为歌词视图，头部可点回封面）；点封面同效。
class _LandscapePhoneBody extends ConsumerStatefulWidget {
  const _LandscapePhoneBody({required this.mode});

  final NpDisplayMode mode;

  @override
  ConsumerState<_LandscapePhoneBody> createState() =>
      _LandscapePhoneBodyState();
}

class _LandscapePhoneBodyState extends ConsumerState<_LandscapePhoneBody> {
  /// 列内封面/歌词切换（null = 跟随显示模式，both 默认封面）
  bool? _paneOverride;

  /// 横屏大封面锚点（State 级持有，避免每次 build 重建 GlobalKey）
  final GlobalKey _landscapeCoverKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final NpPlayerSettings cfg = ref.watch(npSettingsProvider);
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final Size mq = MediaQuery.sizeOf(context);
    // 横屏封面随高度收敛（参考图：封面占据左列大部分高度）
    final double coverSize = (mq.height * 0.62).clamp(180.0, 340.0);
    final bool showLyrics =
        _paneOverride ?? (widget.mode == NpDisplayMode.lyrics);
    final Color tint = Colors.white.withValues(alpha: 0.78);

    final Widget coverPane = Center(
      child: _CoverSwipeArea(
        cfg: cfg,
        size: coverSize,
        onToggleLyrics: () => setState(() => _paneOverride = !showLyrics),
        coverKey: _landscapeCoverKey,
      ),
    );

    // 需求：底部三键（参考图底行）—— 歌词（进入歌词页）/ 隔空播放
    //（更多操作菜单）/ 播放列表
    final Widget bottomKeys = Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        _PlayerIconButton(
          tooltip: showLyrics ? '回封面' : '歌词',
          onTap: () => setState(() => _paneOverride = !showLyrics),
          child: Icon(
            Icons.format_quote_rounded,
            size: 22,
            color: showLyrics ? AppConstants.brandColor : tint,
          ),
        ),
        _PlayerIconButton(
          tooltip: '更多操作',
          onTap: () => showPlayerMoreSheet(context),
          child: Icon(Icons.airplay_rounded, size: 22, color: tint),
        ),
        _PlayerIconButton(
          tooltip: '播放列表',
          onTap: () => showQueueSheet(context),
          child: Icon(Icons.queue_music_rounded, size: 22, color: tint),
        ),
      ],
    );

    final Widget rightColumn = showLyrics
        ? Column(
            children: <Widget>[
              // 需求（第三十八批）：信息条可在设置中开关显示
              if (cfg.showLyricsHeader)
                _LyricsModeHeader(
                  onToggleLyrics: () =>
                      setState(() => _paneOverride = !showLyrics),
                ),
              Expanded(child: const KaraokeLyricsView()),
              SizedBox(height: 34, child: bottomKeys),
              const SizedBox(height: 8),
            ],
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 24, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // 歌名 + 喜欢/评论（参考图右上：星标 + 更多 → 本实现
                // 保留喜欢/评论语义，更多入口在底行与菜单键）
                Row(
                  children: <Widget>[
                    Expanded(
                      child: MarqueeText(
                        track?.title ?? '未在播放',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _LikeCommentActions(track: track, tint: tint),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  track?.artist ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.66),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                const _ProgressSection(),
                // 参考图：横屏控制行仅 上一首/播放暂停/下一首 三键
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      _PlayerIconButton(
                        tooltip: '上一首',
                        onTap: () =>
                            ref.read(playerProvider.notifier).previous(),
                        child: const Icon(
                          Icons.skip_previous_rounded,
                          size: 34,
                          color: Colors.white,
                        ),
                      ),
                      _LandscapePlayButton(),
                      _PlayerIconButton(
                        tooltip: '下一首',
                        onTap: () => ref.read(playerProvider.notifier).next(),
                        child: const Icon(
                          Icons.skip_next_rounded,
                          size: 34,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const _VolumeStrip(),
                SizedBox(height: 34, child: bottomKeys),
              ],
            ),
          );

    return Column(
      children: <Widget>[
        // 顶栏（收起键 + 居中来源标题 + 菜单键）
        const _TopBar(),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(flex: 5, child: coverPane),
              Expanded(flex: 6, child: rightColumn),
            ],
          ),
        ),
      ],
    );
  }
}

/// 横屏播放/暂停键（复用 _RingPlayButton 的播放/暂停/busy 逻辑）
class _LandscapePlayButton extends ConsumerWidget {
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
    return _RingPlayButton(
      playing: playing,
      busy: busy,
      onTap: () => ref.read(playerProvider.notifier).playPause(),
    );
  }
}

/// 手机端主布局：歌词/封面铺满 + 底部透明浮层（信息区/进度/控制/功能条）。
/// 浮层高度实时测量后回填给歌词（滚动居中避让）与封面（向上避让）。
class _PlayerStackLayout extends ConsumerStatefulWidget {
  /// 飞行期间隐藏真实封面（第三十八批：只渲染飞行封层防「提前出现」）
  final bool hideCover;

  const _PlayerStackLayout({
    required this.showLyrics,
    required this.cfg,
    required this.coverSize,
    required this.onToggleLyrics,
    required this.bottomOverlay,
    required this.bigCoverKey,
    this.hideCover = false,
  });

  final bool showLyrics;
  final NpPlayerSettings cfg;
  final double coverSize;
  final VoidCallback? onToggleLyrics;
  final Widget bottomOverlay;

  /// 封面页大封面锚点（第十八批：封面⇄歌词 Hero 飞行动画起点）
  final GlobalKey bigCoverKey;

  @override
  ConsumerState<_PlayerStackLayout> createState() => _PlayerStackLayoutState();
}

class _PlayerStackLayoutState extends ConsumerState<_PlayerStackLayout> {
  /// 底部浮层实测高度（初值给常见机型的估算值，首帧后校正）
  double _overlayHeight = 252;

  final GlobalKey _overlayKey = GlobalKey();

  void _measureOverlay() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final BuildContext? ctx = _overlayKey.currentContext;
      final double? h = ctx?.size?.height;
      if (h != null && h > 0 && (h - _overlayHeight).abs() > 0.5) {
        setState(() => _overlayHeight = h);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _measureOverlay();

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // 中层：封面 ⇄ 歌词（曲线成形淡入淡出切换）
        // 需求（第三十六批）修复两个观感问题：
        //  1)「切换时封面有残影」—— 旧实现入场 easeOutCubic / 出场
        //     easeInCubic 都是前段快后段慢，两帧画面同时接近全不透明，
        //     与 Hero 飞行封面叠加后视觉上出现「重影」；
        //  2)「歌词页切回封面页封面直接显示」—— 入场曲线前段过快，
        //     封面在过渡开始 ~150ms 内就到达几乎全不透明，观感是瞬跳。
        // 现改为：入场前 30% 保持隐藏后段淡入、出场前 55% 完成淡出；
        // 不做位移（Hero 飞行的 from/to 矩形按切换瞬间捕获，位移会让
        // 飞行落点与实际封面错位）。
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: AppConstants.playerPageFlip,
            switchInCurve: Curves.linear,
            switchOutCurve: Curves.linear,
            transitionBuilder: (Widget child, Animation<double> anim) {
              // 入场（anim 正向 0→1）：前 30% 隐藏后段淡入；
              // 出场（anim 反向 1→0）：前 55% 完成淡出（两帧重叠期最短）
              final bool entering = anim.status == AnimationStatus.forward;
              return FadeTransition(
                opacity: anim.drive(
                  CurveTween(
                    curve: entering
                        ? const Interval(0.30, 1.0, curve: Curves.easeOut)
                        : const Interval(0.45, 1.0, curve: Curves.easeOut),
                  ),
                ),
                child: child,
              );
            },
            child: widget.showLyrics
                ? Padding(
                    key: const ValueKey<String>('lyrics'),
                    // 需求：歌词不再全透明穿行 —— 只在歌曲名称上方、
                    // 底部信息栏下沿之上的区域显示（与封面分支同构的
                    // 底部避让，歌词不再延伸到信息区背后）
                    padding: EdgeInsets.only(bottom: _overlayHeight),
                    child: KaraokeLyricsView(
                      key: const ValueKey<String>('lyrics-view'),
                      onToggleView: widget.onToggleLyrics,
                      bottomInset: 0,
                    ),
                  )
                : Padding(
                    key: const ValueKey<String>('cover'),
                    // 封面模式：向上避让浮层，封面仍在剩余空间内居中
                    padding: EdgeInsets.only(bottom: _overlayHeight),
                    child: LayoutBuilder(
                      builder: (BuildContext ctx, BoxConstraints cons) {
                        // 封面页歌词预览占位预留，避免溢出（kgka 移植后预览加高）
                        final double reserve = switch (widget.cfg.coverLyrics) {
                          NpCoverLyricsMode.none => 0.0,
                          NpCoverLyricsMode.one => 60.0,
                          NpCoverLyricsMode.two => 102.0,
                        };
                        final double maxCover = (cons.maxHeight - reserve)
                            .clamp(0.0, cons.maxHeight);
                        // 第十八批：size 为预缩放基准，实际渲染 = size ×
                        // kCoverScale × 0.92 ≈ 1.012·size —— 钳制值按渲染
                        // 系数收敛，保证 110% 封面也不越过可视高度。
                        final double size = widget.coverSize
                            .clamp(0.0, maxCover / (kCoverScale * 0.92))
                            .toDouble();
                        return _CoverSwipeArea(
                          cfg: widget.cfg,
                          size: size,
                          onToggleLyrics: widget.onToggleLyrics,
                          coverKey: widget.bigCoverKey,
                          hidden: widget.hideCover,
                        );
                      },
                    ),
                  ),
          ),
        ),
        // 顶层：透明底部浮层（歌词从其背后穿过）
        Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            key: _overlayKey,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[widget.bottomOverlay],
          ),
        ),
      ],
    );
  }
}

/// 封面手势区（第三十四批需求：左右滑动切歌 = 切换歌曲封面，PageView 观感）：
///  - 拖动期间：旧封面 1:1 跟手平移，**新封面（下一首/上一首）从滑动方向
///    的反方向跟手出现**（左滑下一首从右侧入画 / 右滑上一首从左侧入画），
///    相邻封面取自播放队列并预取，画面全程无空档；
///  - 松手超过阈值：旧封面沿拖动方向平滑滑出屏幕，新封面从松手位置
///    平滑归位中心，同时切歌；
///  - 未过阈值：旧封面平滑回中心，新封面平滑退回屏外（不瞬跳）；
///  - 单击封面 → 切换歌词视图；长按封面 → 全屏查看 + 保存。
class _CoverSwipeArea extends ConsumerStatefulWidget {
  const _CoverSwipeArea({
    required this.cfg,
    required this.size,
    required this.onToggleLyrics,
    required this.coverKey,
    this.hidden = false,
  });

  final NpPlayerSettings cfg;
  final double size;
  final VoidCallback? onToggleLyrics;

  /// 常态大封面锚点（第十八批：Hero 飞行动画定位）
  final GlobalKey coverKey;

  /// 飞行期间隐藏真实封面（第三十八批：只渲染飞行封層）
  final bool hidden;

  @override
  ConsumerState<_CoverSwipeArea> createState() => _CoverSwipeAreaState();
}

class _CoverSwipeAreaState extends ConsumerState<_CoverSwipeArea>
    with SingleTickerProviderStateMixin {
  /// 触发切歌的拖动阈值
  static const double _triggerDistance = 88;

  /// 滑出/滑入共用动画（切歌过程 = 旧封面滑出 + 新封面滑入同时进行）
  late final AnimationController _slide =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 300),
        value: 1,
      )..addStatusListener((AnimationStatus st) {
        if (st == AnimationStatus.completed) _onSlideDone();
      });

  double _dragDx = 0;

  /// 拖动方向：1 = 右滑（上一首，新封面从左侧出现）；
  /// -1 = 左滑（下一首，新封面从右侧出现 —— 需求：新封面从滑动方向的
  /// 反方向出现）
  int _dir = 1;

  /// 松手后的收尾模式：true = 切歌（滑出/滑入归位），
  /// false = 回弹（旧封面回中心，新封面退回屏外）
  bool _switching = false;

  /// 滑出阶段的旧封面 / 跟手阶段的新封面（null = 非过渡态）
  String? _outgoingCover;
  String? _incomingCover;

  /// 松手时的拖动偏移（滑出动画起点）
  double _releaseDx = 0;

  /// 松手时刻的按压缩小系数（1 - 0.04p，第十八批抖动修复）：
  /// 跟手态常态封面按 1-0.04p 缩小，松手切换到冻结封面若回满尺寸
  /// 会瞬间变大又回缩（抖动）；收尾动画全程保持松手时刻的缩小系数。
  double _releaseP = 0;

  bool get _transitioning => _outgoingCover != null;

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- 手势

  void _onDragUpdate(DragUpdateDetails d) {
    if (_transitioning) return; // 过渡中忽略新拖动，避免抖动
    setState(() => _dragDx += d.delta.dx);
    // 拖动开始即预取相邻封面（内存缓存），保证滑入画面无空档
    _prefetchNeighbors();
  }

  Future<void> _onDragEnd(DragEndDetails d) async {
    if (_transitioning) return;
    final double dx = _dragDx;
    if (dx.abs() < _triggerDistance) {
      // 未过阈值：平滑回弹（旧封面回中心，新封面退回屏外）
      _startSpringBack(dx);
      return;
    }
    _startSwitch(dx);
  }

  /// 拖动方向的邻曲封面（右滑 = 上一首，左滑 = 下一首）；无队列/单曲返回 null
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

  /// 平滑回弹（未过阈值）：拖动期间新封面已从反方向跟手露脸，
  /// 回弹时它退回屏外原位（不瞬跳，全程无空档）。
  void _startSpringBack(double from) {
    setState(() {
      _outgoingCover = ref.read(playerProvider).currentTrack?.cover;
      _incomingCover = _neighborCover(from);
      _switching = false;
      _dir = from > 0 ? 1 : -1;
      _releaseDx = from;
      _releaseP = (from.abs() / _triggerDistance).clamp(0.0, 1.0);
      // ⚠️ 必须重置拖动偏移：回弹结束后常规态按 _dragDx 平移渲染，
      // 残留偏移会让封面永久停在松手位置（「未切歌封面卡住」根因）
      _dragDx = 0;
    });
    _slide.forward(from: 0);
  }

  /// 切歌过渡：旧封面沿拖动方向滑出，新封面从反方向滑入；同时立即切歌
  void _startSwitch(double dx) {
    final PlayerState ps = ref.read(playerProvider);
    if (!ps.hasQueue) {
      // 无队列无法切歌：按未过阈值回弹，而不是静默返回（否则封面卡在松手位置）
      _startSpringBack(dx);
      return;
    }
    setState(() {
      _outgoingCover = ps.currentTrack?.cover;
      _incomingCover = _neighborCover(dx);
      _switching = true;
      _dir = dx > 0 ? 1 : -1;
      _releaseDx = dx;
      _releaseP = (dx.abs() / _triggerDistance).clamp(0.0, 1.0);
      _dragDx = 0;
    });
    _slide.forward(from: 0);
    // 音频切歌与动画并行：内核队列已预解析直链，seek 即播
    final PlayerNotifier notifier = ref.read(playerProvider.notifier);
    if (_dir > 0) {
      unawaited(notifier.previous());
    } else {
      unawaited(notifier.next());
    }
  }

  void _onSlideDone() {
    if (!mounted || !_transitioning) return;
    setState(() {
      _outgoingCover = null;
      _incomingCover = null;
      _switching = false;
      _releaseDx = 0;
      _releaseP = 0;
      _dragDx = 0; // 双保险：任何路径残留的拖动偏移一并归零
    });
  }

  // ---------------------------------------------------------------- 预取

  /// 预取相邻封面（播放页大图档位），命中内存缓存后滑入无空档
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
        unawaited(fetchBytes(c, CoverSize.large));
      }
    }
  }

  // ---------------------------------------------------------------- 渲染

  @override
  Widget build(BuildContext context) {
    final PlayerState ps = ref.watch(playerProvider);
    final Track? track = ps.currentTrack;
    final double p = (_dragDx.abs() / _triggerDistance).clamp(0.0, 1.0);

    // 需求：封面页歌词预览（借鉴 kgka_Music_hl）—— 封面下方显示当前行，
    // 可选一行/两行，默认一行；占位高度在封面尺寸计算时预留，避免溢出。
    final bool showPreview = widget.cfg.coverLyrics != NpCoverLyricsMode.none;

    // 第十八批：封面 110% 后实际渲染边长（ CoverArtView 内部
    // size × kCoverScale × 0.92）—— 渲染盒随之放大，否则 SizedBox
    // 的紧约束会把 110% 钳回 100%（缩放失效根因）；
    // 完全滑出屏幕所需距离按渲染边长重算。
    final double rendered = widget.size * kCoverScale * 0.92;
    final double boxSide = math.max(widget.size, rendered);
    final double side = rendered + 48;

    return Center(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onToggleLyrics,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: boxSide,
              height: boxSide,
              child: AnimatedBuilder(
                animation: _slide,
                builder: (BuildContext ctx, Widget? _) {
                  final double t = _slide.value.clamp(0.0, 1.0);
                  final double ease = Curves.easeOutCubic.transform(t);

                  // ---- 收尾态：切歌（旧滑出+新滑入）/ 回弹（旧回中心+新退屏外）
                  if (_outgoingCover != null) {
                    // 需求修复（暂停滑动封面短暂变大再变小）：过渡态冻结封面
                    // 必须与常态 CoverArtView 同尺寸 —— 常态 = size*kCoverScale*0.92
                    // 再乘暂停缩小 0.90，旧实现冻结封面恒全尺寸 1:1，暂停时
                    // 松手回弹瞬间封面突然变大、回弹结束又缩回 0.90。
                    // 第十八批抖动修复：跟手态常态封面还有按压缩小（1-0.04p），
                    // 松手瞬间冻结封面若回满尺寸同样突变 —— 收尾动画全程
                    // 保持松手时刻的缩小系数，松手↔收尾完全无跳变。
                    final double frozenFactor =
                        kCoverScale *
                        (1 - 0.04 * _releaseP) *
                        (ps.playing ? 1.0 : 0.90) *
                        0.92;
                    // 收尾终点：切歌 = 沿方向滑出屏幕；回弹 = 回到中心。
                    // 新封面起点 = 松手时拖动位（跟手阶段已在屏边露出），
                    // 终点：切歌 = 归位中心；回弹 = 退回屏外（不瞬跳）。
                    final double outEnd = _switching ? _dir * side : 0.0;
                    final double outX = ui.lerpDouble(
                      _releaseDx,
                      outEnd,
                      ease,
                    )!;
                    final double inRest = -_dir * side;
                    final double inStart = _releaseDx - _dir * side;
                    final double inEnd = _switching ? 0.0 : inRest;

                    return Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Transform.translate(
                          offset: Offset(outX, 0),
                          child: _FrozenCover(
                            cover: _outgoingCover,
                            size: widget.size * frozenFactor,
                            style: widget.cfg.coverStyle,
                          ),
                        ),
                        if (_incomingCover != null)
                          Transform.translate(
                            offset: Offset(
                              ui.lerpDouble(inStart, inEnd, ease)!,
                              0,
                            ),
                            child: _FrozenCover(
                              cover: _incomingCover,
                              size: widget.size * frozenFactor,
                              style: widget.cfg.coverStyle,
                            ),
                          ),
                      ],
                    );
                  }

                  // ---- 跟手态：旧封面 1:1 跟手 + 新封面从滑动方向的反方向
                  //      跟手出现（PageView 观感）；无队列/单曲无邻曲不渲染。
                  //      第三十八批：整块包 Opacity —— 飞行期间真实封面隐藏，
                  //      防止终点封面随页面淡入提前显形；锚点落在 CoverArtView
                  //      渲染盒上（含 106% 与暂停 0.90 的实时视觉矩形）。
                  final String? neighbor = _dragDx == 0
                      ? null
                      : _neighborCover(_dragDx);
                  final double inOffset =
                      _dragDx - (_dragDx > 0 ? 1 : -1) * side;
                  return Opacity(
                    opacity: widget.hidden ? 0 : 1,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Transform.translate(
                          offset: Offset(_dragDx, 0),
                          child: Transform.scale(
                            scale: 1 - 0.04 * p,
                            child: CoverArtView(
                              key: widget.coverKey,
                              style: widget.cfg.coverStyle,
                              cover: track?.cover,
                              playing: ps.playing,
                              size: widget.size,
                              onLongPress: track?.cover == null
                                  ? null
                                  : () => showCoverViewer(
                                      context,
                                      cover: track!.cover,
                                      title: '${track.title} - ${track.artist}',
                                    ),
                            ),
                          ),
                        ),
                        if (neighbor != null && _dragDx.abs() > 2)
                          Transform.translate(
                            offset: Offset(inOffset, 0),
                            child: _FrozenCover(
                              cover: neighbor,
                              size:
                                  widget.size *
                                  kCoverScale *
                                  (1 - 0.04 * p) *
                                  (ps.playing ? 1.0 : 0.90) *
                                  0.92,
                              style: widget.cfg.coverStyle,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // 需求：封面页歌词预览（kgka 风格：当前行大字 + 副行，可选一行/两行）
            if (showPreview) ...<Widget>[
              const SizedBox(height: 12),
              _CoverLyricsPreview(
                mode: widget.cfg.coverLyrics,
                width: rendered,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 过渡态的静态封面（不做 Hero/暂停缩放/长按，纯画面）：
/// 与 CoverArtView 相同的投影观感，图像走 CoverImage 内存缓存即时渲染。
/// 圆角随 coverStyle（需求修复：方形圆角设置下，滑动回弹/切歌过渡
/// 不再一瞬间变回无圆角方形 —— 旧实现未读圆角设置）。
class _FrozenCover extends StatelessWidget {
  const _FrozenCover({
    required this.cover,
    required this.size,
    required this.style,
  });

  final String? cover;
  final double size;
  final NpCoverStyle style;

  @override
  Widget build(BuildContext context) {
    // 与 CoverArtView 同一圆角比例（需求：方形圆角为默认样式）
    final double radius = style == NpCoverStyle.rounded
        ? size * kSquareCoverRadiusRatio
        : 0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius > 0 ? BorderRadius.circular(radius) : null,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CoverImage(
          src: cover,
          size: size,
          radius: 0,
          coverSize: CoverSize.large,
          // 切歌过渡期新封面加载时保留旧画面（无缝滑入）
          keepOldWhileLoading: true,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 平板

class _TabletBody extends ConsumerWidget {
  const _TabletBody({required this.mode});

  final NpDisplayMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final NpPlayerSettings cfg = ref.watch(npSettingsProvider);
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final bool playing = ref.watch(
      playerProvider.select((PlayerState s) => s.playing),
    );
    // 需求（第十六批）：横屏播放适配手机与平板比例 ——
    //  - 手机横屏（shortestSide < 600）：封面列更宽（6:4），封面尺寸
    //    随高度收敛（0.40 高度）；
    //  - 平板（shortestSide >= 600）：均衡 5:5，封面随高度放大
    //    （0.52 高度）；竖屏平板保持 300px。
    final Size mq = MediaQuery.sizeOf(context);
    final bool landscape = mq.width > mq.height;
    final bool tablet = mq.shortestSide >= AppConstants.wideBreakpoint;
    final double coverSize = landscape
        ? (mq.height * (tablet ? 0.52 : 0.40)).clamp(150.0, 340.0)
        : 300;

    final Widget coverColumn = Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: CoverArtView(
              style: cfg.coverStyle,
              cover: track?.cover,
              playing: playing,
              size: coverSize,
              onLongPress: track?.cover == null
                  ? null
                  : () => showCoverViewer(
                      context,
                      cover: track!.cover,
                      title: '${track.title} - ${track.artist}',
                    ),
            ),
          ),
        ),
        _InfoSection(),
        const _ProgressSection(),
        const _ControlBar(),
        const SizedBox(height: 8),
        // 需求（第三十六批）：平板底部同步只保留音量条
        const _VolumeStrip(),
      ],
    );

    switch (mode) {
      case NpDisplayMode.both:
        return Column(
          children: <Widget>[
            _TopBar(),
            Expanded(
              child: Row(
                children: <Widget>[
                  // 需求（第十六批）：手机横屏封面列更宽（6:4），平板 5:5
                  Expanded(flex: tablet ? 5 : 6, child: coverColumn),
                  Expanded(
                    flex: tablet ? 5 : 4,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(8, 12, 8, 24),
                      child: const KaraokeLyricsView(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      case NpDisplayMode.lyrics:
        return Column(
          children: <Widget>[
            const _TopBar(),
            // 需求（第十六批）：歌词模式（含横屏/平板）同样显示
            // 紧凑歌曲头部行，与手机歌词样式一致；
            // 需求（第三十八批）：信息条可在设置中开关显示
            if (cfg.showLyricsHeader) _LyricsModeHeader(),
            Expanded(child: const KaraokeLyricsView()),
          ],
        );
      case NpDisplayMode.cover:
        return Column(
          children: <Widget>[
            _TopBar(),
            Expanded(child: coverColumn),
          ],
        );
    }
  }
}

// ---------------------------------------------------------------- 顶部栏

/// Apple Music 顶栏（第三十六批重构）：收起键 + 居中标题 + 右上角菜单键。
///  - 封面页：居中显示「播放来源」（队列名，如歌单名/缓存音乐），
///    无来源时回退歌手名；歌词页保持歌手名；
///  - 需求（第三十六批）：右上角 MV 与分享按键移除，改**单菜单键**（⋯），
///    MV / 分享给好友等入口移至菜单（showPlayerMoreSheet）；
///  - 需求（第三十六批）：按键全面去玻璃化 —— Apple Music 裸键形态
///    （透明底 + 白图标 + 按压缩放反馈）。
class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final String? title = ref.watch(
      playerProvider.select((PlayerState s) => s.queueTitle),
    );
    // 需求（第十六批）：封面页/歌词页顶部恒显示「歌曲播放来源」——
    // 歌词样式进入时不再变歌手名；歌手名移入下方紧凑歌曲头部行。
    // 来源 = 当前播放队列名（歌单名/缓存音乐/搜索播放等），
    // 无队列来源时回退歌手名。
    final String center = (title != null && title.isNotEmpty)
        ? title
        : ((track?.artist.isNotEmpty ?? false) ? track!.artist : 'MingMusic');

    return SizedBox(
      height: 52,
      child: Row(
        children: <Widget>[
          const SizedBox(width: 8),
          _PlayerIconButton(
            tooltip: '收起',
            onTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            child: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 26,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  center,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // 需求（第三十六批）：右上角单菜单键 —— MV / 分享给好友 /
          // 媒体输出等入口全部收进菜单（showPlayerMoreSheet）。
          _PlayerIconButton(
            tooltip: '更多',
            onTap: () => showPlayerMoreSheet(context),
            child: const Icon(
              Icons.more_horiz_rounded,
              size: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- 信息区

/// 信息区（需求重排）：
///  - 歌曲名称和歌手名向下移动（padding 加大）；
///  - 喜欢 + 评论按键与歌曲名称/歌手名称位于同一水平线（右侧）；
///  - 歌名过长平滑跑马灯（尽头停留 3s 重新滚动）；
///  - MV 徽标仅显示 MV 文本（无播放键）、适当缩小、可在设置开关（默认开启）；
///  - 喜欢/评论键 hover/按压反馈；切歌时节流刷新喜欢列表保障红心点亮。
class _InfoSection extends ConsumerStatefulWidget {
  const _InfoSection();

  @override
  ConsumerState<_InfoSection> createState() => _InfoSectionState();
}

class _InfoSectionState extends ConsumerState<_InfoSection> {
  @override
  Widget build(BuildContext context) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final bool vip = track?.isVipOnly ?? false;
    final TextTheme theme = Theme.of(context).textTheme;
    final Color tint = Colors.white.withValues(alpha: 0.78);

    return Padding(
      // 需求（第十九批）：信息区回退至封面下方（上一轮样式），恢复
      // 第十七批排版：下边距 12 抬升信息块，进度条及以下各层位置不变
      padding: const EdgeInsets.fromLTRB(24, 3, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // 歌名（跑马灯）+ VIP 标识
                // 需求：VIP 徽标应紧靠歌名右侧，而非紧贴红心左侧 ——
                // Flexible 让跑马灯收缩到文本实际宽度，短歌名时 VIP
                // 直接跟在文字后面；长歌名跑马灯滚动，VIP 靠右定位。
                Row(
                  children: <Widget>[
                    Flexible(
                      child: MarqueeText(
                        track?.title ?? '未在播放',
                        style: theme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 21,
                        ),
                      ),
                    ),
                    if (vip) ...<Widget>[
                      // 需求：VIP 样式 —— 透明背景 + 白字 + 白色圆角描边
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.85),
                            width: 1,
                          ),
                        ),
                        child: const Text(
                          'VIP',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                // 歌手行（需求：MV 入口已移至顶栏右上角，与收起键平行）
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        track?.artist ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.66),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // 喜欢 + 评论（第十八批起共用 _LikeCommentActions，
          // 歌词页设置行同款组件；服务器红心乐观更新，切歌节流刷新）
          _LikeCommentActions(track: track, tint: tint),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

/// 喜欢 + 评论键（第十八批从 _InfoSection 提取共用）：
///  - 喜欢：服务器红心乐观更新；切歌时节流刷新喜欢列表保障红心点亮；
///  - 评论：跳转评论页；
///  - 需求（第三十六批）：移除数量角标，仅保留图标本身（Apple Music 裸键）。
class _LikeCommentActions extends ConsumerStatefulWidget {
  const _LikeCommentActions({required this.track, required this.tint});

  final Track? track;
  final Color tint;

  @override
  ConsumerState<_LikeCommentActions> createState() =>
      _LikeCommentActionsState();
}

class _LikeCommentActionsState extends ConsumerState<_LikeCommentActions> {
  int _lastSongId = 0;
  DateTime _lastLikeRefresh = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureLikeFresh();
  }

  /// 需求：播放喜欢歌曲时红心需点亮 —— 切歌时节流刷新喜欢列表，
  /// 防止「喜欢列表尚未加载/加载失败导致红心未点亮」。
  void _ensureLikeFresh() {
    final Track? track = ref.read(playerProvider).currentTrack;
    final int? songId = track?.neteaseId;
    if (songId == null || songId <= 0) return;
    if (songId == _lastSongId) return;
    final AuthState auth = ref.read(authProvider);
    if (!auth.loggedIn) return;
    _lastSongId = songId;
    final DateTime now = DateTime.now();
    if (now.difference(_lastLikeRefresh).inSeconds < 15) return;
    _lastLikeRefresh = now;
    ref.read(authProvider.notifier).refreshLikeList();
  }

  Future<void> _toggleLike(Track track) async {
    final int songId = track.neteaseId ?? 0;
    if (songId <= 0) return;
    // 第十五批需求：红心动效已移除，仅保留喜欢切换（乐观更新）
    final String? error = await ref
        .read(authProvider.notifier)
        .toggleLikeSong(songId);
    if (!mounted) return;
    if (error != null) {
      AppNotify.show(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Track? track = widget.track;
    final Color tint = widget.tint;
    // 需求（第三十六批）：移除红心/评论键上方数量角标，
    // 仅保留喜欢状态点亮（乐观更新）。
    final int? songId = track?.neteaseId;
    final bool liked =
        (songId ?? 0) > 0 &&
        ref.watch(
          authProvider.select((AuthState s) => s.likedIds.contains(songId)),
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _PlayerIconButton(
          tooltip: liked ? '取消喜欢' : '喜欢',
          onTap: track == null ? null : () => _toggleLike(track),
          child: Icon(
            liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 22,
            color: liked ? AppConstants.brandColor : tint,
          ),
        ),
        const SizedBox(width: 10),
        _PlayerIconButton(
          tooltip: '评论',
          onTap: track == null
              ? null
              : () => context.push('/comments', extra: track),
          child: Icon(Icons.mode_comment_outlined, size: 21, color: tint),
        ),
      ],
    );
  }
}

/// 歌词模式紧凑歌曲头部（需求第十六批，第十九批滑动样式对齐播放条）：
///  - 小封面（56px，需求「顶部信息位置封面显示更大」）+ 歌名/歌手，
///    歌名与封面页同款跑马灯滚动；
///  - 点击头部回到封面视图（与点歌词区同效）；
///  - 第十九批需求：左右滑动切换歌曲封面 **完全借鉴播放条样式** ——
///    画面切换完全发生在封面框内（ClipRRect 裁剪，不再溢出到槽外），
///    当前封面跟手滑出、邻曲封面从滑动方向反方向在裁剪内跟手出现；
///    **歌名/歌手信息不参与滑动**（需求「不变歌曲名称信息只变封面」）；
///    松手过阈值（56px 或 800px/s）立即切歌 + 收尾动画（冻结画面），
///    未过阈值平滑弹回。
class _LyricsModeHeader extends ConsumerStatefulWidget {
  const _LyricsModeHeader({
    this.onToggleLyrics,
    this.coverKey,
    this.hidden = false,
  });

  final VoidCallback? onToggleLyrics;

  /// 小封面锚点（第十八批：封面⇄歌词 Hero 飞行动画终点）
  final GlobalKey? coverKey;

  /// 飞行期间隐藏封面槽（第三十八批：只渲染飞行封層防「提前出现」）
  final bool hidden;

  @override
  ConsumerState<_LyricsModeHeader> createState() => _LyricsModeHeaderState();
}

class _LyricsModeHeaderState extends ConsumerState<_LyricsModeHeader>
    with SingleTickerProviderStateMixin {
  /// 触发切歌的拖动阈值 / 封面槽边长 / 完全滑出裁剪所需距离。
  /// 第三十八批修复「滑动时只显示上/下一首封面的一半」：旧滑出距离
  /// = 槽宽 + 14，但拖动钳制只有槽宽 —— 邻曲封面在钳制终点永远差
  /// 14px 滑不满，观感只露出大半张；现在滑入/滑出距离 = 槽宽，钳制
  /// 终点邻曲封面恰好完全覆盖封面槽，阈值改 50 保持在钳制范围内可达。
  static const double _triggerDistance = 50;
  static const double _slotSize = 56;
  static const double _exitDistance = _slotSize;

  late final AnimationController _anim =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 240),
        value: 1,
      )..addStatusListener((AnimationStatus st) {
        if (st == AnimationStatus.completed) _onSettleDone();
      });

  double _dx = 0;
  bool _switching = false;
  int _dir = 1;
  double _releaseDx = 0;

  /// 收尾态冻结画面（播放条同款机制）：松手即切歌，provider 已切到
  /// 新歌，收尾动画期间必须渲染松手时刻的旧/新封面，防切换跳变
  String? _oldCover;
  String? _inCover;

  /// 方向邻曲封面（dir>0 = 上一首 / dir<0 = 下一首）；无队列/单曲返回 null
  String? _neighborCoverByDir(int dir) {
    final PlayerState ps = ref.read(playerProvider);
    if (!ps.hasQueue || ps.queue.length <= 1) return null;
    final int len = ps.queue.length;
    final int neighborIndex = dir > 0
        ? (ps.index - 1 + len) % len
        : (ps.index + 1) % len;
    return ps.queue[neighborIndex].cover;
  }

  void _onDragUpdate(DragUpdateDetails d) {
    if (_anim.isAnimating) return;
    final PlayerState ps = ref.read(playerProvider);
    if (!ps.hasQueue || ps.queue.length <= 1) {
      // 无相邻歌曲：阻尼半程回弹（跟手感有，永远拉不满，不误切 ——
      // 播放条同款）
      setState(
        () => _dx = (_dx + d.delta.dx * 0.35).clamp(
          -_slotSize * 0.18,
          _slotSize * 0.18,
        ),
      );
      return;
    }
    // 单次手势至多切一首：偏移钳制在一个封面位内，邻曲封面完全
    // 滑入裁剪框后不再变化（播放条同款）
    setState(() => _dx = (_dx + d.delta.dx).clamp(-_slotSize, _slotSize));
    _prefetchNeighbors();
  }

  void _onDragEnd(DragEndDetails d) {
    if (_anim.isAnimating) return;
    final double dx = _dx;
    final double vx = d.velocity.pixelsPerSecond.dx;
    final bool pass = dx.abs() > _triggerDistance || vx.abs() > 800;
    final PlayerState ps = ref.read(playerProvider);
    final bool canSwitch = pass && ps.hasQueue && ps.queue.length > 1;
    setState(() {
      _switching = canSwitch;
      _dir = dx > 0 || (dx == 0 && vx > 0) ? 1 : -1;
      _releaseDx = dx;
      _oldCover = ps.currentTrack?.cover;
      _inCover = canSwitch ? _neighborCoverByDir(_dir) : null;
      _dx = 0;
    });
    if (canSwitch) {
      // 播放条同款：松手即切歌（音频先行，收尾动画渲染冻结画面）
      final PlayerNotifier notifier = ref.read(playerProvider.notifier);
      if (_dir > 0) {
        unawaited(notifier.previous());
      } else {
        unawaited(notifier.next());
      }
    }
    _anim.forward(from: 0);
  }

  void _onSettleDone() {
    if (!mounted) return;
    setState(() {
      _switching = false;
      _releaseDx = 0;
      _oldCover = null;
      _inCover = null;
    });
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
    final bool settling = _anim.isAnimating;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onToggleLyrics,
      onHorizontalDragUpdate: settling ? null : _onDragUpdate,
      onHorizontalDragEnd: settling ? null : _onDragEnd,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 2, 24, 4),
        child: Row(
          children: <Widget>[
            // 封面槽：播放条同款 —— 画面切换完全发生在裁剪框内
            //（需求「在封面内切换而不是外」）
            _buildCoverSlot(track),
            const SizedBox(width: 12),
            // 歌名/歌手：静态列，不参与滑动位移
            //（需求「不变歌曲名称信息只变封面」）
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  MarqueeText(
                    track?.title ?? '未在播放',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    track?.artist ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.60),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 封面滑动槽（播放条 _SwipeSeekCover 同款机制）：ClipRRect 圆角裁剪
  /// 内当前封面跟手滑出 + 邻曲封面从滑动方向反方向跟手出现；收尾动画
  /// 渲染松手时刻的冻结画面（切歌归位 / 未过阈值退回裁剪外）。
  /// 第三十八批：飞行期间整槽 Opacity 隐藏（只渲染飞行封層）。
  Widget _buildCoverSlot(Track? track) {
    final bool settling = _anim.isAnimating;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: _slotSize,
        height: _slotSize,
        child: Opacity(
          opacity: widget.hidden ? 0 : 1,
          child: AnimatedBuilder(
            animation: _anim,
            builder: (BuildContext ctx, Widget? _) {
              final double ease = Curves.easeOutCubic.transform(
                _anim.value.clamp(0.0, 1.0),
              );

              // ---- 收尾态：切歌（新归位）/ 回弹（旧回中心、新退回裁剪外）
              final double dx;
              final String? currentSrc;
              final String? neighborSrc;
              double neighborOffset = 0;
              if (settling) {
                final double outEnd = _switching ? _dir * _exitDistance : 0.0;
                dx = ui.lerpDouble(_releaseDx, outEnd, ease)!;
                currentSrc = _oldCover;
                neighborSrc = _inCover;
                if (_inCover != null) {
                  final double inStart = _releaseDx - _dir * _exitDistance;
                  final double inEnd = _switching ? 0.0 : -_dir * _exitDistance;
                  neighborOffset = ui.lerpDouble(inStart, inEnd, ease)!;
                }
              } else {
                // ---- 跟手态：当前封面 1:1 跟手 + 邻曲封面反方向跟手出现
                dx = _dx;
                currentSrc = track?.cover;
                final String? neighbor = _dx == 0
                    ? null
                    : _neighborCoverByDir(_dx > 0 ? 1 : -1);
                neighborSrc = _dx.abs() > 2 ? neighbor : null;
                if (neighborSrc != null) {
                  neighborOffset = _dx - (_dx > 0 ? 1 : -1) * _exitDistance;
                }
              }

              return Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: Transform.translate(
                      offset: Offset(dx, 0),
                      child: KeyedSubtree(
                        key: widget.coverKey,
                        child: CoverImage(
                          src: currentSrc,
                          size: _slotSize,
                          radius: 0,
                          // 切歌瞬间 provider 已变，保留旧画面到收尾结束
                          keepOldWhileLoading: true,
                        ),
                      ),
                    ),
                  ),
                  if (neighborSrc != null)
                    Positioned.fill(
                      child: Transform.translate(
                        offset: Offset(neighborOffset, 0),
                        child: CoverImage(
                          src: neighborSrc,
                          size: _slotSize,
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

/// 歌词页底部行（需求第十八批 ③④⑤，第十九批翻译改按键；第三十八批
/// 歌词设置改底部抽屉）：
///  - 左：歌词设置键（点击弹出底部抽屉设置面板）；
///  - 右侧紧随：翻译按键（非开关 —— 点击切换，开启后与当前播放行同款样式）；
///  - 行最右：喜欢 + 评论（与封面页信息区同款 _LikeCommentActions）。
class _LyricsModeBottomBar extends ConsumerStatefulWidget {
  const _LyricsModeBottomBar();

  @override
  ConsumerState<_LyricsModeBottomBar> createState() =>
      _LyricsModeBottomBarState();
}

class _LyricsModeBottomBarState extends ConsumerState<_LyricsModeBottomBar> {
  @override
  Widget build(BuildContext context) {
    final NpPlayerSettings cfg = ref.watch(npSettingsProvider);
    final NpSettingsNotifier notifier = ref.read(npSettingsProvider.notifier);
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final Color tint = Colors.white.withValues(alpha: 0.78);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 12, 0),
      child: SizedBox(
        height: 44,
        child: Row(
          children: <Widget>[
            // 需求（第三十六批）：歌词设置键 =「圆形边框 + 横向三点」；
            // 需求（第三十八批）：点击改为**从底部弹出抽屉 UI**
            //（含模糊设置/顶部信息条开关），不再内联展开
            _LyricsDotsSettingsButton(
              tooltip: '歌词设置',
              onTap: () => _showLyricsSettingsSheet(context),
            ),
            const SizedBox(width: 10),
            // 需求（第三十六批）：翻译按键改「椭圆边框单『译』字」——
            // 未开启黯淡，开启后与当前播放行同款样式（实白加重）
            _TranslateButton(
              value: cfg.showTranslation,
              onChanged: notifier.setShowTranslation,
            ),
            const Spacer(),
            // 需求⑤：行最右侧 = 喜欢 + 评论
            _LikeCommentActions(track: track, tint: tint),
          ],
        ),
      ),
    );
  }
}

/// 歌词设置底部抽屉（第三十八批需求：点击歌词设置键从底部弹出，
/// 不再内联展开；新增**模糊设置**与**顶部信息条开关**）：
///  - 字号 / 行距 / 淡出 / 非活跃行模糊 滑杆；
///  - 对齐方式（左/中）；
///  - 时刻保持居中 / 高亮已唱 / 顶部歌曲信息条 开关。
///（翻译开关仍在设置行的『译』键上，抽屉内不重复）
Future<void> _showLyricsSettingsSheet(BuildContext context) {
  return showMingSheet<void>(
    context,
    barrierLabel: '歌词设置',
    builder: (BuildContext ctx) => const _LyricsSettingsSheet(),
  );
}

/// 歌词设置抽屉内容（GlassSheet 玻璃底板，复用 _Mini* 紧凑控件）。
class _LyricsSettingsSheet extends ConsumerWidget {
  const _LyricsSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final NpPlayerSettings cfg = ref.watch(npSettingsProvider);
    final NpSettingsNotifier notifier = ref.read(npSettingsProvider.notifier);

    return GlassSheet(
      borderRadius: 24,
      maxHeight: MediaQuery.sizeOf(context).height * 0.55,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(top: 10, bottom: 10),
                child: Text(
                  '歌词设置',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            // 行 1：字号 + 行距
            Row(
              children: <Widget>[
                _MiniSlider(
                  label: '字号',
                  value: (cfg.lyricFontSize - 12) / 28,
                  display: '${cfg.lyricFontSize.round()}px',
                  onChanged: (double v) =>
                      notifier.setLyricFontSize(12 + v * 28),
                ),
                const SizedBox(width: 14),
                _MiniSlider(
                  label: '行距',
                  value: (cfg.lyricLineGap - 8) / 40,
                  display: '${cfg.lyricLineGap.round()}px',
                  onChanged: (double v) => notifier.setLyricLineGap(8 + v * 40),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 行 2：淡出 + 模糊（第三十八批新增抽屉内模糊设置）
            Row(
              children: <Widget>[
                _MiniSlider(
                  label: '淡出',
                  value: cfg.lyricFade,
                  display: '${(cfg.lyricFade * 100).round()}%',
                  onChanged: notifier.setLyricFade,
                ),
                const SizedBox(width: 14),
                _MiniSlider(
                  label: '模糊',
                  value: cfg.lyricBlur / 1.5,
                  display: '${cfg.lyricBlur.toStringAsFixed(1)}px',
                  onChanged: (double v) => notifier.setLyricBlur(v * 1.5),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // 行 3：对齐
            Row(
              children: <Widget>[
                const Text(
                  '对齐',
                  style: TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
                const SizedBox(width: 10),
                _MiniSegmented<NpLyricAlign>(
                  groups: const <(NpLyricAlign, String)>[
                    (NpLyricAlign.left, '左对齐'),
                    (NpLyricAlign.center, '居中'),
                  ],
                  value: cfg.lyricAlign,
                  onChanged: notifier.setLyricAlign,
                ),
              ],
            ),
            const SizedBox(height: 10),
            // 行 4：开关组（时刻居中 / 高亮已唱 / 顶部信息条）
            Row(
              children: <Widget>[
                _MiniSwitch(
                  label: '时刻居中',
                  value: cfg.lyricAlwaysCenter,
                  onChanged: notifier.setLyricAlwaysCenter,
                ),
                const Spacer(),
                _MiniSwitch(
                  label: '高亮已唱',
                  value: cfg.highlightPlayed,
                  onChanged: notifier.setHighlightPlayed,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                // 需求（第三十八批）：顶部歌曲信息条可开关显示
                _MiniSwitch(
                  label: '顶部歌曲信息条',
                  value: cfg.showLyricsHeader,
                  onChanged: notifier.setShowLyricsHeader,
                ),
                const Spacer(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 歌词设置面板已改为底部抽屉（第三十八批需求）：内容见
/// [_LyricsSettingsSheet]，内联面板类已移除。

/// 面板内迷你滑杆（半宽：label + Slider + display）
class _MiniSlider extends StatelessWidget {
  const _MiniSlider({
    required this.label,
    required this.value,
    required this.display,
    required this.onChanged,
  });

  final String label;
  final double value;
  final String display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.80),
              fontSize: 11.5,
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.5,
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 11),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              ),
              child: Slider(
                value: value.clamp(0.0, 1.0),
                activeColor: AppConstants.brandColor,
                onChanged: onChanged,
              ),
            ),
          ),
          Text(
            display,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 10,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// 面板内迷你分段选择（对齐方式）
class _MiniSegmented<T> extends StatelessWidget {
  const _MiniSegmented({
    required this.groups,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> groups;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final (T v, String label) in groups)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(v),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  color: v == value
                      ? Colors.white.withValues(alpha: 0.18)
                      : Colors.transparent,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: v == value
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.55),
                    fontSize: 11,
                    fontWeight: v == value ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 面板内迷你开关（文字 + 小号 Switch）
class _MiniSwitch extends StatelessWidget {
  const _MiniSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              color: value
                  ? Colors.white.withValues(alpha: 0.92)
                  : Colors.white.withValues(alpha: 0.50),
              fontSize: 11.5,
              fontWeight: value ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 34,
            height: 22,
            child: Transform.scale(
              scale: 0.72,
              child: Switch.adaptive(
                value: value,
                activeThumbColor: AppConstants.brandColor,
                onChanged: onChanged,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 歌词设置键（第三十六批需求，样式对齐参考图）：圆形边框 + 横向三点。
/// 第三十八批：点击弹出底部抽屉，不再内联展开，active 态已移除。
class _LyricsDotsSettingsButton extends StatelessWidget {
  const _LyricsDotsSettingsButton({required this.tooltip, required this.onTap});

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // 第三十八批：Colors.white45 已从 SDK 移除，改用等值常量（45% 白）
    const Color c = Color(0x73FFFFFF);
    return Tooltip(
      message: tooltip,
      triggerMode: TooltipTriggerMode.longPress,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: c, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < 3; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 3),
                Container(
                  width: 3.2,
                  height: 3.2,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xB3FFFFFF),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 翻译按键（第三十六批需求，样式对齐参考图）：椭圆边框 + 单个「译」字 ——
/// 未开启 = 黯淡（白 38% 边框/文字），开启 = 与当前播放行同款样式
///（实白、加重）
class _TranslateButton extends StatelessWidget {
  const _TranslateButton({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // 当前播放行样式 = 实白（与歌词活跃行一致）；未开启 = 黯淡 38%
    final Color c = value ? Colors.white : Colors.white.withValues(alpha: 0.38);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Container(
        width: 42,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // 椭圆（胶囊）边框 = 圆角半径取半高
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c, width: 1.2),
        ),
        child: Text(
          '译',
          style: TextStyle(
            color: c,
            fontSize: 14,
            fontWeight: value ? FontWeight.w800 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// 播放页圆形交互键（Apple Music 裸键形态，第三十六批去玻璃化）：
/// 透明底 + hover 半透明白圆 + 按压缩放反馈，无任何玻璃层。
class _PlayerIconButton extends StatefulWidget {
  const _PlayerIconButton({
    required this.onTap,
    required this.child,
    this.tooltip,
  });

  final VoidCallback? onTap;
  final Widget child;
  final String? tooltip;

  @override
  State<_PlayerIconButton> createState() => _PlayerIconButtonState();
}

class _PlayerIconButtonState extends State<_PlayerIconButton> {
  bool _hover = false;
  bool _press = false;

  @override
  Widget build(BuildContext context) {
    final Widget icon = AnimatedScale(
      scale: _press ? 0.84 : (_hover ? 1.1 : 1.0),
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(child: widget.child),
      ),
    );

    final Widget pane = AnimatedContainer(
      duration: const Duration(milliseconds: 130),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _hover
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.transparent,
      ),
      child: icon,
    );

    Widget result = GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _press = true),
      onTapUp: (_) => setState(() => _press = false),
      onTapCancel: () => setState(() => _press = false),
      child: MouseRegion(
        cursor: widget.onTap == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() {
          _hover = false;
          _press = false;
        }),
        child: pane,
      ),
    );

    if (widget.tooltip != null) {
      result = Tooltip(
        message: widget.tooltip!,
        preferBelow: false,
        verticalOffset: 24,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(fontSize: 11.5, color: Colors.white),
        child: result,
      );
    }
    return result;
  }
}

// ---------------------------------------------------------------- MV 入口

/// MV 入口已移至顶栏右上角（需求：与收起按键平行），原胶囊组件移除；
/// 入口逻辑见 _TopBar 内的 Icons.movie_outlined IconButton。

// ---------------------------------------------------------------- 封面页歌词预览

/// 封面页歌词预览（需求：完全仿照 kgka_Music_hl 封面播放页）：
///  - 主行：当前播放行大字白色（22px/w900），左对齐；
///    原文有逐字歌词（yrc）→ 逐字播放动画（[_KaraokeText] 卡拉OK渐进）；
///    无逐字 → 跑马灯防溢出；
///  - 副行（固定规则，不随「显示翻译」设置变化）：
///    翻译/音译存在 → 一行原文一行翻译（非中文歌）；
///    无翻译 → 下一非空行（中文歌显示两行原文）；
///  - 一行/两行两种模式，默认一行；无歌词时显示占位避免布局跳动；
///  - 换行时 AnimatedSwitcher 平滑过渡（对齐 kgka 260ms）。
class _CoverLyricsPreview extends ConsumerWidget {
  const _CoverLyricsPreview({required this.mode, required this.width});

  final NpCoverLyricsMode mode;
  final double width;

  /// 解析当前行：主行（逐字/普通）+ 副行 + 主行时间戳（滚动切换 key）
  /// + 行尾时间（无逐字时按行时长映射滚动进度）。
  ///
  /// 需求（kgka_Music_hl 对齐）：
  ///  - 双行模式副行规则（不随「显示翻译」设置变化）：
  ///    翻译/音译存在时显示翻译 —— 非中文歌 = 一行原文 + 一行翻译；
  ///    无翻译时显示下一非空行 —— 中文歌 = 两行原文；
  ///  - 原文（主行）有逐字歌词（yrc）时主行走逐字播放动画（[_KaraokeText]），
  ///    无逐字（LRC / 元数据行 / 空行）回退进度同步滚动（[_SyncScrollText]）。
  ({
    YrcLine? karaoke,
    String main,
    String sub,
    int mainTime,
    int mainEnd,
    int karaokeEnd,
  })
  _resolve(ParsedLyrics lyrics, Duration position, {int? durationMs}) {
    if (lyrics.hasYrc) {
      final int idx = activeYrcIndex(lyrics.yrcLines, position);
      if (idx < 0) {
        return (
          karaoke: null,
          main: '',
          sub: '',
          mainTime: -1,
          mainEnd: -1,
          karaokeEnd: -1,
        );
      }
      final YrcLine cur = lyrics.yrcLines[idx];
      String sub = '';
      if (!cur.isMetadata) {
        // 副行：翻译/音译优先（非中文带翻译 → 一行原文一行翻译）
        final String t = lyrics.subLineFor(cur.start.inMilliseconds);
        if (t.isNotEmpty) {
          sub = t;
        } else {
          // 无翻译（中文歌）→ 显示下一非空、非元数据行（两行原文）
          for (int j = idx + 1; j < lyrics.yrcLines.length; j++) {
            final YrcLine nx = lyrics.yrcLines[j];
            if (!nx.isMetadata && nx.text.trim().isNotEmpty) {
              sub = nx.text;
              break;
            }
          }
        }
      }
      // 行尾：下一行起始（无下一行 → +8s 兜底）；逐字行由
      // [_KaraokeText] 按词时间映射，不消费 mainEnd。
      // 需求修复（歌词溢出滚动时末尾文字被遮挡）：行尾时间不超出
      // 音频时长 +800ms —— 歌词末行时间戳常超出实际音频，旧实现
      // 滚动分数永远到不了 1.0，最后一个字母/文字永久残留在可视区外。
      final int endRaw = idx + 1 < lyrics.yrcLines.length
          ? lyrics.yrcLines[idx + 1].start.inMilliseconds
          : cur.start.inMilliseconds + 8000;
      final int end = (durationMs != null && durationMs > 0)
          ? math.min(endRaw, durationMs + 800)
          : endRaw;
      // 第十六批：逐字词尾钳制用的行尾 —— 行的自然结束与音频时长的
      // 较小值，保证末词在行唱完时擦满。
      // 第十八批修复：末行不再用 start+8s 合成地平线 —— 英文歌末行
      // 常演唱超过 8 秒，词尾被截断后擦除动画被砍成瞬时跳变（观感
      // 「最后一个字未完全擦除」）。改用 [yrcLineNaturalEndMs]：
      // 有下一行取下一行起始，末行取 max(start+8s, 全部词尾)。
      final int karaokeNatural = yrcLineNaturalEndMs(lyrics.yrcLines, idx);
      final int karaokeEnd = (durationMs != null && durationMs > 0)
          ? math.min(karaokeNatural, durationMs)
          : karaokeNatural;
      return (
        karaoke: cur.isMetadata || cur.words.isEmpty ? null : cur,
        main: cur.text,
        sub: sub,
        mainTime: cur.start.inMilliseconds,
        mainEnd: end,
        karaokeEnd: karaokeEnd,
      );
    }
    final int idx = activeLyricIndex(lyrics.lrcLines, position);
    if (idx < 0) {
      return (
        karaoke: null,
        main: '',
        sub: '',
        mainTime: -1,
        mainEnd: -1,
        karaokeEnd: -1,
      );
    }
    final LyricLine cur = lyrics.lrcLines[idx];
    String sub = '';
    final String t = lyrics.subLineFor(cur.time.inMilliseconds);
    if (t.isNotEmpty) {
      sub = t;
    } else {
      // LRC 行同理：无翻译显示下一非空行
      for (int j = idx + 1; j < lyrics.lrcLines.length; j++) {
        final String txt = lyrics.lrcLines[j].text;
        if (txt.trim().isNotEmpty) {
          sub = txt;
          break;
        }
      }
    }
    final int endRaw = idx + 1 < lyrics.lrcLines.length
        ? lyrics.lrcLines[idx + 1].time.inMilliseconds
        : cur.time.inMilliseconds + 8000;
    // 同上：末行行尾截断到音频时长 +800ms，保证滚动能走满
    final int end = (durationMs != null && durationMs > 0)
        ? math.min(endRaw, durationMs + 800)
        : endRaw;
    return (
      karaoke: null,
      main: cur.text,
      sub: sub,
      mainTime: cur.time.inMilliseconds,
      mainEnd: end,
      karaokeEnd: end,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ParsedLyrics lyrics = ref.watch(currentLyricsProvider);
    final Duration position =
        ref.watch(positionProvider).value ?? Duration.zero;

    final bool two = mode == NpCoverLyricsMode.two;
    final double height = two ? 78 : 40;
    // 需求修复（歌词溢出滚动时末尾文字被遮挡）：行尾映射需要音频时长
    // 兜底（末行 +8s 兜底常超出实际音频 → 滚动分数到不了 1.0）
    final int? durationMs = ref.watch(durationProvider).value?.inMilliseconds;

    if (lyrics.isEmpty) {
      return SizedBox(
        width: width,
        height: height,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '暂无歌词',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }

    final ({
      YrcLine? karaoke,
      String main,
      String sub,
      int mainTime,
      int mainEnd,
      int karaokeEnd,
    })
    line = _resolve(lyrics, position, durationMs: durationMs);
    final String main = line.main.isEmpty ? '···' : line.main;
    final String sub = two ? line.sub : '';
    final bool useKaraoke = line.karaoke != null && line.main.isNotEmpty;

    return SizedBox(
      width: width,
      height: height,
      // 第十三批需求：封面页歌词随播放自动滚动 —— 主/副行独立滚动
      // 切换（新行从下方滑入把旧行顶上去），逐字行动画不被打断
      //（行不变时 key 不变，AnimatedSwitcher 不重建）。
      // 第十五批需求：主行横向滚动与播放进度同步（评估点 = 进度 +1s，
      // 提前 1s 滚动）—— 逐字行走 [_KaraokeText] 词级映射，逐行走
      // [_SyncScrollText] 行时长映射。
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // 主行：当前行大字（kgka：22px / w900 / height 1.22）；
          // 有逐字歌词 → 逐字播放动画（需求）
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (Widget child, Animation<double> anim) =>
                _rollTransition(child, anim, ValueKey<int>(line.mainTime)),
            child: SizedBox(
              key: ValueKey<int>(line.mainTime),
              height: 30,
              width: width,
              child: useKaraoke
                  ? _KaraokeText(
                      line: line.karaoke!,
                      width: width,
                      // 第十六批：词尾钳制行尾（末词越过行尾时行唱完即擦满）
                      lineEnd: line.karaokeEnd > 0
                          ? Duration(milliseconds: line.karaokeEnd)
                          : null,
                    )
                  : _SyncScrollText(
                      text: main,
                      width: width,
                      lineStart: Duration(
                        milliseconds: line.mainTime.clamp(0, 1 << 31),
                      ),
                      lineEnd: Duration(
                        milliseconds: math.max(line.mainEnd, line.mainTime),
                      ),
                    ),
            ),
          ),
          if (two && sub.isNotEmpty) ...<Widget>[
            const SizedBox(height: 5),
            // 副行：翻译优先，否则下一行（kgka：16px / w700 / 白 46%）
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (Widget child, Animation<double> anim) =>
                  _rollTransition(child, anim, ValueKey<String>(sub)),
              child: Text(
                sub,
                key: ValueKey<String>(sub),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.left,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.46),
                  fontSize: 16,
                  height: 1.18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 封面页歌词横向滚动的末尾露出余量（px）：满滚动时多向左偏移这几
/// 像素，使最后一个字母/文字的墨迹（含抗锯齿边缘与字形右伸）完全
/// 落在可视区内 —— 需求修复「歌词溢出自动滚动时末尾被遮挡」。
/// 8px：w900 粗体字形右伸可达 5-6px，4px 余量在部分字形下仍贴边。
const double _kLyricsTailRevealPad = 8.0;

/// 封面页歌词预览的换行过渡（第三十六批需求：借鉴 kgka_Music_hl
/// 「下一行与当前重叠渐隐渐显」）—— 新旧行**同位置叠放**，旧行原地
/// 淡出、新行原地淡入，交叉期间两行重叠呈现溶解观感（不再上下滚动）。
Widget _rollTransition(Widget child, Animation<double> anim, Key currentKey) {
  return FadeTransition(opacity: anim, child: child);
}

/// 逐字卡拉OK主行（需求：原文有逐字歌词时封面页歌词需有逐字播放动画）。
///
/// 实现：同排版双层文本叠加 —— 底层未唱色（白 40%）、顶层已唱色（白），
/// 顶层按「已唱像素宽度」ClipRect 裁剪，像素级平滑推进；
/// 进度 = positionProvider 流（200ms 粒度）+ Ticker 每帧向未来线性外推
/// （播放中每帧推进，暂停停在流位置）；排版与逐字 x 区间按行文本缓存，
/// 行不变不重排 —— 每帧开销仅为一次宽度裁剪更新。
///
/// 第十五批需求：行文本超宽时整体横向滚动与播放进度同步 —— 滚动偏移
/// 按「已唱像素宽度 / 整行宽度」映射（评估点 = 当前进度 +1s，即提前
/// 1s 滚动），阅读窗口随演唱位置向右推进，已唱区域始终可见。
class _KaraokeText extends ConsumerStatefulWidget {
  const _KaraokeText({required this.line, required this.width, this.lineEnd});

  final YrcLine line;

  /// 可视宽度（超宽部分随进度横向滚动露出）
  final double width;

  /// 行尾钳制时刻（第十六批修复）：下一行起始与音频时长的较小值。
  /// 末词时间戳常越过行尾（英文歌实证），真实播放位置永远到不了词尾
  /// —— 用它钳制词进度，行唱完时擦除必定走满。
  final Duration? lineEnd;

  @override
  ConsumerState<_KaraokeText> createState() => _KaraokeTextState();
}

class _KaraokeTextState extends ConsumerState<_KaraokeText>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  /// 最近一次流位置与其到达时刻（Ticker 外推基准）
  Duration _streamPos = Duration.zero;
  DateTime _streamAt = DateTime.now();

  // 排版缓存（行文本不变时复用，避免每帧重排）
  TextPainter? _painter;
  List<Rect>? _boxes;
  String? _layoutKey;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((Duration _) {
      if (mounted) setState(() {});
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _painter?.dispose();
    _painter = null;
    super.dispose();
  }

  void _ensureLayout(TextStyle style) {
    final String key =
        '${widget.line.text}'
        '|${style.fontSize}|${style.fontWeight?.value ?? 0}';
    if (_layoutKey == key && _painter != null) return;
    _layoutKey = key;
    _painter?.dispose();
    final TextPainter tp = TextPainter(
      text: TextSpan(text: widget.line.text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: double.infinity);
    // 每个 word 在整行中的 x 区间（与 words 顺序一一对应）。
    // 第十六批修复：英文单词的字形 run 可能被 shaper 拆成多段
    //（连字/kerning），旧实现只取 hb.first —— 词框右缘截在中途，
    // 已唱宽度永远到不了词尾。改用全部段落的并集（见 unionTextBoxes）。
    final List<Rect> boxes = <Rect>[];
    int offset = 0;
    for (final YrcWord w in widget.line.words) {
      final int end = math.min(offset + w.text.length, widget.line.text.length);
      final List<TextBox> hb = offset < end
          ? tp.getBoxesForSelection(
              TextSelection(baseOffset: offset, extentOffset: end),
            )
          : const <TextBox>[];
      final Rect? u = unionTextBoxes(hb);
      boxes.add(u ?? Rect.zero);
      offset = end;
    }
    _painter = tp;
    _boxes = boxes;
  }

  /// 已唱像素宽度（当前字内按时间进度线性展开）。
  /// 第十六批：词尾按 [widget.lineEnd] 钳制（末词时间戳越过行尾时，
  /// 行唱完时擦除必定走满）。
  double _sungWidth(Duration pos) {
    final List<Rect>? boxes = _boxes;
    if (boxes == null) return 0;
    double width = 0;
    final List<YrcWord> words = widget.line.words;
    for (int i = 0; i < words.length; i++) {
      final YrcWord w = words[i];
      final Rect box = boxes[i];
      if (box == Rect.zero) continue; // 空格等无字形区间
      if (pos >= w.end) {
        width = box.right;
      } else if (pos > w.start) {
        return box.left +
            (box.right - box.left) * yrcWordProgress(w, pos, widget.lineEnd);
      } else {
        break;
      }
    }
    return width;
  }

  @override
  Widget build(BuildContext context) {
    // 流位置更新（200ms 粒度）：listen 只更新外推基准，不触发重建；
    // 重绘由 Ticker 驱动（播放中每帧推进）
    ref.listen<AsyncValue<Duration>>(positionProvider, (
      AsyncValue<Duration>? _,
      AsyncValue<Duration> v,
    ) {
      final Duration? p = v.value;
      if (p != null) {
        _streamPos = p;
        _streamAt = DateTime.now();
      }
    });
    final bool playing = ref.watch(
      playerProvider.select((PlayerState s) => s.playing),
    );
    // 暂停时停表（省电），恢复播放时重启
    if (playing && !_ticker.isActive) _ticker.start();
    if (!playing && _ticker.isActive) _ticker.stop();

    // 需求：逐字歌词颜色设置同步至封面页 —— 已唱/未唱色不再硬编码白系，
    // 直接取播放页自定义的 yrcPlayed/yrcUnplayed（与歌词页逐字一致）
    final NpPlayerSettings npCfg = ref.watch(npSettingsProvider);
    final TextStyle style = TextStyle(
      color: npCfg.yrcPlayed,
      fontSize: 22,
      height: 1.22,
      fontWeight: FontWeight.w900,
    );
    _ensureLayout(style);

    final Duration pos = playing
        ? _streamPos + DateTime.now().difference(_streamAt)
        : _streamPos;

    // 需求（第三十四批）彻底修复「歌词过长溢出滚动时逐字擦除动画不完整
    // 播放至最后一个字的末尾」：旧实现按 +1s 前瞻映射滚动，窗口恒领先
    // 擦除边缘约 1 秒墨迹，长行的擦除过程大部分落在窗口外（观感即擦除
    // 没播完）。现改为**擦除边缘锚定**（算法纯函数化在
    // core/utils/karaoke_scroll.dart，附单测）：擦除边缘恒定落在窗口内
    // 42% 锚点处，每个字的擦除过程全程可见，末字墨迹完整入窗。
    final double textWidth = _painter?.width ?? 0;
    final int? durMs = ref.watch(durationProvider).value?.inMilliseconds;
    // 第十六批：词尾钳制用行尾（下一行起始与音频时长较小值）；
    // 全部词唱完后 0.8s 内把窗口从锚定位平滑推满，末字墨迹完整入窗。
    final Duration? lineEnd = (widget.lineEnd?.inMilliseconds ?? 0) > 0
        ? widget.lineEnd
        : null;
    final Duration? allSungAt = yrcAllSungAt(widget.line.words, lineEnd);
    final bool allSung = allSungAt != null && pos >= allSungAt;
    // 第三十八批：音频末尾兜底余量 60ms → 250ms —— position 流 200ms
    // 粒度，完成瞬间最后一条流位置常停在 durMs-200 一档，旧 60ms 余量
    // 兜底永远差一帧不触发，末字残留一丝未唱色（自动切歌前无机会修正）。
    final bool audioEnd =
        durMs != null && durMs > 0 && pos.inMilliseconds >= durMs - 250;

    // 需求修复（逐字歌词过长时擦除动画不播到最后一个字的末尾）：
    // 已唱宽度同样需要「音频末尾兜底」—— 末词时间戳常超出实际音频，
    // 真实播放位置永远到不了 w.end，最后一字永远差一截擦不满；
    // 需求（第三十八批）终极保障：**行内全部词唱完（allSung）即强制擦满**
    // 不再等音频末尾 —— 末词钳制行尾与下一行起始重合时，擦满帧与切行帧
    // 同帧竞速，交叉淡出的边界帧会让末字残留未唱色，观感即「未能完整
    // 擦除至最后一个字母末尾」；+2px 覆盖 w900 字形右伸墨迹。
    double sungWidth = _sungWidth(pos);
    if (allSung || audioEnd) {
      double singable = 0;
      final List<Rect>? boxes = _boxes;
      if (boxes != null) {
        for (final Rect b in boxes) {
          if (b.right > singable) singable = b.right;
        }
      }
      if (singable <= 0) singable = _painter?.width ?? 0;
      sungWidth = singable + 2;
    }

    final double anchorScrollX = karaokeOverflowScrollX(
      sungEdge: sungWidth,
      textWidth: textWidth,
      viewportWidth: widget.width,
      atAudioEnd: audioEnd,
    );
    final double scrollX = karaokePostSingSettle(
      anchorScrollX: anchorScrollX,
      maxScrollX:
          math.max(0.0, textWidth - widget.width) + kKaraokeTailRevealPad,
      allSung: allSung,
      position: pos,
      allSungAt: allSungAt,
    );

    return ClipRect(
      // OverflowBox 在外层解除宽度约束：双层文本按整行固有宽度排版，
      // Transform 左移露出超宽部分，最外层 ClipRect 裁剪到可视宽度
      //（旧实现 Text 被约束在可视宽度内自行截断，平移无法露出右侧内容）
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        minWidth: 0,
        maxWidth: double.infinity,
        child: Transform.translate(
          offset: Offset(-scrollX, 0),
          child: Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: <Widget>[
              // 未唱层：未唱色取设置（默认白 40%）
              Text(
                widget.line.text,
                maxLines: 1,
                softWrap: false,
                style: style.copyWith(color: npCfg.yrcUnplayed),
              ),
              // 已唱层：白色，按已唱像素宽度揭示
              ClipRect(
                clipper: _WidthClipper(width: sungWidth),
                child: Text(
                  widget.line.text,
                  maxLines: 1,
                  softWrap: false,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 封面页歌词主行的进度同步横向滚动（第十五批需求，逐行歌词 / 无逐字
/// 数据的行回退此组件）：
///
///  - 行文本不超宽 → 静止显示（与旧行为一致，无跑马灯空转）；
///  - 超宽 → 滚动偏移 = 溢出宽度 × 行内进度；行内进度按播放进度
///    线性映射（评估点 = 当前进度 +1s，即「滚动契机提前 1s」），
///    阅读窗口随演唱推进向右移动，与逐字模式的滚动观感一致；
///  - Ticker 驱动平滑滚动（暂停停表），替代旧的匀速跑马灯
///   （MarqueeText 速度与播放进度无关，用户反馈「未根据播放进度
///    同步向右滚动」）。
class _SyncScrollText extends ConsumerStatefulWidget {
  const _SyncScrollText({
    required this.text,
    required this.width,
    required this.lineStart,
    required this.lineEnd,
  });

  final String text;
  final double width;
  final Duration lineStart;
  final Duration lineEnd;

  @override
  ConsumerState<_SyncScrollText> createState() => _SyncScrollTextState();
}

class _SyncScrollTextState extends ConsumerState<_SyncScrollText>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _streamPos = Duration.zero;
  DateTime _streamAt = DateTime.now();

  TextPainter? _painter;
  String? _layoutKey;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((Duration _) {
      if (mounted) setState(() {});
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _painter?.dispose();
    _painter = null;
    super.dispose();
  }

  void _ensureLayout(TextStyle style) {
    final String key =
        '${widget.text}'
        '|${style.fontSize}|${style.fontWeight?.value ?? 0}';
    if (_layoutKey == key && _painter != null) return;
    _layoutKey = key;
    _painter?.dispose();
    _painter = TextPainter(
      text: TextSpan(text: widget.text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: double.infinity);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Duration>>(positionProvider, (
      AsyncValue<Duration>? _,
      AsyncValue<Duration> v,
    ) {
      final Duration? p = v.value;
      if (p != null) {
        _streamPos = p;
        _streamAt = DateTime.now();
      }
    });
    final bool playing = ref.watch(
      playerProvider.select((PlayerState s) => s.playing),
    );
    if (playing && !_ticker.isActive) _ticker.start();
    if (!playing && _ticker.isActive) _ticker.stop();

    // 需求：逐字歌词颜色设置同步至封面页（逐行回退行同色系）
    final NpPlayerSettings npCfg = ref.watch(npSettingsProvider);
    final TextStyle style = TextStyle(
      color: npCfg.yrcPlayed,
      fontSize: 22,
      height: 1.22,
      fontWeight: FontWeight.w900,
    );
    _ensureLayout(style);

    final Duration pos = playing
        ? _streamPos + DateTime.now().difference(_streamAt)
        : _streamPos;

    final double textWidth = _painter?.width ?? 0;
    final double overflow = math.max(0.0, textWidth - widget.width);
    double scrollX = 0;
    if (overflow > 0) {
      // 需求修复（末尾文字仍被遮挡的根本原因）：行间奏 —— 旧实现按
      // 「本行开始 → 下一行开始」整段时长映射滚动，下一行若在几秒甚至
      // 十几秒后才起，行早已唱完而滚动分数还在缓慢爬升，末尾文字长
      // 时间留在可视区外。现引入「实际演唱时长近似」：按字数估
      // （≈5 字/秒 + 0.8s 呼吸），与整行时长取小 —— 唱完前后即满滚。
      final int spanRaw =
          widget.lineEnd.inMilliseconds - widget.lineStart.inMilliseconds;
      final int singSpan = (widget.text.length / 5 * 1000).round() + 800;
      final int span = spanRaw > 0 ? math.min(spanRaw, singSpan) : 0;
      // 滚动进度评估点 = 当前进度 +1s（需求：提前 1s 滚动）
      final Duration ahead = pos + const Duration(seconds: 1);
      final double frac = span > 0
          ? ((ahead.inMilliseconds - widget.lineStart.inMilliseconds) / span)
                .clamp(0.0, 1.0)
          : 0.0;
      // 需求修复：满滚动多留 8px 露出余量，末字不再贴边被裁
      //（行尾时间已在 _resolve 截断到音频时长内，分数可走满）
      scrollX = (overflow + _kLyricsTailRevealPad) * frac;
    }

    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        minWidth: 0,
        maxWidth: double.infinity,
        child: Transform.translate(
          offset: Offset(-scrollX, 0),
          child: Text(widget.text, maxLines: 1, softWrap: false, style: style),
        ),
      ),
    );
  }
}

/// 卡拉OK已唱部分揭示裁剪（按宽度）
class _WidthClipper extends CustomClipper<Rect> {
  const _WidthClipper({required this.width});

  final double width;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(_WidthClipper oldClipper) => oldClipper.width != width;
}

// ---------------------------------------------------------------- 进度

class _ProgressSection extends ConsumerWidget {
  const _ProgressSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 需求：进度区与上下区块拉开呼吸距离；
    // 本批需求「继续上移进度条与上方信息」：纵向留白 6 → 2
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: PlayerProgressBar(
        // 仿网易云：进度行中央为音质标签（可点击弹音质选择）
        centerLabel: const _QualityButton(),
      ),
    );
  }
}

/// 音质标签按钮：点击弹出音质选择，切换后全队列重解析并保留进度续播。
/// 第十三批需求：只显示音质名（标准/较高/极高/无损，去掉「音质」后缀），
/// 短文案也进一步降低进度行中央标签的宽度变化感。
class _QualityButton extends ConsumerWidget {
  const _QualityButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AudioQuality quality = ref.watch(audioQualityProvider);

    // 需求（第十六批）：切换为 FLAC 以上时显示对应档位图标徽标，
    // 杜比档显示杜比双 D 标志（自绘），低阶档保留短名。
    final Widget content = switch (quality) {
      AudioQuality.lossless => const _QualityGlyphBadge(
        text: 'FLAC',
        italic: true,
        letterSpacing: 1.2,
      ),
      AudioQuality.hires => const _QualityGlyphBadge(
        text: 'Hi-Res',
        italic: true,
        color: Color(0xFFC9A253),
        letterSpacing: 0.6,
      ),
      AudioQuality.dolby => const _DolbyGlyphBadge(),
      AudioQuality.jyeffect => const _QualityGlyphBadge(text: '臻音'),
      AudioQuality.vivid => const _QualityGlyphBadge(text: '全景声'),
      AudioQuality.jymaster => const _QualityGlyphBadge(
        text: '母带',
        color: Color(0xFFC9A253),
      ),
      AudioQuality.sky => const _QualityGlyphBadge(text: '环绕声'),
      _ => Text(
        quality.shortLabel,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.55),
          fontSize: 11.5,
        ),
      ),
    };

    return Transform.translate(
      // 需求（第十六批）：音质切换按键向下移动 2px
      offset: const Offset(0, 2),
      child: GestureDetector(
        onTap: () => showQualitySheet(context, quality),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: content,
        ),
      ),
    );
  }
}

/// 高阶音质徽标（FLAC/Hi-Res/臻音/母带/环绕声）：统一 10.5px 徽标字
class _QualityGlyphBadge extends StatelessWidget {
  const _QualityGlyphBadge({
    required this.text,
    this.italic = false,
    this.color,
    this.letterSpacing = 0.3,
  });

  final String text;
  final bool italic;
  final Color? color;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: color ?? Colors.white.withValues(alpha: 0.85),
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        letterSpacing: letterSpacing,
        height: 1.1,
      ),
    );
  }
}

/// 杜比双 D 标志（自绘）：左镜像 D + 右正 D，各含同心半圆孔洞
class _DolbyGlyphBadge extends StatelessWidget {
  const _DolbyGlyphBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 13,
      child: CustomPaint(painter: _DolbyMarkPainter()),
    );
  }
}

class _DolbyMarkPainter extends CustomPainter {
  const _DolbyMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    final double cy = size.height / 2;
    final double glyphH = size.height;
    final double glyphW = size.width * 0.42;

    for (final (double cx, bool mirror) in <(double, bool)>[
      (size.width * 0.26, true),
      (size.width * 0.74, false),
    ]) {
      final Rect outerRect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: glyphW,
        height: glyphH,
      );
      final Rect innerRect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: glyphW * 0.52,
        height: glyphH * 0.5,
      );
      final Radius big = Radius.circular(glyphH / 2);
      final Radius small = Radius.circular(glyphH * 0.25);
      final RRect outer = mirror
          ? RRect.fromRectAndCorners(outerRect, topLeft: big, bottomLeft: big)
          : RRect.fromRectAndCorners(
              outerRect,
              topRight: big,
              bottomRight: big,
            );
      final RRect inner = mirror
          ? RRect.fromRectAndCorners(
              innerRect,
              topLeft: small,
              bottomLeft: small,
            )
          : RRect.fromRectAndCorners(
              innerRect,
              topRight: small,
              bottomRight: small,
            );
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRRect(outer),
          Path()..addRRect(inner),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DolbyMarkPainter oldDelegate) => false;
}

// ---------------------------------------------------------------- 控制栏

class _ControlBar extends ConsumerWidget {
  const _ControlBar();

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

    return Padding(
      // 第十五批需求：进度条及以上的控件再上移 5px，播放/暂停键区域
      // 下移 3px —— 底部锚定的浮层中，控制键与进度条的间距 +8px
      //（进度条相对控制键上移 5，控制键相对底部音量条下移 3 由音量条
      // 顶部间距承担，见 _VolumeStrip）
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
      // 需求（第三十六批）：控制键 Apple Music 裸键化 —— 透明底白图标，
      // 无玻璃层（_PlayerIconButton 统一形态）。
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          const _RepeatButton(),
          _PlayerIconButton(
            tooltip: '上一首',
            onTap: () => ref.read(playerProvider.notifier).previous(),
            child: const Icon(
              Icons.skip_previous_rounded,
              size: 34,
              color: Colors.white,
            ),
          ),
          // 播放/暂停：更大的裸图形键（74dp，中心图形保留第三十三批放大版）
          _RingPlayButton(
            playing: playing,
            busy: busy,
            onTap: () => ref.read(playerProvider.notifier).playPause(),
          ),
          _PlayerIconButton(
            tooltip: '下一首',
            onTap: () => ref.read(playerProvider.notifier).next(),
            child: const Icon(
              Icons.skip_next_rounded,
              size: 34,
              color: Colors.white,
            ),
          ),
          _PlayerIconButton(
            tooltip: '播放列表',
            onTap: () => showQueueSheet(context),
            child: const Icon(
              Icons.queue_music_rounded,
              size: 23,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// 播放/暂停中心键（需求：去除外围圆环，只保留中心按键并放大）：
/// 旧实现为 66px 容器内双环描边（外环 2px + 内环半透明 1px）+ 中心图形；
/// 现改为纯图形键 74px，三角/双竖条占容器比例加大，无任何描边圆环。
class _RingPlayButton extends StatelessWidget {
  const _RingPlayButton({
    required this.playing,
    required this.busy,
    required this.onTap,
  });

  final bool playing;
  final bool busy;
  final VoidCallback onTap;

  static const double _size = 74;

  @override
  Widget build(BuildContext context) {
    final Widget content = SizedBox(
      width: _size,
      height: _size,
      child: Center(
        child: busy
            ? const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (Widget child, Animation<double> anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: CustomPaint(
                  key: ValueKey<bool>(playing),
                  size: const Size(_size, _size),
                  painter: _RingPlayPainter(playing: playing),
                ),
              ),
      ),
    );
    // 需求（第三十六批）：播放/暂停键去玻璃化 —— Apple Music 裸图形键。
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: content,
    );
  }
}

class _RingPlayPainter extends CustomPainter {
  const _RingPlayPainter({required this.playing});

  final bool playing;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);

    // 中心图形（无圆环）：三角 / 双竖条，占容器比例放大
    final Paint fg = Paint()..color = Colors.white;
    if (playing) {
      final double barW = size.width * 0.10;
      final double barH = size.height * 0.46;
      final double gap = size.width * 0.072;
      final RRect left = RRect.fromRectAndRadius(
        Rect.fromLTWH(c.dx - gap / 2 - barW, c.dy - barH / 2, barW, barH),
        Radius.circular(barW / 2),
      );
      final RRect right = RRect.fromRectAndRadius(
        Rect.fromLTWH(c.dx + gap / 2, c.dy - barH / 2, barW, barH),
        Radius.circular(barW / 2),
      );
      canvas.drawRRect(left, fg);
      canvas.drawRRect(right, fg);
    } else {
      final double w = size.width * 0.34;
      final Path tri = Path()
        ..moveTo(c.dx - w / 2 + 2.2, c.dy - w * 0.62)
        ..lineTo(c.dx + w / 2 + 2.2, c.dy)
        ..lineTo(c.dx - w / 2 + 2.2, c.dy + w * 0.62)
        ..close();
      canvas.drawPath(tri, fg);
    }
  }

  @override
  bool shouldRepaint(_RingPlayPainter oldDelegate) =>
      oldDelegate.playing != playing;
}

class _RepeatButton extends ConsumerWidget {
  const _RepeatButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RepeatMode mode = ref.watch(
      playerProvider.select((PlayerState s) => s.repeat),
    );

    final (IconData icon, Color color, String tip) = switch (mode) {
      RepeatMode.off => (
        Icons.loop_rounded,
        Colors.white.withValues(alpha: 0.85),
        '列表循环',
      ),
      RepeatMode.all => (Icons.repeat_rounded, AppConstants.brandColor, '顺序循环'),
      RepeatMode.one => (
        Icons.repeat_one_rounded,
        AppConstants.brandColor,
        '单曲循环',
      ),
    };

    // 需求（第三十六批）：循环模式键同为 Apple Music 裸键（_PlayerIconButton）
    return _PlayerIconButton(
      tooltip: tip,
      onTap: () => ref.read(playerProvider.notifier).cycleRepeat(),
      child: Icon(icon, size: 23, color: color),
    );
  }
}

// ---------------------------------------------------------------- 音量条

/// Apple Music 音量行（第三十六批需求：底部功能区整条移除，只显示音量条）：
///  - 左侧静音/取消静音切换键；
///  - 右侧音量拖动条（双层圆角条，拖动时平滑变粗，与进度条手感一致）；
///  - 水平边距与控制键区一致，保持 Apple Music 播放页底部单音量条观感。
class _VolumeStrip extends StatelessWidget {
  const _VolumeStrip();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      // 第十五批需求延续：底部区域整体下移（顶部间距加大使控制键净下移
      // 3px），左右 18 边距给音量条更宽的 Apple Music 拖动行程
      padding: EdgeInsets.fromLTRB(18, 13, 18, 14),
      child: SizedBox(height: 34, child: Center(child: _VolumeStripButton())),
    );
  }
}

/// 音量条底部按键（需求：与进度条样式一致的自绘圆角条）：
///  - 静音图标 + 音量条（双层圆角条：底条白 25%，已调白 90%，同高度）；
///  - 拖动时条平滑变粗（与 PlayerProgressBar 手感一致）；
///  - 左侧静音/取消静音切换键。
class _VolumeStripButton extends ConsumerStatefulWidget {
  const _VolumeStripButton();

  @override
  ConsumerState<_VolumeStripButton> createState() => _VolumeStripButtonState();
}

class _VolumeStripButtonState extends ConsumerState<_VolumeStripButton> {
  double _volume = 1.0;
  bool _dragging = false;
  double? _restoreVolume;

  static const double _kRestHeight = 4;
  static const double _kDragHeight = 8;

  @override
  void initState() {
    super.initState();
    _volume = ref.read(audioHandlerProvider).player.volume;
  }

  void _apply(double v) {
    setState(() => _volume = v.clamp(0.0, 1.0));
    ref.read(audioHandlerProvider).player.setVolume(_volume);
  }

  void _toggleMute() {
    if (_volume > 0) {
      _restoreVolume = _volume;
      _apply(0);
    } else {
      _apply(_restoreVolume ?? 1.0);
    }
  }

  IconData get _icon => _volume <= 0
      ? Icons.volume_off_rounded
      : _volume < 0.5
      ? Icons.volume_down_rounded
      : Icons.volume_up_rounded;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        GestureDetector(
          onTap: _toggleMute,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              _icon,
              size: 22,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ),
        const SizedBox(width: 2),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) =>
                _applyFromBox(context, d.globalPosition.dx),
            onHorizontalDragStart: (DragStartDetails d) {
              setState(() => _dragging = true);
              _applyFromBox(context, d.globalPosition.dx);
            },
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _applyFromBox(context, d.globalPosition.dx),
            onHorizontalDragEnd: (_) => setState(() => _dragging = false),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(
                end: _dragging ? _kDragHeight : _kRestHeight,
              ),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              builder: (BuildContext ctx, double h, _) {
                return SizedBox(
                  height: 26,
                  child: Center(
                    child: _VolumeBar(value: _volume, height: h),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _applyFromBox(BuildContext ctx, double globalDx) {
    final RenderBox? box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    // 排除左侧图标宽度（图标 22 + padding 12 + gap 2 ≈ 36）
    const double leading = 36;
    final double w = math.max(1.0, box.size.width - leading);
    final double v =
        ((globalDx - box.globalToLocal(Offset.zero).dx) - leading) / w;
    _apply(v);
  }
}

/// 音量条本体（双层圆角条，观感与 PlayerProgressBar 完全一致）
class _VolumeBar extends StatelessWidget {
  const _VolumeBar({required this.value, required this.height});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext ctx, BoxConstraints cons) {
        final double w = cons.maxWidth;
        final double filled = (w * value.clamp(0.0, 1.0));
        return SizedBox(
          width: w,
          height: height,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: <Widget>[
              // 总条（底）
              Container(
                width: w,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
              // 当前进度条（与总条同高同大，Apple Music 观感）
              Container(
                width: math.max(height, filled),
                height: height,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
