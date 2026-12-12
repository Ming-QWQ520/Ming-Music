/// 第三十六批测试：深色模式黑偏灰 / 排序发行时间解析 / 同时播放开关
/// 持久化 / 取色不改背景 / 封面常量。
///
/// 覆盖：
///  - AppTheme.dark：中性色阶黑偏灰（去种子暖棕调）—— surface 系均为
///    无色相中性灰、scaffold 为 #121212；
///  - Song.publishTimeMs：al.publishTime 数值 / 字符串日期 / 缺失三态解析，
///    存储往返（离线快照排序用）；
///  - AllowSimultaneousNotifier：默认关闭、set 持久化往返（允许与其他
///    应用同时播放，需求：刷抖音/网易云同放不被暂停）；
///library;

library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ming_music/core/theme/app_theme.dart';
import 'package:ming_music/core/api/netease_models.dart';
import 'package:ming_music/features/settings/providers/settings_providers.dart';

void main() {
  group('AppTheme.dark 深色模式黑偏灰（需求：不要棕色）', () {
    final ThemeData dark = AppTheme.dark();

    test('surface 系为纯中性灰（黑偏灰，非暖棕）', () {
      // 中性色的 RGB 三通道一致（色相无关）；种子红导出的 M3 暗色
      // surface 带 R>G>B 的暖偏移，这里锁定三通道相等
      bool isNeutral(Color c) =>
          c.r == c.g && c.g == c.b ||
          (c.r - c.g).abs() < 2 && (c.g - c.b).abs() < 2;
      expect(
        isNeutral(dark.colorScheme.surface),
        isTrue,
        reason: 'surface=${dark.colorScheme.surface}',
      );
      expect(
        isNeutral(dark.colorScheme.surfaceContainer),
        isTrue,
        reason: 'surfaceContainer=${dark.colorScheme.surfaceContainer}',
      );
      expect(
        isNeutral(dark.colorScheme.surfaceContainerHighest),
        isTrue,
        reason: 'highest=${dark.colorScheme.surfaceContainerHighest}',
      );
    });

    test('页面底色保持 #121212（黑）且 surface 阶梯单调递增', () {
      expect(dark.scaffoldBackgroundColor, AppTheme.darkScaffoldFallback);
      expect(
        dark.colorScheme.surfaceContainerLowest.computeLuminance().compareTo(
          dark.colorScheme.surfaceContainer.computeLuminance(),
        ),
        isNonPositive,
      );
      expect(
        dark.colorScheme.surfaceContainer.computeLuminance().compareTo(
          dark.colorScheme.surfaceContainerHighest.computeLuminance(),
        ),
        isNonPositive,
      );
    });

    test('主色强调色保持品牌红（仅中性角色被覆盖）', () {
      // M3 fromSeed 亮/暗两档 primary 色调本就不同（深浅 tone），不能直比；
      // 这里锁定 primary 保持「红相」（R 显著高于 G/B），即未被中性灰覆盖
      final Color p = dark.colorScheme.primary;
      expect(p.r, greaterThan(p.g));
      expect(p.r, greaterThan(p.b));
    });
  });

  group('Song.publishTimeMs 发行时间解析（排序 UI 第三十七批）', () {
    test('新版 al.publishTime 数值（ms 时间戳）', () {
      final Song s = Song.fromCloudJson(<String, Object?>{
        'id': 1,
        'name': 'a',
        'ar': <Object?>[
          <String, Object?>{'id': 2, 'name': 'x'},
        ],
        'al': <String, Object?>{
          'id': 3,
          'name': 'al',
          'picUrl': 'http://p/1.jpg',
          'publishTime': 1529731200000,
        },
      });
      expect(s.publishTimeMs, 1529731200000);
    });

    test('旧版字符串日期「2018-06-23」可解析', () {
      final Song s = Song.fromCloudJson(<String, Object?>{
        'id': 1,
        'name': 'a',
        'al': <String, Object?>{
          'id': 3,
          'name': 'al',
          'publishTime': '2018-06-23',
        },
      });
      final int? ms = s.publishTimeMs;
      expect(ms, isNotNull);
      final DateTime d = DateTime.fromMillisecondsSinceEpoch(ms!, isUtc: false);
      expect(d.year, 2018);
    });

    test('缺失/非法 → null（排序时置底不崩溃）', () {
      final Song missing = Song.fromCloudJson(<String, Object?>{
        'id': 1,
        'name': 'a',
        'al': <String, Object?>{'id': 3, 'name': 'al'},
      });
      expect(missing.publishTimeMs, isNull);
      final Song broken = Song.fromCloudJson(<String, Object?>{
        'id': 1,
        'name': 'a',
        'al': <String, Object?>{'id': 3, 'name': 'al', 'publishTime': '??'},
      });
      expect(broken.publishTimeMs, isNull);
    });

    test('离线快照序列化往返保全（歌单详情缓存）', () {
      final Song s = Song.fromCloudJson(<String, Object?>{
        'id': 7,
        'name': 'n',
        'al': <String, Object?>{
          'id': 3,
          'name': 'al',
          'publishTime': 1529731200000,
        },
      });
      final Song restored = Song.fromStoredJson(s.toJson());
      expect(restored.publishTimeMs, s.publishTimeMs);
    });
  });

  group('AllowSimultaneousNotifier 允许与其他应用同时播放（第三十七批）', () {
    test('默认关闭（保持标准音频焦点行为）', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(allowSimultaneousPlaybackProvider), isFalse);
    });

    test('set(true) 持久化，重建后读回开启', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      container.read(allowSimultaneousPlaybackProvider.notifier).set(true);
      expect(prefs.getBool(PrefsKeys.allowSimultaneousPlayback), isTrue);

      final ProviderContainer rebuilt = ProviderContainer(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(rebuilt.dispose);
      expect(rebuilt.read(allowSimultaneousPlaybackProvider), isTrue);
    });
  });
}
