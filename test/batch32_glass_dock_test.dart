/// 第三十二批测试：玻璃效果三档 + FlClash 风格导航坞改造配套。
///
/// 覆盖：
///  - GlassModeX.fromName 迁移：旧档 auto/on → 标准、off → 关闭，
///    新档 none/standard/ultra 直认，null/脏数据 → 默认关闭（FlClash 默认）；
///  - GlassModeNotifier 持久化往返：set 写入 PrefsKeys.glassPref，
///    重建后读回同档；
///  - glassEnabledProvider：非关闭档即开启玻璃（UI 只读此值）。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ming_music/features/settings/domain/settings_models.dart';
import 'package:ming_music/features/settings/providers/settings_providers.dart';

void main() {
  group('GlassModeX.fromName 三档识别与旧档迁移（需求：与 FlClash 一致）', () {
    test('旧档 auto（跟随设备能力，支持时开启）→ 标准', () {
      expect(GlassModeX.fromName('auto'), GlassMode.standard);
    });

    test('旧档 on（手动开启）→ 标准', () {
      expect(GlassModeX.fromName('on'), GlassMode.standard);
    });

    test('旧档 off（手动关闭）→ 关闭', () {
      expect(GlassModeX.fromName('off'), GlassMode.none);
    });

    test('新档 none/standard/ultra 直认', () {
      expect(GlassModeX.fromName('none'), GlassMode.none);
      expect(GlassModeX.fromName('standard'), GlassMode.standard);
      expect(GlassModeX.fromName('ultra'), GlassMode.ultra);
    });

    test('null/脏数据 → 默认关闭（FlClash 默认 LiquidGlassMode.none）', () {
      expect(GlassModeX.fromName(null), GlassMode.none);
      expect(GlassModeX.fromName(''), GlassMode.none);
      expect(GlassModeX.fromName('unknown'), GlassMode.none);
    });

    test('三档 label（设置项文案）', () {
      expect(GlassMode.none.label, '关闭');
      expect(GlassMode.standard.label, '标准');
      expect(GlassMode.ultra.label, '极致');
    });
  });

  group('GlassModeNotifier 持久化（SharedPreferences 往返）', () {
    test('set 写入后重建读回同档', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      // 默认：关闭
      expect(container.read(glassModeProvider), GlassMode.none);
      expect(container.read(glassEnabledProvider), isFalse);

      // 切极致 → 状态与持久化同步
      container.read(glassModeProvider.notifier).set(GlassMode.ultra);
      expect(container.read(glassModeProvider), GlassMode.ultra);
      expect(container.read(glassEnabledProvider), isTrue);
      expect(prefs.getString(PrefsKeys.glassPref), 'ultra');

      // 同一 prefs 重建容器 → 读回极致（持久化生效）
      final ProviderContainer container2 = ProviderContainer(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container2.dispose);
      expect(container2.read(glassModeProvider), GlassMode.ultra);
    });

    test('存量旧档 auto 自动迁移为标准档', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PrefsKeys.glassPref: 'auto', // 第三十二批前的存量设置
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(glassModeProvider), GlassMode.standard);
      expect(container.read(glassEnabledProvider), isTrue);
    });
  });
}
