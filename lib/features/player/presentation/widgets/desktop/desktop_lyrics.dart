/// 桌面端播放页 · YesPlayMusic 式滚动歌词（非逐字擦除）：
///
///  - 全部行平铺滚动：当前行最大最亮（22px w800 实白），其余行 16px
///    白 55% 基线（随行距当前行的距离渐隐更淡）；
///  - 当前行垂直居中吸附：切行时平滑滚动（340ms easeOutCubic），
///    进入页面首次定位 jumpTo 直显（与既有逐字歌词行为一致）；
///  - 行点击 seek 到该行起始时间，并立即恢复自动跟随；
///  - 用户拖动歌词 → 暂停自动跟随，4 秒无操作后恢复（对齐桌面习惯）；
///  - 视口上下边缘 ShaderMask 渐隐（YesPlayMusic 同款遮罩）；
///  - 翻译/音译副行：沿用全局设置（显示翻译时展示，翻译优先、
///    无翻译用音译拼音），置于主行下方；
///  - 槽高恒定：所有主行统一按「当前行字号」排版、非当前行仅缩放
///    绘制（Transform.scale，不改变布局）—— 切行时列表不跳动。
///
/// 数据源与既有逐字歌词视图共用同一 provider（currentLyricsProvider /
/// positionProvider / playerProvider.seek），仅替换渲染样式。
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/utils/lyrics.dart';
import '../../../../../core/utils/yrc_lyrics.dart';
import '../../../domain/np_settings.dart';
import '../../../providers/lyrics_providers.dart';
import '../../../providers/np_settings_providers.dart';
import '../../../providers/player_providers.dart';

/// 当前行字号（YesPlayMusic 播放页歌词当前行规格）
const double kDesktopLyricActiveSize = 22;

/// 非当前行字号（YesPlayMusic 次级行规格）
const double kDesktopLyricNormalSize = 16;

/// 翻译/音译副行字号
const double kDesktopLyricSubSize = 13;

/// 行距当前行的距离 → 透明度基线（0 = 当前行实白）：
/// 邻行 0.55，随距离单调递减、远行趋于 0.24。
double desktopLyricAlpha(int distance) {
  if (distance <= 0) return 1.0;
  return switch (distance) {
    1 => 0.55,
    2 => 0.42,
    3 => 0.32,
    _ => 0.24,
  };
}

/// 行间隔（槽间距）
const double _kGap = 10;

/// 行内水平留白
const double _kHPad = 8;

/// 主行与副行间距
const double _kSubGap = 3;

/// 自动跟随恢复延时（用户停止拖动歌词后）
const Duration _kFollowResumeDelay = Duration(seconds: 4);

/// 行模型（逐字 / 逐行统一）：文本 + 副行 + seek 时间 + 元数据标记
typedef _LyricRowData = ({
  String text,
  String? sub,
  Duration time,
  bool metadata,
});

/// 桌面端滚动歌词视图（YesPlayMusic 风格）
class DesktopYpmLyrics extends ConsumerStatefulWidget {
  const DesktopYpmLyrics({super.key});

  @override
  ConsumerState<DesktopYpmLyrics> createState() => _DesktopYpmLyricsState();
}

class _DesktopYpmLyricsState extends ConsumerState<DesktopYpmLyrics> {
  final ScrollController _scroll = ScrollController();
  Timer? _resumeTimer;

  /// 是否自动跟随当前行（用户拖动歌词时暂停，延时后恢复）
  bool _following = true;

  /// 首次定位已完成（首次 jumpTo 直显，之后 animateTo 平滑滚动）
  bool _initialJumpDone = false;

  /// 上一次跟随的目标行
  int _lastActive = -2;

  /// 行高缓存（槽高与激活行无关，仅随歌词内容/翻译开关/宽度变化）
  Object? _heightsKey;
  List<double>? _heights;

  /// 上一次歌词对象标识（切歌复位首次定位）
  int? _lastLyricsId;

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _seek(Duration time) {
    ref.read(playerProvider.notifier).seek(time);
  }

  /// 用户拖动歌词 → 暂停自动跟随，延时后恢复
  void _pauseFollow() {
    _resumeTimer?.cancel();
    _following = false;
    _resumeTimer = Timer(_kFollowResumeDelay, () {
      _following = true;
    });
  }

  /// 点击歌词行 / 切歌 → 立即恢复自动跟随
  void _resumeFollow() {
    _resumeTimer?.cancel();
    _following = true;
  }

