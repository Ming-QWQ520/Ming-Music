// 第三十三批：底部导航坞/Mini 条主题适应实证测试（需求：导航坞 UI 适应
// 主题模式 + 液态玻璃样式还原 FlClash）。
//
// 实证发现（修复前红 → 修复后绿）：
//  1. MaterialApp.router 的 builder 层位于其 Theme 插入点之上，
//     `Theme.of(builder)` 恒为默认浅色 —— 住在此层的全局 Mini 条
//     （LiquidGlassBarPanel）深色模式下拿浅色玻璃配方（tint 0.93 白）。
//     修复：app.dart builder 层显式 Theme 桥（按 themeMode + 平台亮度
//     重建与 MaterialApp 相同的 Theme）。
//  2. dock 本体在 Navigator 之内（MainScaffold），Theme 正确；
//     `LiquidGlassStyle.pill(context.colorScheme)` 深浅分支由
//     Material scheme 驱动（FlClash 同源），本测试锁定该语义。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' as pri;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ming_music/core/theme/app_theme.dart';
import 'package:ming_music/core/widgets/app_glyphs.dart';
import 'package:ming_music/core/widgets/liquid_glass_container.dart';
import 'package:ming_music/features/settings/providers/settings_providers.dart';

/// 与 app.dart 相同的 builder 层结构（Theme 桥 + 玻璃作用域）。
/// [builderChild] 允许测试把任意组件放在 builder 层（真实布局中
/// 全局 Mini 条宿主就在这里）。
Widget _host({
  required Brightness brightness,
  required bool glass,
  required SharedPreferences prefs,
  Widget? builderChild,
  Widget? homeChild,
}) {
  final ThemeMode mode = brightness == Brightness.dark
      ? ThemeMode.dark
      : ThemeMode.light;
  // 第三十六批：LiquidGlassBarPanel 还 watch dockGlass* 三项（crystal 配方）
  // → 需要 sharedPreferences mock（默认 prism 磨砂档，pill 断言不变）。
  // [prefs] 由 _pump 预先 await 后传入。
  return ProviderScope(
    overrides: <Override>[
      glassEnabledProvider.overrideWithValue(glass),
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      builder: (BuildContext context, Widget? child) {
        final Brightness platform = MediaQuery.platformBrightnessOf(context);
        final bool dark = switch (mode) {
          ThemeMode.dark => true,
          ThemeMode.light => false,
          ThemeMode.system => platform == Brightness.dark,
        };
        final ThemeData materialTheme = dark
            ? AppTheme.dark()
            : AppTheme.light();
        // 与 app.dart 相同的双主题桥：prism 继承链 + Material 继承链
        return pri.Theme(
          data: pri.ThemeData(
            colorScheme: asPriScheme(materialTheme.colorScheme),
          ),
          child: Theme(
            data: materialTheme,
            child: pri.LiquidGlassScope(
              enabled: glass,
              quality: pri.LiquidGlassQuality.standard,
              child: pri.LiquidGlassHost(
                enabled: glass,
                // ⚠️ MaterialApp 的 child（Router/home）必须接回树中；
                // builderChild（模拟全局 Mini 条宿主位置）叠在 Router 之上，
                // 与 app.dart 的真实层级一致。
                child: builderChild != null
                    ? Stack(
                        children: <Widget>[
                          if (child != null) child,
                          builderChild,
                        ],
                      )
                    : child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
      },
      home: homeChild ?? const SizedBox.expand(),
    ),
  );
}

Widget _dock() {
  // 与 main_scaffold._phoneScaffold 同构：槽位剥底部 padding；
  // 测试环境安全区为 0，dock 底边距取 edgeMargin。
  return Builder(
    builder: (BuildContext context) => MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: pri.NavigationDock(
        destinations: const <pri.NavigationDockDestination>[
          pri.NavigationDockDestination(
            glyph: MingGlyphs.discover,
            label: '发现',
          ),
          pri.NavigationDockDestination(glyph: MingGlyphs.profile, label: '我的'),
        ],
        selectedIndex: 0,
        onSelected: (_) {},
      ),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required Brightness brightness,
  required bool glass,
  Widget? builderChild,
  Widget? homeChild,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    _host(
      brightness: brightness,
      glass: glass,
      prefs: prefs,
      builderChild: builderChild,
      homeChild: homeChild,
    ),
  );
  // dock 的镜片/布局有 spring 动画，让首帧布局稳定
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  group('dock（Navigator 内，真实位置）玻璃样式主题适应', () {
    testWidgets('玻璃开启·深色：dock 玻璃 tint 为暗色（FlClash pill 深色分支）', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        brightness: Brightness.dark,
        glass: true,
        homeChild: _dock(),
      );
      final pri.LiquidGlass glass = tester.widget<pri.LiquidGlass>(
        find.byType(pri.LiquidGlass).first,
      );
      expect(
        glass.style.tint.computeLuminance(),
        lessThan(0.35),
        reason:
            '深色模式 dock 玻璃 tint 应为暗色（pill 深色 tint 从 '
            'dark colorScheme 推导），实际 ${glass.style.tint}',
      );
      expect(glass.style.contrast, lessThan(0));
    });

    testWidgets('玻璃开启·浅色：dock 玻璃 tint 为浅色固定配方（还原 FlClash）', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        brightness: Brightness.light,
        glass: true,
        homeChild: _dock(),
      );
      final pri.LiquidGlass glass = tester.widget<pri.LiquidGlass>(
        find.byType(pri.LiquidGlass).first,
      );
      expect(glass.style.tint, const Color(0x93F4F4F4));
      expect(glass.style.contrast, greaterThan(0));
    });
  });

  group('builder 层全局 Mini 条（真实位置）主题适应 —— Theme 桥修复验证', () {
    testWidgets('玻璃开启·深色：LiquidGlassBarPanel 玻璃 tint 为暗色', (
      WidgetTester tester,
    ) async {
      // 修复前：builder 层 Theme.of = 默认浅色 → tint 0.93 白（红）
      await _pump(
        tester,
        brightness: Brightness.dark,
        glass: true,
        builderChild: const LiquidGlassBarPanel(
          child: SizedBox(width: 40, height: 40),
        ),
      );
      final pri.LiquidGlass glass = tester.widget<pri.LiquidGlass>(
        find.byType(pri.LiquidGlass).first,
      );
      expect(
        glass.style.tint.computeLuminance(),
        lessThan(0.35),
        reason: '深色模式下全局 Mini 条玻璃 tint 应为暗色（Theme 桥修复）',
      );
    });

    testWidgets('玻璃关闭·深色：LiquidGlassBarPanel 降级底为 70% 暗实底', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        brightness: Brightness.dark,
        glass: false,
        builderChild: const LiquidGlassBarPanel(
          child: SizedBox(width: 40, height: 40),
        ),
      );
      expect(find.byType(pri.LiquidGlass), findsNothing);
      // 降级 Container 的 color = Color(0xFF14101B) @ 0.70（第二十九批）
      final Container box = tester.widget<Container>(
        find.byType(Container).first,
      );
      final Color? fill = box.decoration is BoxDecoration
          ? (box.decoration! as BoxDecoration).color
          : null;
      expect(fill, isNotNull);
      // 透明度断言：Color.alpha 已弃用，改用 .a（0..1）→ 8bit 取整
      expect((fill!.a * 255.0).round(), 0xB3, reason: '玻璃关闭降级透明度 70%（0xB3）');
      expect(fill.computeLuminance(), lessThan(0.2));
    });
  });

  group('dock 玻璃关闭 fallback（Navigator 内）', () {
    testWidgets('深色：fallback Surface 跟随深色 scheme（floatingOf=block）', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        brightness: Brightness.dark,
        glass: false,
        homeChild: _dock(),
      );
      expect(find.byType(pri.LiquidGlass), findsNothing);
      final pri.Surface surface = tester.widget<pri.Surface>(
        find.byType(pri.Surface).first,
      );
      // 第三十七批：深色主题中性色阶改为黑偏灰（AppTheme.dark 覆盖
      // surface 系）—— dock fallback 底色跟随的是 AppTheme.dark 的
      // scheme（主题源），不再是裸 fromSeed 的暖调 scheme
      final pri.ColorScheme pScheme = asPriScheme(AppTheme.dark().colorScheme);
      expect(
        surface.color,
        pri.SurfaceLevel.floatingOf(pScheme).colorOf(pScheme),
        reason: '玻璃关闭时 dock fallback 底色必须跟随 Material 深色 scheme',
      );
      expect(surface.color!.computeLuminance(), lessThan(0.2));
    });

    testWidgets('浅色：fallback Surface 跟随浅色 scheme（floatingOf=card）', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        brightness: Brightness.light,
        glass: false,
        homeChild: _dock(),
      );
      expect(find.byType(pri.LiquidGlass), findsNothing);
      final pri.Surface surface = tester.widget<pri.Surface>(
        find.byType(pri.Surface).first,
      );
      final pri.ColorScheme pScheme = asPriScheme(
        ColorScheme.fromSeed(
          seedColor: AppTheme.seedColor,
          brightness: Brightness.light,
        ),
      );
      expect(
        surface.color,
        pri.SurfaceLevel.floatingOf(pScheme).colorOf(pScheme),
        reason: '玻璃关闭时 dock fallback 底色必须跟随 Material 浅色 scheme',
      );
      expect(surface.color!.computeLuminance(), greaterThan(0.5));
    });
  });
}
