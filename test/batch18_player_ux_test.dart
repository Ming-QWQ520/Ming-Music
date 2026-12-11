/// 第十八批测试 —— 16 项 UI/体验需求的关键纯函数与配置锁定：
///
///  1. 逐字擦除末行 8s 地平线根治：yrcLineNaturalEndMs 词尾感知 +
///     yrcWordProgress 在行自然结束时擦满（英文歌末行长唱场景）；
///  2. 跑马灯首部停顿修复：marqueePong 四段（去/停/回/停）占比拟合，
///     循环末端恒为 0（起点停留段存在）；
///  3. prism 磨砂 dock 折射质感：vendored prism_ui 的 pill/lens 在
///     standard 档保留色散（keepDispersion，standard 渲染前唯一变换
///     `_standard` 只在 `dispersion != 0 && !keepDispersion` 时丢色散）；
///  4. 封面 110%：kCoverScale 常量（设置项移除后旧键自然忽略另见
///     np_settings_test）；
///  5. 取色精准化：色相带精化后主色色相贴近主体（红封面不被邻近色相
///     稀释），宽松明度收敛区间 0.36-0.72。
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ming_music/core/utils/karaoke_scroll.dart';
import 'package:ming_music/core/utils/yrc_lyrics.dart';
import 'package:ming_music/core/widgets/marquee_text.dart';
import 'package:ming_music/features/player/presentation/widgets/cover_art_view.dart'
    show kCoverScale;
import 'package:ming_music/features/player/services/dominant_color.dart';
import 'package:prism_ui/prism_ui.dart' as pri;

YrcWord _w(String text, int startMs, int endMs) => YrcWord(
  text: text,
  start: Duration(milliseconds: startMs),
  end: Duration(milliseconds: endMs),
);

YrcLine _line(int startMs, List<YrcWord> words) {
  int end = startMs;
  for (final YrcWord w in words) {
    if (w.end.inMilliseconds > end) end = w.end.inMilliseconds;
  }
  return YrcLine(
    start: Duration(milliseconds: startMs),
    end: Duration(milliseconds: end),
    words: words,
  );
}