  /// 自动跟随：把当前行平滑滚到视口中部（当前行居中吸附）
  void _follow(int active, List<double> heights, double padTop) {
    if (!_following || active < 0 || active >= heights.length) return;
    if (active == _lastActive) return;
    if (!_scroll.hasClients) return;
    _lastActive = active;
    final double viewport = _scroll.position.viewportDimension;
    double top = padTop;
    for (int i = 0; i < active; i++) {
      top += heights[i];
    }
    final double target = (top + heights[active] / 2 - viewport / 2).clamp(
      0.0,
      math.max(0.0, _scroll.position.maxScrollExtent),
    );
    // 首次定位：jumpTo 直显当前行（切歌/进入页面）；之后平滑滚动
    if (!_initialJumpDone) {
      _scroll.jumpTo(target);
      _initialJumpDone = true;
      return;
    }
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  /// 行模型统一化：逐字（yrc）优先，逐行（lrc）回退。
  /// 翻译/音译副行仅在「显示翻译」设置开启时展示；元数据行（作词/
  /// 作曲）不挂副行。
  static List<_LyricRowData> _rowsOf(
    ParsedLyrics lyrics,
    bool showTranslation,
  ) {
    final List<_LyricRowData> rows = <_LyricRowData>[];
    if (lyrics.hasYrc) {
      for (final YrcLine line in lyrics.yrcLines) {
        final bool meta = line.isMetadata;
        rows.add((
          text: line.text,
          sub: (!meta && showTranslation)
              ? _nonEmpty(lyrics.subLineFor(line.start.inMilliseconds))
              : null,
          time: line.start,
          metadata: meta,
        ));
      }
      return rows;
    }
    for (final LyricLine line in lyrics.lrcLines) {
      rows.add((
        text: line.text,
        sub: showTranslation
            ? _nonEmpty(lyrics.subLineFor(line.time.inMilliseconds))
            : null,
        time: line.time,
        metadata: false,
      ));
    }
    return rows;
  }

  static String? _nonEmpty(String s) => s.isEmpty ? null : s;

  /// 文本高度预测量（与行组件同一套样式，保证滚动偏移精确）
  static double _measure(
    String text,
    TextStyle style,
    double width, {
    int? maxLines,
  }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
    )..layout(maxWidth: math.max(1.0, width));
    return tp.height;
  }

