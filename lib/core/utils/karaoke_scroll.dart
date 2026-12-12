/// 逐字歌词溢出滚动的偏移计算（纯函数，便于单测）。
///
/// 第三十四批「彻底修复」：溢出滚动时逐字擦除动画不完整播放至最后一个字。
///  旧算法（+1s 前瞻映射）窗口滚动恒领先擦除边缘约 1 秒墨迹 —— 长行
///  大部分时间擦除边缘都在可视窗口左侧之外，逐字动画等于没有播放。
///  新算法（擦除边缘锚定）：窗口跟随真实已唱宽度，擦除边缘恒定落在
///  窗口内锚点（[kKaraokeAnchorRatio] × 视宽）处，每个字的擦除过程全程
///  可见；滚动上限 = 溢出宽度 + [kKaraokeTailRevealPad]（末字墨迹完整
///  入窗）；音频末尾兜底直接滚满。
library;

import 'dart:ui' show Rect, TextBox;

/// 擦除边缘在可视窗口内的锚点比例（0.42：已唱部分约占窗口 42%）
const double kKaraokeAnchorRatio = 0.42;

/// 满滚动时末字墨迹露出余量（px），抗 w900 字形右伸
const double kKaraokeTailRevealPad = 8.0;

/// 计算逐字歌词的横向滚动偏移。
///
///  - [sungEdge]：当前已唱墨迹右缘（px，无前瞻的真实擦除边缘）；
///  - [textWidth]：整行排版宽度（px）；
///  - [viewportWidth]：可视宽度（px）；
///  - [atAudioEnd]：进度到达音频末尾（末词时间戳常超出音频 → 直接滚满）。
double karaokeOverflowScrollX({
  required double sungEdge,
  required double textWidth,
  required double viewportWidth,
  required bool atAudioEnd,
}) {
  final double overflow = textWidth > viewportWidth
      ? textWidth - viewportWidth
      : 0.0;
  if (overflow <= 0 || textWidth <= 0) return 0;
  if (atAudioEnd) return overflow + kKaraokeTailRevealPad;
  return (sungEdge - viewportWidth * kKaraokeAnchorRatio).clamp(
    0.0,
    overflow + kKaraokeTailRevealPad,
  );
}

/// 全部词唱完后，滚动窗口从锚定位在 [settleDuration] 内平滑推满到
/// [maxScrollX]（第十六批需求「歌词滚动要完全滚动至最后一个字母可见」：
/// 锚定算法满滚动只在音频末尾兜底触发，行间奏期间末字可能长时间停在
/// 窗口边缘 —— 唱完后即推满，末字墨迹完整入窗）。
///
///  - [allSung]：本行全部词是否已唱完；
///  - [position]：当前播放位置；[allSungAt]：全部词唱完的时刻。
double karaokePostSingSettle({
  required double anchorScrollX,
  required double maxScrollX,
  required bool allSung,
  required Duration position,
  required Duration? allSungAt,
  Duration settleDuration = const Duration(milliseconds: 800),
}) {
  if (!allSung || allSungAt == null) return anchorScrollX;
  if (maxScrollX <= anchorScrollX) return anchorScrollX;
  final double t =
      ((position.inMilliseconds - allSungAt.inMilliseconds) /
              settleDuration.inMilliseconds)
          .clamp(0.0, 1.0)
          .toDouble();
  return anchorScrollX + (maxScrollX - anchorScrollX) * t;
}

/// 多段字形框并集（第十六批修复）：英文单词的字形 run 可能被 shaper 拆成
/// 多段（连字/kerning），旧实现只取第一段 —— 词框右缘截断在中途，已唱
/// 宽度永远到不了词尾（「英文歌曲经常发生」的第二个根因）。取全部段落的
/// 最小左缘/最大右缘。空列表返回 null（无字形区间，如纯空格词）。
Rect? unionTextBoxes(List<TextBox> boxes) {
  if (boxes.isEmpty) return null;
  double left = boxes.first.left;
  double right = boxes.first.right;
  double top = boxes.first.top;
  double bottom = boxes.first.bottom;
  for (final TextBox b in boxes.skip(1)) {
    if (b.left < left) left = b.left;
    if (b.right > right) right = b.right;
    if (b.top < top) top = b.top;
    if (b.bottom > bottom) bottom = b.bottom;
  }
  return Rect.fromLTRB(left, top, right, bottom);
}
