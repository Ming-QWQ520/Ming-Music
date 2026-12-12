/// Windows/桌面端播放页（第三十六批需求：借鉴 YesPlayMusic
/// https://github.com/qier222/YesPlayMusic 的播放页 UI，在桌面端还原）：
///
///  - 背景：封面模糊全屏 + 暗色纱罩（随页面入场渐进，同手机端）；
///  - 顶栏：左侧收起键；
///  - 左列：**黑胶唱片** —— 封面圆形嵌在黑色盘面中心，播放中匀速旋转、
///    暂停即停（YesPlayMusic 同款动效）；
///  - 右列：歌名（大字号）→ 歌手 · 专辑行（可点击跳转）→ 操作行
///    （喜欢 / 下载 / 分享 / MV / 更多）→ 歌词（逐字，自动居中跟随）；
///  - 底部：进度条（含音质标签）+ 控制行（音量滑杆 | 循环 | 上一首 /
///    播放 / 下一首 | 播放列表）。
///
/// 仅桌面端（Windows/Linux/macOS）使用；移动端保持原播放页布局。
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/platform_actions.dart';
import '../../../../core/widgets/app_notify.dart';
import '../../../../core/widgets/cover_image.dart';
import '../../../../core/widgets/liquid_glass_container.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../library/data/download_service.dart';
import '../../../library/domain/track.dart';
import '../../../settings/providers/settings_providers.dart'
    show audioQualityProvider;
import '../../providers/player_providers.dart';
import 'karaoke_lyrics_view.dart';
import '../player_more_sheet.dart';
import 'progress_bar.dart';
import 'quality_sheet.dart';
import 'queue_sheet.dart';

/// 桌面端播放页主体（YesPlayMusic 布局）
class DesktopPlayerBody extends ConsumerWidget {
  const DesktopPlayerBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      // 背景由 full_player_page 外层 Stack 统一渲染（封面模糊+纱罩），
      // 本组件只负责 YesPlayMusic 布局，避免双层模糊浪费 GPU；
      // 第三十七批：播放页已去玻璃化（Apple Music 裸键形态），
      // 桌面页同样不包玻璃作用域
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _DesktopTopBar(track: track),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Row(
                  children: <Widget>[
                    // 左列：黑胶唱片
                    const Expanded(flex: 5, child: _VinylPane()),
                    const SizedBox(width: 48),
                    // 右列：歌名 / 歌手·专辑 / 操作 / 歌词
                    Expanded(flex: 6, child: _DesktopInfoPane()),
                  ],
                ),
              ),
            ),
            // 底部：进度条 + 控制行
            const _DesktopBottomBar(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 顶栏

class _DesktopTopBar extends ConsumerWidget {
  const _DesktopTopBar({required this.track});

  final Track? track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 56,
      child: Row(
        children: <Widget>[
          const SizedBox(width: 16),
          GlassIconButton(
            icon: Icons.keyboard_arrow_down_rounded,
            tooltip: '收起',
            iconSize: 26,
            onTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          ),
          const Spacer(),
          GlassIconButton(
            icon: Icons.ios_share_rounded,
            tooltip: '分享给好友',
            onTap: track == null
                ? null
                : () => showDesktopShare(context, track!),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  /// 桌面分享：系统分享/剪贴板（share_to_friend_sheet 依赖移动端布局，
  /// 桌面端直达系统分享链路）
  void showDesktopShare(BuildContext context, Track track) {
    final int id = track.neteaseId ?? 0;
    unawaited(
      PlatformActions.shareText(
        '${track.title} - ${track.artist}'
        '${id > 0 ? ' https://music.163.com/#/song?id=$id' : ''}',
      ),
    );
  }
}

// ---------------------------------------------------------------- 黑胶

/// 黑胶唱片（YesPlayMusic 同款）：黑色盘面 + 唱纹 + 中心封面圆，
/// 播放中匀速旋转（8s/圈），暂停即停（保留角度，不回跳）。
class _VinylPane extends ConsumerStatefulWidget {
  const _VinylPane();

  @override
  ConsumerState<_VinylPane> createState() => _VinylPaneState();
}

class _VinylPaneState extends ConsumerState<_VinylPane>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  double _angle = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    // 初始状态按当前播放态启动
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (ref.read(playerProvider).playing)) {
        _start();
      }
    });
  }

  void _start() {
    _lastTick = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  void _stop() {
    _ticker.stop();
    _lastTick = Duration.zero;
  }

  void _onTick(Duration elapsed) {
    final Duration delta = elapsed - _lastTick;
    _lastTick = elapsed;
    if (delta.inMicroseconds <= 0) return;
    setState(() {
      _angle += delta.inMicroseconds / 1e6 * (2 * math.pi / 8.0);
      // 限制角度增长避免浮点精度问题
      if (_angle > 2 * math.pi * 1024) _angle %= 2 * math.pi;
    });
  }

  @override
  void didUpdateWidget(_VinylPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool playing = ref.read(playerProvider).playing;
    if (playing && !_ticker.isActive) _start();
    if (!playing && _ticker.isActive) _stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );

    return Center(
      child: LayoutBuilder(
        builder: (BuildContext ctx, BoxConstraints cons) {
          final double side = (math.min(cons.maxWidth, cons.maxHeight) * 0.78)
              .clamp(240.0, 420.0);
          final double coverSide = side * 0.58;

          return Transform.rotate(
            angle: _angle,
            child: Container(
              width: side,
              height: side,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    const Color(0xFF2A2A2C),
                    const Color(0xFF161617),
                    const Color(0xFF0B0B0C),
                  ],
                  stops: const <double>[0.0, 0.55, 1.0],
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.55),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  // 唱纹（同心圆环）
                  CustomPaint(
                    size: Size.square(side),
                    painter: _VinylGroovePainter(),
                  ),
                  // 中心封面
                  ClipOval(
                    child: SizedBox(
                      width: coverSide,
                      height: coverSide,
                      child: CoverImage(
                        src: track?.cover,
                        size: coverSide,
                        radius: 0,
                        coverSize: CoverSize.large,
                        keepOldWhileLoading: true,
                      ),
                    ),
                  ),
                  // 主轴孔
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF101012),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 黑胶唱纹：多圈同心圆细线（白色低透明度，模拟盘面反光纹路）
class _VinylGroovePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.05);
    // 6 圈唱纹，从封面外缘到盘缘均布
    for (int i = 0; i < 6; i++) {
      final double rr = r * (0.62 + 0.055 * i);
      canvas.drawCircle(c, rr, p);
    }
    // 外缘一圈稍亮
    p.color = Colors.white.withValues(alpha: 0.09);
    canvas.drawCircle(c, r * 0.985, p);
  }

  @override
  bool shouldRepaint(covariant _VinylGroovePainter oldDelegate) => false;
}

