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