void main() {
  group('yrcLineNaturalEndMs（第十八批：末行 8s 地平线根治）', () {
    test('中间行：行尾 = 下一行起始（保持第十六批钳制语义）', () {
      final List<YrcLine> lines = <YrcLine>[
        _line(10000, <YrcWord>[_w('Hello ', 10000, 13000)]),
        _line(16000, <YrcWord>[_w('World', 16000, 19000)]),
      ];
      expect(yrcLineNaturalEndMs(lines, 0), 16000);
    });

    test('末行长唱：行尾 = max(start+8s, 全部词尾)（英文歌实证场景）', () {
      // 末行演唱 20 秒（start=200s，最后一词唱到 220s），旧实现被
      // start+8s 截断 → 208s 后的词瞬时跳满（擦除动画被砍）。
      final List<YrcLine> lines = <YrcLine>[
        _line(200000, <YrcWord>[
          _w('Baby ', 200000, 203500),
          _w('you ', 203500, 206000),
          _w('know ', 206000, 209500),
          _w('I ', 209500, 210000),
          _w('love ', 210000, 213000),
          _w('youuuuu', 213000, 220000),
        ]),
      ];
      expect(
        yrcLineNaturalEndMs(lines, 0),
        220000,
        reason: '末行行尾应取全部词尾而非 start+8s',
      );
    });

    test('末行短唱：词尾都在 start+8s 内 → 兜底 start+8s', () {
      final List<YrcLine> lines = <YrcLine>[
        _line(200000, <YrcWord>[_w('End', 200000, 202000)]),
      ];
      expect(yrcLineNaturalEndMs(lines, 0), 208000);
    });

    test('端到端：末行英文歌最后一词在行自然结束（钳制音频时长）时擦满', () {
      final List<YrcLine> lines = <YrcLine>[
        _line(200000, <YrcWord>[_w('forever ', 200000, 206000)]),
        _line(210000, <YrcWord>[_w('youuuu', 210000, 235000)]),
      ];
      const int durationMs = 230000; // 音频 230s，末词唱到 235s（越界）
      final int naturalEnd = yrcLineNaturalEndMs(lines, 1); // 235000
      final int lineEndMs = naturalEnd < durationMs ? naturalEnd : durationMs;
      final Duration lineEnd = Duration(milliseconds: lineEndMs);
      // 末词在行尾（=音频末尾）时刻必须完全擦除
      expect(yrcWordProgress(lines[1].words.last, lineEnd, lineEnd), 1.0);
      // 行尾之前的中间时刻：按词尾钳制线性推进（动画仍在进行）
      final double midProg = yrcWordProgress(
        lines[1].words.last,
        const Duration(milliseconds: 220000),
        lineEnd,
      );
      expect(midProg, greaterThan(0.0));
      expect(midProg, lessThan(1.0));
      // 滚动：行唱完后锚定推满（settle 窗口 800ms 内平滑推进，末字墨迹
      // 完整入窗；窗口结束时刻恰为满滚动）
      const double maxScroll = 500 + kKaraokeTailRevealPad;
      final double midSettle = karaokePostSingSettle(
        anchorScrollX: 200,
        maxScrollX: maxScroll,
        allSung: true,
        position: lineEnd + const Duration(milliseconds: 400),
        allSungAt: lineEnd,
      );
      expect(midSettle, greaterThan(200));
      expect(midSettle, lessThan(maxScroll));
      final double settled = karaokePostSingSettle(
        anchorScrollX: 200,
        maxScrollX: maxScroll,
        allSung: true,
        position: lineEnd + const Duration(milliseconds: 800),
        allSungAt: lineEnd,
      );
      expect(settled, maxScroll);
    });
  });

  group('marqueePong（第十八批：跑马灯首部停顿修复）', () {
    // 实际场景：滚动 1600ms + 停留 3000ms → total = 2*(1600+3000) = 9200ms
    const double scrollMs = 1600;
    const double pauseMs = 3000;
    const double total = 2 * (scrollMs + pauseMs);
    final double sScroll = scrollMs / total;
    final double sPause = pauseMs / total;

    test('起点段存在：循环尾段恒为 0（旧实现回程恰在 t=1 收尾被吞掉）', () {
      // 起点停留段 = [2sScroll+sPause, 1]；末尾时刻必须为 0
      expect(marqueePong(0.999, sScroll, sPause), 0.0);
      expect(marqueePong(1.0, sScroll, sPause), 0.0);
      // 回程结束时刻恰为 0
      expect(
        marqueePong(2 * sScroll + sPause, sScroll, sPause),
        closeTo(0, 1e-9),
      );
    });

    test('四段完整：去程线性→尽头停留→回程线性→起点停留', () {
      // 去程中点
      expect(marqueePong(sScroll / 2, sScroll, sPause), closeTo(0.5, 1e-9));
      // 尽头停留段
      expect(marqueePong(sScroll + sPause / 2, sScroll, sPause), 1.0);
      // 回程中点
      expect(
        marqueePong(sScroll + sPause + sScroll / 2, sScroll, sPause),
        closeTo(0.5, 1e-9),
      );
      // 起点停留段
      expect(marqueePong(2 * sScroll + sPause + 0.05, sScroll, sPause), 0.0);
    });
  });

  group('prism 磨砂 dock 折射质感（第十八批 vendored prism_ui 补丁）', () {
    test('pill（磨砂胶囊）在 standard 档保留色散折射', () {
      final pri.LiquidGlassStyle dark = pri.LiquidGlassStyle.pill(
        _darkScheme(),
      );
      final pri.LiquidGlassStyle light = pri.LiquidGlassStyle.pill(
        _lightScheme(),
      );
      expect(dark.keepDispersion, isTrue, reason: '深色磨砂胶囊保留色散');
      expect(light.keepDispersion, isTrue, reason: '浅色磨砂胶囊保留色散');
      // _standard 唯一的丢弃条件：dispersion != 0 && !keepDispersion ——
      // keepDispersion=true 时 standard 档渲染样式必然保留 dispersion
      expect(dark.dispersion, greaterThan(0));
      expect(light.dispersion, greaterThan(0));
      // 边缘折射参数保持 hobo 原值（正折射 + 20dp bevel，边角折射质感）
      expect(dark.refraction, 60);
      expect(dark.bevel, 20);
    });

    test('lens（选中镜片）在 standard 档保留色散折射', () {
      final pri.LiquidGlassStyle lens = pri.LiquidGlassStyle.lens(
        _darkScheme(),
      );
      expect(lens.keepDispersion, isTrue);
      expect(lens.dispersion, 6.5);
    });
  });

  group('封面 106%（第十九批：kCoverScale，第十八批 110% 回调）', () {
    test('封面尺寸比例常量为 1.06，且在 CoverArtView 合法区间内', () {
      expect(kCoverScale, 1.06);
      // CoverArtView 内部 clamp(0.70, 1.20) 不截断 1.06
      expect(kCoverScale.clamp(0.70, 1.20), 1.06);
    });
  });

  group('取色精准化（第十八批：色相带精化 + 中明度权重）', () {
    Uint8List rgbaOf(List<List<int>> pixels) {
      final List<int> flat = <int>[for (final List<int> p in pixels) ...p];
      return Uint8List.fromList(flat);
    }

    test('主体色相保持：红色像素聚合不被少量邻近橙色桶反偏', () {
      // 90% 纯红 (h≈0°) + 10% 橙 (h≈30°)——色相带精化把 ±14° 内的红色
      // 像素整体平均，橙色（带外）影响被抑制，主色应贴近红色带。
      final List<List<int>> px = <List<int>>[
        for (int i = 0; i < 90; i++) <int>[200, 40, 40, 255],
        for (int i = 0; i < 10; i++) <int>[220, 120, 40, 255],
      ];
      final Color? c = dominantColorFromRgbaForTest(rgbaOf(px));
      expect(c, isNotNull);
      final double hue = HSLColor.fromColor(c!).hue;
      expect(hue < 18 || hue > 342, isTrue, reason: 'hue=$hue 应贴近红色');
    });

    test('同色相深浅混排：精化后仍取该色相带均值', () {
      final List<List<int>> px = <List<int>>[
        for (int i = 0; i < 50; i++) <int>[60, 120, 220, 255], // 蓝
        for (int i = 0; i < 50; i++) <int>[30, 60, 110, 255], // 深蓝
      ];
      final Color? c = dominantColorFromRgbaForTest(rgbaOf(px));
      expect(c, isNotNull);
      final double hue = HSLColor.fromColor(c!).hue;
      expect(hue, inExclusiveRange(205, 235), reason: 'hue=$hue 应为蓝色带');
    });

    test('过亮主色明度收敛到新区间（0.36-0.72，比旧 0.40-0.68 宽容）', () {
      final List<List<int>> px = <List<int>>[
        for (int i = 0; i < 100; i++) <int>[245, 250, 255, 255], // 近白
      ];
      final Color? c = dominantColorFromRgbaForTest(rgbaOf(px));
      if (c != null) {
        final double l = HSLColor.fromColor(c).lightness;
        expect(l, inExclusiveRange(0.35, 0.73), reason: 'l=$l');
      }
    });

    test('纯灰阶图仍回落 null', () {
      final List<List<int>> px = <List<int>>[
        for (int i = 0; i < 100; i++) <int>[128, 128, 128, 255],
      ];
      expect(dominantColorFromRgbaForTest(rgbaOf(px)), isNull);
    });
  });
}

pri.ColorScheme _darkScheme() =>
    const pri.ColorScheme.dark(surfaceContainer: Color(0xFF1C1B1F));

pri.ColorScheme _lightScheme() =>
    const pri.ColorScheme.light(surfaceContainer: Color(0xFFF3EDF7));
