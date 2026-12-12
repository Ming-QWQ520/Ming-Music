/// 桌面端播放页 · 底部控制区（YesPlayMusic 布局）：
///
///  - 进度条行：PlayerProgressBar（共享组件，自带两端 m:ss 时间标签，
///    已播段高亮，可拖动 seek）横贯全宽；
///  - 控制行：**模式键与音量在两端，播放控制在中央** ——
///    左：随机 / 循环模式键；中：上一首 / 大播放键 / 下一首 / 播放列表；
///    右：音量图标（点击静音切换）+ 音量滑杆（直调播放内核 setVolume）。
///
/// 按钮统一 hover 变色（白色 8% 圆底），桌面鼠标交互友好。
library;

import 'package:flutter/gestures.dart' show PointerEnterEvent, PointerExitEvent;
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../providers/player_providers.dart';
import '../progress_bar.dart';
import '../queue_sheet.dart';

/// 音量分级图标（0 静音 / <0.5 低 / 其余高）
IconData volumeIconFor(double v) {
  if (v <= 0.001) return Icons.volume_off_rounded;
  if (v < 0.5) return Icons.volume_down_rounded;
  return Icons.volume_up_rounded;
}

/// 桌面端底部控制区（进度条行 + 控制行）
class DesktopBottomBar extends StatelessWidget {
  const DesktopBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 4, 48, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const PlayerProgressBar(),
          const SizedBox(height: 10),
          const _ControlsStack(),
        ],
      ),
    );
  }
}

/// 控制行：两端（模式键 / 音量）+ 中央（播放控制）。
/// Stack 中央子项绝对居中，窗口加宽时播放控制始终居于页面正中。
class _ControlsStack extends StatelessWidget {
  const _ControlsStack();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SizedBox(width: 4),
              const _ModeButtons(),
              const Spacer(),
              const _VolumeControl(),
              const SizedBox(width: 4),
            ],
          ),
          const _TransportControls(),
        ],
      ),
    );
  }
}

/// 悬停变色的圆形图标键（桌面鼠标交互：hover 白 8% 圆底 + click 光标）
class DesktopHoverIconButton extends StatefulWidget {
  const DesktopHoverIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconSize = 20,
    this.boxSize = 40,
    this.color,
    this.enabled = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final double iconSize;
  final double boxSize;
  final Color? color;
  final bool enabled;

  @override
  State<DesktopHoverIconButton> createState() => _DesktopHoverIconButtonState();
}

class _DesktopHoverIconButtonState extends State<DesktopHoverIconButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final bool active = _hover && widget.enabled && widget.onTap != null;
    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 400),
      child: MouseRegion(
        cursor: widget.enabled && widget.onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        onEnter: (PointerEnterEvent e) => setState(() => _hover = true),
        onExit: (PointerExitEvent e) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: widget.boxSize,
            height: widget.boxSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.transparent,
            ),
            child: Center(
              child: Icon(
                widget.icon,
                size: widget.iconSize,
                color: widget.color ?? Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 左端：随机播放 + 循环模式键（沿用既有播放器逻辑）
class _ModeButtons extends ConsumerWidget {
  const _ModeButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DesktopHoverIconButton(
          icon: Icons.shuffle_rounded,
          iconSize: 20,
          tooltip: '随机播放',
          onTap: () => ref.read(playerProvider.notifier).toggleShuffle(),
          color: shuffle
              ? AppConstants.brandColor
              : Colors.white.withValues(alpha: 0.85),
        ),
        DesktopHoverIconButton(
          icon: icon,
          iconSize: 21,
          tooltip: tip,
          onTap: () => ref.read(playerProvider.notifier).cycleRepeat(),
          color: color,
        ),
      ],
    );
  }
}

/// 中央：上一首 / 大播放键 / 下一首 / 播放列表
class _TransportControls extends ConsumerWidget {
  const _TransportControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DesktopHoverIconButton(
          icon: Icons.skip_previous_rounded,
          iconSize: 30,
          boxSize: 44,
          tooltip: '上一首',
          onTap: () => ref.read(playerProvider.notifier).previous(),
          color: Colors.white,
        ),
        const SizedBox(width: 10),
        const _DesktopPlayButton(),
        const SizedBox(width: 10),
        DesktopHoverIconButton(
          icon: Icons.skip_next_rounded,
          iconSize: 30,
          boxSize: 44,
          tooltip: '下一首',
          onTap: () => ref.read(playerProvider.notifier).next(),
          color: Colors.white,
        ),
        const SizedBox(width: 12),
        DesktopHoverIconButton(
          icon: Icons.queue_music_rounded,
          iconSize: 22,
          boxSize: 44,
          tooltip: '播放列表',
          onTap: () => showQueueSheet(context),
        ),
      ],
    );
  }
}

/// 播放/暂停大圆键（白底黑图形，YesPlayMusic 同款，沿用既有样式）
class _DesktopPlayButton extends ConsumerWidget {
  const _DesktopPlayButton();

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

    return Tooltip(
      message: playing ? '暂停' : '播放',
      waitDuration: const Duration(milliseconds: 400),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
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
        ),
      ),
    );
  }
}

/// 右端：音量图标（点击静音/恢复）+ 音量滑杆（0-1 直调播放内核）
class _VolumeControl extends ConsumerStatefulWidget {
  const _VolumeControl();

  @override
  ConsumerState<_VolumeControl> createState() => _VolumeControlState();
}

class _VolumeControlState extends ConsumerState<_VolumeControl> {
  double _volume = 1.0;

  /// 静音前的音量（取消静音时恢复）
  double _lastNonZero = 1.0;

  void _setVolume(double v) {
    setState(() => _volume = v);
    if (v > 0.001) _lastNonZero = v;
    ref.read(audioHandlerProvider).player.setVolume(v);
  }

  void _toggleMute() {
    _setVolume(_volume > 0.001 ? 0.0 : _lastNonZero);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DesktopHoverIconButton(
          icon: volumeIconFor(_volume),
          iconSize: 20,
          tooltip: _volume > 0.001 ? '静音' : '取消静音',
          onTap: _toggleMute,
        ),
        const SizedBox(width: 2),
        SizedBox(
          width: 150,
          child: SliderTheme(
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
              onChanged: _setVolume,
            ),
          ),
        ),
      ],
    );
  }
}
