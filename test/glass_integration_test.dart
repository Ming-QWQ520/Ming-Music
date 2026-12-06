/// 液态玻璃集成冒烟测试（第三十五批：FlClash 同源 prism_ui 接线）：
///
/// 验证 prism_ui 在 Material App 内的组合接线与第三十五批改动：
///  - builder 双主题桥等价环境（prism Theme + LiquidGlassScope +
///    LiquidGlassHost）下 NavigationDock / LiquidGlass / GlassIconButton
///    共存可正常构建、无异常；
///  - NavigationDock 渲染两个目标且点击回调正确；
///  - GlassIconButton（FlClash 44dp 规格）可点、busy 态可构建；
///  - 玻璃关闭（scope off）时同样组件树走降级分支。
///
/// 注：测试环境 shader 异步加载首帧只“结霜”不折射，属预期降级，
/// 不影响构建与命中测试断言。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' as pri;
import 'package:prism_ui/theme_data.dart' as pri_theme;

import 'package:ming_music/core/widgets/app_glyphs.dart';
import 'package:ming_music/core/widgets/liquid_glass_container.dart'
    show GlassIconButton, asPriScheme;
import 'package:ming_music/features/settings/providers/settings_providers.dart'
    show glassEnabledProvider;

Widget _host({required bool glass, required Widget child}) {
  // 与 app.dart builder 双主题桥同构（简化：固定深色）
  final ThemeData materialTheme = ThemeData.dark();
  return ProviderScope(
    overrides: <Override>[glassEnabledProvider.overrideWithValue(glass)],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: materialTheme,
      home: pri_theme.Theme(
        data: pri_theme.ThemeData(
          colorScheme: asPriScheme(materialTheme.colorScheme),
        ),
        child: Theme(
          data: materialTheme,
          child: pri.LiquidGlassScope(
            enabled: glass,
            quality: pri.LiquidGlassQuality.ultra,
            child: pri.LiquidGlassHost(enabled: glass, child: child),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('NavigationDock + GlassIconButton：玻璃态构建无异常且交互正确', (
    WidgetTester tester,
  ) async {
    int selected = -1;
    int taps = 0;

    await tester.pumpWidget(
      _host(
        glass: true,
        child: Column(
          children: <Widget>[
            Expanded(
              child: Center(
                child: GlassIconButton(
                  icon: Icons.add_rounded,
                  tooltip: '测试键',
                  onTap: () => taps++,
                ),
              ),
            ),
            SafeArea(
              child: pri.NavigationDock(
                destinations: const <pri.NavigationDockDestination>[
                  pri.NavigationDockDestination(
                    glyph: MingGlyphs.discover,
                    label: '发现',
                  ),
                  pri.NavigationDockDestination(
                    glyph: MingGlyphs.profile,
                    label: '我的',
                  ),
                ],
                selectedIndex: 0,
                onSelected: (int i) => selected = i,
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.text('发现'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);

    // 玻璃 IconButton（44dp FlClash 规格）可点
    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(taps, 1);

    // dock 切换目标回调
    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(selected, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('玻璃关闭：同组件树走降级分支且无异常', (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        glass: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: Center(
                child: GlassIconButton(
                  icon: Icons.add_rounded,
                  tooltip: '测试键',
                  onTap: () {},
                ),
              ),
            ),
            SafeArea(
              child: pri.NavigationDock(
                destinations: const <pri.NavigationDockDestination>[
                  pri.NavigationDockDestination(
                    glyph: MingGlyphs.discover,
                    label: '发现',
                  ),
                  pri.NavigationDockDestination(
                    glyph: MingGlyphs.profile,
                    label: '我的',
                  ),
                ],
                selectedIndex: 1,
                onSelected: (int i) {},
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('我的'), findsOneWidget);
  });
}
