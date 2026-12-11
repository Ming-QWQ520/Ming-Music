/// 第三十二批测试：玻璃效果 + FlClash 风格导航坞改造配套。
/// 第三十六批更新：hobo 化语义迁移 —— 玻璃只剩开/关总开关
///（旧「标准/极致」两档开启态自动归一为 standard，写入不再产出 ultra），
/// 折射质感由 DockGlassPreset + 磨砂/折射数值独立调节。
///
/// 覆盖：
///  - GlassModeX.fromName 迁移：旧档 auto/on → 开启、off → 关闭，
///    ultra 兼容读入归一为 standard，null/脏数据 → 默认标准（第十六批
///    需求：默认开启液态玻璃，Prism 磨砂效果）；
///  - GlassModeNotifier 持久化往返：setEnabled 写入 PrefsKeys.glassPref，
///    重建后读回同档；set(ultra) 兼容入口归一为 standard；
///  - glassEnabledProvider：非关闭档即开启玻璃（UI 只读此值）。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ming_music/features/settings/domain/settings_models.dart';
import 'package:ming_music/features/settings/providers/settings_providers.dart';

void main() {
  group('GlassModeX.fromName 旧档迁移（第三十六批 hobo 化：只剩开/关）', () {
    test('旧档 auto（跟随设备能力，支持时开启）→ 开启', () {
      expect(GlassModeX.fromName('auto'), GlassMode.standard);
    });

    test('旧档 on（手动开启）→ 开启', () {
      expect(GlassModeX.fromName('on'), GlassMode.standard);
    });

    test('旧档 off（手动关闭）→ 关闭', () {
      expect(GlassModeX.fromName('off'), GlassMode.none);
    });

    test('ultra 旧档兼容读入归一为 standard（第三十六批：ultra 废弃）', () {
      expect(GlassModeX.fromName('none'), GlassMode.none);
      expect(GlassModeX.fromName('standard'), GlassMode.standard);
      expect(GlassModeX.fromName('ultra'), GlassMode.standard);
    });

    test('null/脏数据 → 默认标准（第十六批需求：默认开启 Prism 磨砂）', () {
      expect(GlassModeX.fromName(null), GlassMode.standard);
      expect(GlassModeX.fromName(''), GlassMode.standard);
      expect(GlassModeX.fromName('unknown'), GlassMode.standard);
    });

    test('label（设置项文案）：关闭 / 开启（ultra 归一开启）', () {
      expect(GlassMode.none.label, '关闭');
      expect(GlassMode.standard.label, '开启');
      expect(GlassMode.ultra.label, '开启');
    });
  });

  group('GlassModeNotifier 持久化（SharedPreferences 往返）', () {
    test('setEnabled 开关写入后重建读回同档', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      // 默认：标准（第十六批需求：默认开启 Prism 磨砂）
      expect(container.read(glassModeProvider), GlassMode.standard);
      expect(container.read(glassEnabledProvider), isTrue);

      // 开启 → 状态与持久化同步（hobo blurEffects 语义）
      container.read(glassModeProvider.notifier).setEnabled(true);
      expect(container.read(glassModeProvider), GlassMode.standard);
      expect(container.read(glassEnabledProvider), isTrue);
      expect(prefs.getString(PrefsKeys.glassPref), 'standard');

      // 关闭 → 持久化为 none
      container.read(glassModeProvider.notifier).setEnabled(false);
      expect(container.read(glassModeProvider), GlassMode.none);
      expect(prefs.getString(PrefsKeys.glassPref), 'none');

      // 同一 prefs 重建容器 → 读回关闭（持久化生效）
      final ProviderContainer container2 = ProviderContainer(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container2.dispose);
      expect(container2.read(glassModeProvider), GlassMode.none);
    });

    test('set(ultra) 兼容入口归一为 standard 并持久化 standard', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      container.read(glassModeProvider.notifier).set(GlassMode.ultra);
      expect(container.read(glassModeProvider), GlassMode.standard);
      expect(container.read(glassEnabledProvider), isTrue);
      expect(prefs.getString(PrefsKeys.glassPref), 'standard');
    });

    test('存量旧档 auto 自动迁移为开启档', () async {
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