  /// 预测量所有行槽高：主行统一按「当前行字号」排版（切行不跳动），
  /// 元数据行按其固定小字号排版。
  List<double> _measureAll(List<_LyricRowData> rows, double width) {
    final TextStyle subStyle = const TextStyle(
      fontSize: kDesktopLyricSubSize,
      fontWeight: FontWeight.w600,
      height: 1.3,
    );
    final List<double> heights = <double>[];
    for (final _LyricRowData row in rows) {
      final TextStyle mainStyle = row.metadata
          ? const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.3,
            )
          : const TextStyle(
              fontSize: kDesktopLyricActiveSize,
              fontWeight: FontWeight.w800,
              height: 1.32,
            );
      double h = _measure(row.text, mainStyle, width) + _kGap;
      if (row.sub != null) {
        h += _measure(row.sub!, subStyle, width, maxLines: 2) + _kSubGap;
      }
      heights.add(h);
    }
    return heights;
  }

  @override
  Widget build(BuildContext context) {
    final ParsedLyrics lyrics = ref.watch(currentLyricsProvider);
    final NpPlayerSettings cfg = ref.watch(npSettingsProvider);

    // 切歌 → 复位首次定位并恢复自动跟随（下一定位 jumpTo 直显当前行）
    final int lyricsId = identityHashCode(lyrics);
    if (_lastLyricsId != lyricsId) {
      _lastLyricsId = lyricsId;
      _initialJumpDone = false;
      _lastActive = -2;
      _following = true;
    }

    if (lyrics.isEmpty) {
      return Center(
        child: Text(
          '暂无歌词',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.45),
            fontSize: 15,
          ),
        ),
      );
    }

    final Duration position =
        ref.watch(positionProvider).value ?? Duration.zero;
    final int active = lyrics.hasYrc
        ? activeYrcIndex(lyrics.yrcLines, position)
        : activeLyricIndex(lyrics.lrcLines, position);

    final Widget list = LayoutBuilder(
      builder: (BuildContext ctx, BoxConstraints cons) {
        final double width = cons.maxWidth;
        final double viewportH = cons.maxHeight;
        final double contentW = math.max(1.0, width - _kHPad * 2);
        final List<_LyricRowData> rows = _rowsOf(lyrics, cfg.showTranslation);

        // 行高缓存 key（歌词内容/翻译开关/排版宽度任一变化即重算）
        final Object key = Object.hash(
          lyricsId,
          cfg.showTranslation,
          contentW.toStringAsFixed(1),
        );
        if (_heights == null || _heightsKey != key) {
          _heightsKey = key;
          _heights = _measureAll(rows, contentW);
        }
        final List<double> heights = _heights!;

        // 首尾边缘填充：让第一行/最后一行也能滚动到视口中部居中
        final double padTop = (viewportH / 2 - heights.first / 2).clamp(
          0.0,
          double.infinity,
        );
        final double padBottom = (viewportH / 2 - heights.last / 2).clamp(
          0.0,
          double.infinity,
        );

        // 后帧自动跟随（等 ListView 完成本帧布局再计算滚动目标）
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _follow(active, heights, padTop);
        });

        return ListView.builder(
          controller: _scroll,
          padding: EdgeInsets.only(
            top: padTop,
            bottom: padBottom,
            left: _kHPad,
            right: _kHPad,
          ),
          itemCount: rows.length,
          itemBuilder: (BuildContext ctx, int index) {
            final _LyricRowData row = rows[index];
            // 距当前行的行数（无有效行时按首行基准统一压暗）
            final int distance = active < 0
                ? index + 1
                : (index - active).abs();
            return _LyricRow(
              row: row,
              distance: distance,
              active: index == active,
              onTap: () {
                _resumeFollow();
                _seek(row.time);
              },
            );
          },
        );
      },
    );

    // 用户拖动歌词 → 暂停自动跟随（延时后恢复；仅手势拖动算用户滚动，
    // 程序触发的 ScrollUpdate 无 dragDetails，不会误伤自动跟随）
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification n) {
        final bool dragged =
            (n is ScrollStartNotification && n.dragDetails != null) ||
            (n is ScrollUpdateNotification && n.dragDetails != null);
        if (dragged) _pauseFollow();
        return false;
      },
      child: ShaderMask(
        // YesPlayMusic 同款上下边缘渐隐：0-8% 渐入、86%-100% 渐出
        blendMode: BlendMode.dstIn,
        shaderCallback: (Rect bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: <double>[0.0, 0.08, 0.86, 1.0],
          colors: <Color>[
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
        ).createShader(bounds),
        child: list,
      ),
    );
  }
}

/// 歌词行：当前行放大高亮（实白），其余行缩小压暗（随距离渐隐）。
/// 布局槽高恒定（按当前行字号排版），非当前行仅缩放绘制。
class _LyricRow extends StatelessWidget {
  const _LyricRow({
    required this.row,
    required this.distance,
    required this.active,
    required this.onTap,
  });

  final _LyricRowData row;
  final int distance;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // 元数据行（作词/作曲）：固定小字号弱化展示，不参与放大动画
    if (row.metadata) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Padding(
            padding: const EdgeInsets.only(bottom: _kGap),
            child: Opacity(
              opacity: 0.42,
              child: Text(
                row.text,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final double shrink = kDesktopLyricNormalSize / kDesktopLyricActiveSize;
    return Padding(
      padding: const EdgeInsets.only(bottom: _kGap),
      child: TweenAnimationBuilder<double>(
        // k: 0 = 非当前行，1 = 当前行（字号缩放 + 亮度同步过渡 320ms）
        tween: Tween<double>(end: active ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        builder: (BuildContext ctx, double k, _) {
          final double baseA = desktopLyricAlpha(distance);
          final double alpha = baseA + (1.0 - baseA) * k;
          final double scale = shrink + (1.0 - shrink) * k;
          final List<Widget> children = <Widget>[
            Text(
              row.text,
              style: TextStyle(
                fontSize: kDesktopLyricActiveSize,
                fontWeight: FontWeight.w800,
                height: 1.32,
                color: Colors.white.withValues(alpha: alpha),
              ),
            ),
          ];
          final String? sub = row.sub;
          if (sub != null) {
            children.add(const SizedBox(height: _kSubGap));
            children.add(
              Text(
                sub,
                // 与槽高测量一致：副行最多 2 行（过长省略）
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: kDesktopLyricSubSize,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: Colors.white.withValues(alpha: alpha * 0.75),
                ),
              ),
            );
          }
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              // 仅缩放绘制不改布局：切行时槽高不变、列表不跳动
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: children,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
