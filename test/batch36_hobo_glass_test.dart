/// 第三十六批测试：液态玻璃 hobo 化 + 播放页 Apple Music 重构配套。
///
/// 覆盖：
///  - dockGlassStyleProvider / dockFrostAmountProvider /
///    dockRefractionAmountProvider 持久化往返（hobo settings 同语义）；
///  - navigationDockGlassStyleProvider 组合派生：关玻璃 → null、
///    prism 磨砂 → pill 语义（preset=prism/refraction=1）、
///    crystal → frost/refraction 数值透传；
///  - normalizeDockGlassAmount 规范化（clamp + 百分位消除浮点尾差）。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' as pri;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ming_music/core/storage/prefs_keys.dart';
import 'package:ming_music/features/settings/domain/settings_models.dart';
import 'package:ming_music/features/settings/providers/settings_providers.dart';

ProviderContainer _container(SharedPreferences prefs) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );
  return container;
}

void main() {
  group('normalizeDockGlassAmount（hobo 同款规范化）', () {
    test('clamp 到 [0,1] 并按百分位消除浮点尾差', () {
      expect(normalizeDockGlassAmount(null), 0.0);
      expect(normalizeDockGlassAmount(double.nan), 0.0);
      expect(normalizeDockGlassAmount(-0.5), 0.0);
      expect(normalizeDockGlassAmount(1.5), 1.0);
      expect(normalizeDockGlassAmount(0.123456), 0.12);
      expect(normalizeDockGlassAmount(0.999999), 1.0);
    });
  });

  group('dock glass 三项 provider 持久化（SharedPreferences 往返）', () {
    test('默认：prism 磨砂 + 0% 磨砂 + 100% 折射', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ProviderContainer container = _container(prefs);
      addTearDown(container.dispose);

      expect(container.read(dockGlassStyleProvider), pri.DockGlassPreset.prism);
      expect(container.read(dockFrostAmountProvider), 0.0);
      expect(container.read(dockRefractionAmountProvider), 1.0);
    });

    test('crystal + 自定义磨砂/折射写入后重建读回同值', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      ProviderContainer container = _container(prefs);
      container.read(dockGlassStyleProvider.notifier).set(
            pri.DockGlassPreset.crystal,
          );
      container.read(dockFrostAmountProvider.notifier).set(0.55);
      container
          .read(dockRefractionAmountProvider.notifier)
          .set(0.60);
      expect(
        prefs.getString(PrefsKeys.dockGlassStyle),
        'crystal',
      );
      expect(prefs.getDouble(PrefsKeys.dockFrostAmount), 0.55);
      expect(prefs.getDouble(PrefsKeys.dockRefractionAmount), closeTo(0.6, 1e-9));
      container.dispose();

      // 同一 prefs 重建 → 读回（持久化生效）
      final ProviderContainer container2 = _container(prefs);
      addTearDown(container2.dispose);
      expect(
        container2.read(dockGlassStyleProvider),
        pri.DockGlassPreset.crystal,
      );
      expect(container2.read(dockFrostAmountProvider), 0.55);
      expect(
        container2.read(dockRefractionAmountProvider),
        closeTo(0.6, 1e-9),
      );
    });

    test('脏数据（超范围数值/未知样式名）回默认', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PrefsKeys.dockGlassStyle: 'bogus',
        PrefsKeys.dockFrostAmount: 7.5, // 超范围 → normalize 后 0?（clamp 1）
        PrefsKeys.dockRefractionAmount: double.negativeInfinity,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ProviderContainer container = _container(prefs);
      addTearDown(container.dispose);

      expect(container.read(dockGlassStyleProvider), pri.DockGlassPreset.prism);
      expect(container.read(dockFrostAmountProvider), 1.0);
      expect(container.read(dockRefractionAmountProvider), 0.0);
    });
  });

  group('navigationDockGlassStyleProvider 组合派生（dock glassStyle 接线）', () {
    test('玻璃关闭 → null（dock 走实底）', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PrefsKeys.glassPref: 'none',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ProviderContainer container = _container(prefs);
      addTearDown(container.dispose);
      expect(container.read(navigationDockGlassStyleProvider), isNull);
    });

    test('玻璃开 + prism 磨砂 → prism 胶囊语义（refraction=1/frost=0）',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PrefsKeys.glassPref: 'standard',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ProviderContainer container = _container(prefs);
      addTearDown(container.dispose);

      final pri.NavigationDockGlassStyle? style =
          container.read(navigationDockGlassStyleProvider);
      expect(style, isNotNull);
      expect(style!.isCrystal, isFalse);
      expect(style.preset, pri.DockGlassPreset.prism);
      expect(style.frost, 0);
      expect(style.refraction, 1);
    });

    test('玻璃开 + crystal → frost/refraction 数值透传', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PrefsKeys.glassPref: 'standard',
        PrefsKeys.dockGlassStyle: 'crystal',
        PrefsKeys.dockFrostAmount: 0.2,
        PrefsKeys.dockRefractionAmount: 0.85,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ProviderContainer container = _container(prefs);
      addTearDown(container.dispose);

      final pri.NavigationDockGlassStyle? style =
          container.read(navigationDockGlassStyleProvider);
      expect(style, isNotNull);
      expect(style!.isCrystal, isTrue);
      expect(style.preset, pri.DockGlassPreset.crystal);
      expect(style.normalizedFrost, closeTo(0.2, 1e-9));
      expect(style.normalizedRefraction, closeTo(0.85, 1e-9));
    });
  });
}
