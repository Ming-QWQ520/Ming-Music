/// MingMusic 应用图形库（需求第三十二批：FlClash 同款 prism_ui 底部导航坞）。
///
/// prism_ui 的 [NavigationDock] 要求 [Glyph] 矢量图形（而非 IconData）——
/// 与 FlClash 的 `AppGlyphs` 同一绘制体系：24 网格、1.8 描边、
/// 线稿风格随选中态自动填充（body/detail 双色路径）。
library;

import 'package:prism_ui/icons/glyph.dart';

/// MingMusic 底部导航坞图形。
abstract final class MingGlyphs {
  /// 发现：罗盘 —— 外圈 + 中央指针 + 轴点。
  static const Glyph discover = Glyph(<GlyphShape>[
    GlyphCircle(12, 12, 8.8),
    GlyphPolyline(<GlyphVertex>[
      GlyphVertex(9.4, 14.6),
      GlyphVertex(14.6, 9.4),
    ], role: GlyphRole.detail),
    GlyphCircle(12, 12, 0.8, role: GlyphRole.detail),
  ]);

  /// 我的：人形 —— 头部圆 + 肩部弧线。
  static const Glyph profile = Glyph(<GlyphShape>[
    GlyphCircle(12, 8.2, 3.6),
    GlyphPath('M 4.9 20.2 c 0 -3.93 3.18 -7.1 7.1 -7.1 s 7.1 3.17 7.1 7.1'),
  ]);

  /// 搜索：放大镜 —— 镜身圆 + 右下手柄（需求第三十六批：搜索页
  /// 移入底部导航栏，与发现/我的同体系 24 网格 1.8 描边线稿）。
  static const Glyph search = Glyph(<GlyphShape>[
    GlyphCircle(10.6, 10.6, 5.8),
    GlyphPolyline(<GlyphVertex>[
      GlyphVertex(15.0, 15.0),
      GlyphVertex(18.6, 18.6),
    ], role: GlyphRole.detail),
  ]);
}