// ---------------------------------------------------------------- 右列

class _DesktopInfoPane extends ConsumerWidget {
  const _DesktopInfoPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final int? artistId = track?.artistId;
    final String album = track?.album ?? '';

    if (track == null) {
      return const Center(
        child: Text(
          '未在播放',
          style: TextStyle(color: Colors.white60, fontSize: 16),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 8),
        // 歌名（YesPlayMusic：超大字号粗体）
        Text(
          track.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),
        // 歌手 · 专辑（可点击跳转）
        Row(
          children: <Widget>[
            Flexible(
              child: _DesktopLinkText(
                text: track.artist,
                onTap: artistId == null || artistId <= 0
                    ? null
                    : () => context.push(
                        '/artist/$artistId?name=${Uri.encodeComponent(track.artist)}',
                      ),
              ),
            ),
            if (album.isNotEmpty && album != '单曲') ...<Widget>[
              Text(
                ' · ',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 13.5,
                ),
              ),
              Flexible(
                child: _DesktopLinkText(
                  text: album,
                  onTap: () =>
                      context.push('/search?kw=${Uri.encodeComponent(album)}'),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        // 操作行：喜欢 / 下载 / MV / 更多
        _DesktopActionsRow(track: track),
        const SizedBox(height: 8),
        // 歌词（逐字 / 逐行自动跟随）
        const Expanded(child: KaraokeLyricsView()),
        const SizedBox(height: 6),
      ],
    );
  }
}

/// 歌手 / 专辑可点击文本（下划线风格，YesPlayMusic 的链接样式）
class _DesktopLinkText extends StatelessWidget {
  const _DesktopLinkText({required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color c = Colors.white.withValues(alpha: 0.62);
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: onTap == null ? c : AppConstants.brandColor,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// 操作行：喜欢 / 下载 / MV / 更多（YesPlayMusic 同款图标排布）
class _DesktopActionsRow extends ConsumerStatefulWidget {
  const _DesktopActionsRow({required this.track});

  final Track track;

  @override
  ConsumerState<_DesktopActionsRow> createState() => _DesktopActionsRowState();
}

class _DesktopActionsRowState extends ConsumerState<_DesktopActionsRow> {
  bool _downloading = false;

  @override
  Widget build(BuildContext context) {
    final Track track = widget.track;
    final int id = track.neteaseId ?? 0;
    final bool liked =
        id > 0 &&
        ref.watch(
          authProvider.select((AuthState s) => s.likedIds.contains(id)),
        );
    final bool hasMv = (track.mvId ?? 0) > 0;

    return Row(
      children: <Widget>[
        // 喜欢
        IconButton(
          tooltip: liked ? '取消喜欢' : '喜欢',
          onPressed: id <= 0
              ? null
              : () async {
                  final String? error = await ref
                      .read(authProvider.notifier)
                      .toggleLikeSong(id);
                  if (!mounted) return;
                  AppNotify.show(error ?? '已更新喜欢状态');
                },
          icon: Icon(
            liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 20,
            color: liked ? AppConstants.brandColor : Colors.white70,
          ),
        ),
        const SizedBox(width: 4),
        // 下载
        IconButton(
          tooltip: '下载',
          onPressed: _downloading
              ? null
              : () async {
                  setState(() => _downloading = true);
                  final DownloadResult r = await downloadTrack(ref, track);
                  if (!mounted) return;
                  setState(() => _downloading = false);
                  AppNotify.show(r.ok ? '已下载到 Music/MingMusic' : '下载失败');
                },
          icon: _downloading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(
                  Icons.download_rounded,
                  size: 20,
                  color: Colors.white70,
                ),
        ),
        const SizedBox(width: 4),
        // MV
        if (hasMv)
          IconButton(
            tooltip: '播放 MV',
            onPressed: () => context.push(
              '/mv/${track.mvId}?title=${Uri.encodeComponent(track.title)}',
            ),
            icon: const Icon(
              Icons.movie_outlined,
              size: 20,
              color: Colors.white70,
            ),
          ),
        const SizedBox(width: 4),
        // 更多（歌曲百科 / 相似漫游 / 音质等完整功能）
        IconButton(
          tooltip: '更多操作',
          onPressed: () => showPlayerMoreSheet(context),
          icon: const Icon(
            Icons.more_horiz_rounded,
            size: 20,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- 底部

class _DesktopBottomBar extends ConsumerWidget {
  const _DesktopBottomBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 4, 48, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const PlayerProgressBar(),
          const SizedBox(height: 10),
          const _DesktopControlsRow(),
        ],
      ),
    );
  }
}

/// 控制行（YesPlayMusic 布局）：音量滑杆 | 循环 | 上一首 / 播放 / 下一首 |
/// 播放列表
class _DesktopControlsRow extends ConsumerWidget {
  const _DesktopControlsRow();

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
    final bool shuffle = ref.watch(
      playerProvider.select((PlayerState s) => s.shuffle),
    );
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

    return Row(
      children: <Widget>[
        // 音量滑杆（YesPlayMusic 左下角）
        const SizedBox(width: 4),
        Icon(
          Icons.volume_down_rounded,
          size: 18,
          color: Colors.white.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 8),
        const Expanded(flex: 2, child: _DesktopVolumeSlider()),
        const Spacer(flex: 4),
        // 随机播放
        IconButton(
          tooltip: '随机播放',
          onPressed: () => ref.read(playerProvider.notifier).toggleShuffle(),
          icon: Icon(
            Icons.shuffle_rounded,
            size: 20,
            color: shuffle
                ? AppConstants.brandColor
                : Colors.white.withValues(alpha: 0.85),
          ),
        ),
        // 循环
        IconButton(
          tooltip: tip,
          onPressed: () => ref.read(playerProvider.notifier).cycleRepeat(),
          icon: Icon(icon, size: 21, color: color),
        ),
        const SizedBox(width: 10),
        // 上一首
        IconButton(
          tooltip: '上一首',
          onPressed: () => ref.read(playerProvider.notifier).previous(),
          icon: const Icon(
            Icons.skip_previous_rounded,
            size: 30,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 10),
        // 播放/暂停（白色圆键，YesPlayMusic 同款）
        _DesktopPlayButton(playing: playing, busy: busy),
        const SizedBox(width: 10),
        // 下一首
        IconButton(
          tooltip: '下一首',
          onPressed: () => ref.read(playerProvider.notifier).next(),
          icon: const Icon(
            Icons.skip_next_rounded,
            size: 30,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 10),
        // 音质快捷入口
        IconButton(
          tooltip: '音质',
          onPressed: () =>
              showQualitySheet(context, ref.read(audioQualityProvider)),
          icon: const Icon(
            Icons.high_quality_rounded,
            size: 20,
            color: Colors.white70,
          ),
        ),
        const SizedBox(width: 10),
        // 播放列表
        IconButton(
          tooltip: '播放列表',
          onPressed: () => showQueueSheet(context),
          icon: const Icon(
            Icons.queue_music_rounded,
            size: 22,
            color: Colors.white70,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// 播放/暂停圆键（白底黑图形，YesPlayMusic 同款）
class _DesktopPlayButton extends StatelessWidget {
  const _DesktopPlayButton({required this.playing, required this.busy});

  final bool playing;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext ctx, WidgetRef ref, _) {
        return GestureDetector(
          onTap: () => ref.read(playerProvider.notifier).playPause(),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.94),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.black87,
                      ),
                    )
                  : Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 30,
                      color: const Color(0xFF17171A),
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// 音量滑杆（桌面端：直调播放内核 setVolume，0-1）
class _DesktopVolumeSlider extends ConsumerStatefulWidget {
  const _DesktopVolumeSlider();

  @override
  ConsumerState<_DesktopVolumeSlider> createState() =>
      _DesktopVolumeSliderState();
}

class _DesktopVolumeSliderState extends ConsumerState<_DesktopVolumeSlider> {
  double _volume = 1.0;

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
        activeTrackColor: Colors.white.withValues(alpha: 0.85),
        inactiveTrackColor: Colors.white.withValues(alpha: 0.22),
        thumbColor: Colors.white,
      ),
      child: Slider(
        value: _volume,
        min: 0,
        max: 1,
        onChanged: (double v) {
          setState(() => _volume = v);
          ref.read(audioHandlerProvider).player.setVolume(v);
        },
      ),
    );
  }
}
