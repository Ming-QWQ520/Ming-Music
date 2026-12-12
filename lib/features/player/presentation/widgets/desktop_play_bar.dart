/// 桌面端主界面底部播放栏（第三十六批需求：播放栏增加椭圆显示，样式
/// 对齐用户提供的桌面播放器截图；第三十八批：排列顺序微调对齐
/// YesPlayMusic 主界面栏语义 —— 模式键靠拢在播放控制前、音量靠后）：
///
///  [收起/展开键(圆)] [封面+歌名+歌手+红心 胶囊] [进度胶囊(时间+拖动)]
///  [随机(圆)] [循环(圆)] [上一首/播放/下一首 胶囊组] [音量(圆)] [列表(圆)]
///
/// 所有功能段均为**椭圆/胶囊容器**（stadium 圆角），仅桌面端
///（Windows/Linux/macOS）使用；移动端保持经典 Mini 条。
library;

import 'dart:math' as math;

import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router.dart' show openFullPlayer;
import '../../../../core/widgets/cover_image.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../library/domain/track.dart';
import '../../providers/player_providers.dart';
import 'queue_sheet.dart';

class DesktopPlayBar extends ConsumerWidget {
  const DesktopPlayBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final bool hasQueue = ref.watch(hasQueueProvider);
    if (!hasQueue || track == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Row(
        children: <Widget>[
          // 展开播放页（圆键）
          _RoundBtn(
            tooltip: '展开播放页',
            onTap: () => openFullPlayer(context),
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 22,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(width: 10),
          // 歌曲信息胶囊：封面 + 歌名/歌手 + 红心
          Expanded(flex: 5, child: _InfoCapsule(track: track)),
          const SizedBox(width: 10),
          // 进度胶囊：已播时间 —— 进度条 —— 总时长
          Expanded(flex: 6, child: _ProgressCapsule(track: track)),
          const SizedBox(width: 10),
          // 随机播放（圆键，与循环模式键并排为模式键组）
          const _ShuffleRoundBtn(),
          const SizedBox(width: 10),
          // 循环模式（圆键）
          const _RepeatRoundBtn(),
          const SizedBox(width: 10),
          // 上一首 / 播放 / 下一首（胶囊组）
          _TransportCapsule(),
          const SizedBox(width: 10),
          // 音量（圆键弹滑杆浮层）
          const _VolumeRoundBtn(),
          const SizedBox(width: 10),
          // 播放列表（圆键）
          _RoundBtn(
            tooltip: '播放列表',
            onTap: () => showQueueSheet(context),
            child: Icon(
              Icons.queue_music_rounded,
              size: 20,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- 基础件

/// 圆形功能键（透明底，悬停浅色）
class _RoundBtn extends ConsumerWidget {
  const _RoundBtn({
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 400),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.07),
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

/// 歌曲信息胶囊：封面 + 歌名/歌手 + 红心（椭圆容器）
class _InfoCapsule extends ConsumerWidget {
  const _InfoCapsule({required this.track});

  final Track? track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track t = track!;
    final int id = t.neteaseId ?? 0;
    final bool liked =
        id > 0 &&
        ref.watch(
          authProvider.select((AuthState s) => s.likedIds.contains(id)),
        );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openFullPlayer(context),
      child: Container(
        height: 46,
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
        decoration: _capsule(context),
        child: Row(
          children: <Widget>[
            // 封面（圆形）
            ClipOval(
              child: SizedBox(
                width: 34,
                height: 34,
                child: CoverImage(src: t.cover, size: 34, radius: 0),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    t.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    t.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
            // 红心
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: id <= 0
                  ? null
                  : () async {
                      final String? error = await ref
                          .read(authProvider.notifier)
                          .toggleLikeSong(id);
                      if (error != null) return;
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  liked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 17,
                  color: liked
                      ? AppConstants.brandColor
                      : Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 进度胶囊：已播时间 + 可拖动细进度条 + 总时长（椭圆容器）
class _ProgressCapsule extends ConsumerStatefulWidget {
  const _ProgressCapsule({required this.track});

  final Track? track;

  @override
  ConsumerState<_ProgressCapsule> createState() => _ProgressCapsuleState();
}

class _ProgressCapsuleState extends ConsumerState<_ProgressCapsule> {
  double? _previewFraction;

  @override
  Widget build(BuildContext context) {
    final int posMs = ref.watch(positionProvider).value?.inMilliseconds ?? 0;
    final int durMs = ref.watch(durationProvider).value?.inMilliseconds ?? 0;
    final double frac = durMs > 0 ? (posMs / durMs).clamp(0.0, 1.0) : 0.0;
    final double shown = _previewFraction ?? frac;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // 拖动/点击进度条 seek
      onHorizontalDragStart: (DragStartDetails d) =>
          _previewAt(d.localPosition),
      onHorizontalDragUpdate: (DragUpdateDetails d) =>
          _previewAt(d.localPosition),
      onHorizontalDragEnd: (DragEndDetails d) => _commitSeek(durMs),
      onTapUp: (TapUpDetails d) {
        _previewAt(d.localPosition);
        _commitSeek(durMs);
      },
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: _capsule(context),
        child: Row(
          children: <Widget>[
            Text(
              _fmt(posMs),
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: SizedBox(
                    height: 4,
                    child: Stack(
                      children: <Widget>[
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: shown,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _fmt(durMs),
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.white.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _previewAt(Offset local) {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    // 拖动位置 → 整个胶囊内进度条区域映射（去除时间标签区域近似取全宽）
    final double w = box.size.width - 28 * 2 - 40 * 2;
    if (w <= 0) return;
    final double dx = (local.dx - 14 - 40).clamp(0.0, w);
    setState(() => _previewFraction = dx / w);
  }

  Future<void> _commitSeek(int durMs) async {
    final double? f = _previewFraction;
    setState(() => _previewFraction = null);
    if (f == null || durMs <= 0) return;
    await ref
        .read(playerProvider.notifier)
        .seek(Duration(milliseconds: (f * durMs).round()));
  }

  static String _fmt(int ms) {
    if (ms <= 0) return '0:00';
    return '${ms ~/ 60000}:${((ms ~/ 1000) % 60).toString().padLeft(2, '0')}';
  }
}

/// 上一首 / 播放 / 下一首 胶囊组
class _TransportCapsule extends ConsumerWidget {
  const _TransportCapsule();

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

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: _capsule(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            tooltip: '上一首',
            onPressed: () => ref.read(playerProvider.notifier).previous(),
            icon: Icon(
              Icons.skip_previous_rounded,
              size: 22,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => ref.read(playerProvider.notifier).playPause(),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.94),
              ),
              child: Center(
                child: busy
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: Colors.black87,
                        ),
                      )
                    : Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 20,
                        color: const Color(0xFF17171A),
                      ),
              ),
            ),
          ),
          IconButton(
            tooltip: '下一首',
            onPressed: () => ref.read(playerProvider.notifier).next(),
            icon: Icon(
              Icons.skip_next_rounded,
              size: 22,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

/// 随机播放圆键
class _ShuffleRoundBtn extends ConsumerWidget {
  const _ShuffleRoundBtn();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool shuffle = ref.watch(
      playerProvider.select((PlayerState s) => s.shuffle),
    );
    return _RoundBtn(
      tooltip: '随机播放',
      onTap: () => ref.read(playerProvider.notifier).toggleShuffle(),
      child: Icon(
        Icons.shuffle_rounded,
        size: 19,
        color: shuffle
            ? AppConstants.brandColor
            : Colors.white.withValues(alpha: 0.85),
      ),
    );
  }
}

/// 循环模式圆键
class _RepeatRoundBtn extends ConsumerWidget {
  const _RepeatRoundBtn();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RepeatMode mode = ref.watch(
      playerProvider.select((PlayerState s) => s.repeat),
    );
    final (IconData icon, Color color) = switch (mode) {
      RepeatMode.off => (
        Icons.loop_rounded,
        Colors.white.withValues(alpha: 0.85),
      ),
      RepeatMode.all => (Icons.repeat_rounded, AppConstants.brandColor),
      RepeatMode.one => (Icons.repeat_one_rounded, AppConstants.brandColor),
    };
    return _RoundBtn(
      tooltip: '循环模式',
      onTap: () => ref.read(playerProvider.notifier).cycleRepeat(),
      child: Icon(icon, size: 19, color: color),
    );
  }
}

/// 音量圆键（点击弹小型音量滑杆浮层）
class _VolumeRoundBtn extends ConsumerStatefulWidget {
  const _VolumeRoundBtn();

  @override
  ConsumerState<_VolumeRoundBtn> createState() => _VolumeRoundBtnState();
}

class _VolumeRoundBtnState extends ConsumerState<_VolumeRoundBtn> {
  OverlayEntry? _entry;
  double _volume = 1.0;

  void _toggleOverlay() {
    if (_entry != null) {
      _removeOverlay();
      return;
    }
    final RenderBox box = context.findRenderObject()! as RenderBox;
    final Offset pos = box.localToGlobal(Offset.zero);
    _entry = OverlayEntry(
      builder: (BuildContext ctx) => Stack(
        children: <Widget>[
          // 点击空白处关闭
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _removeOverlay,
            ),
          ),
          Positioned(
            left: math.max(12, pos.dx - 40),
            top: pos.dy - 62,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 120,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xE62A2A2C),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: SliderTheme(
                  data: SliderTheme.of(ctx).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 12,
                    ),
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
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_entry!);
  }

  void _removeOverlay() {
    _entry?.remove();
    _entry = null;
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _RoundBtn(
      tooltip: '音量',
      onTap: _toggleOverlay,
      child: Icon(
        Icons.volume_up_rounded,
        size: 19,
        color: Colors.white.withValues(alpha: 0.85),
      ),
    );
  }
}

/// 胶囊容器装饰（椭圆：圆角 = 半高）
BoxDecoration _capsule(BuildContext context) {
  return BoxDecoration(
    color: Colors.white.withValues(alpha: 0.075),
    borderRadius: BorderRadius.circular(23),
    border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
  );
}
