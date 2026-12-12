import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';

import 'package:ming_music/features/player/domain/np_settings.dart';

void main() {
  group('NpPlayerSettings 序列化', () {
    test('默认值往返：toMap → fromMap 字段保全', () {
      final NpPlayerSettings s = NpPlayerSettings.defaults;
      final NpPlayerSettings restored = NpPlayerSettings.fromMap(s.toMap());

      expect(restored.displayMode, s.displayMode);
      expect(restored.coverStyle, s.coverStyle);
      expect(restored.bgBlur, s.bgBlur);
      expect(restored.bgDim, s.bgDim);
      expect(restored.lyricFontSize, s.lyricFontSize);
      expect(restored.lyricLineGap, s.lyricLineGap);
      expect(restored.lyricAlign, s.lyricAlign);
      expect(restored.showTranslation, s.showTranslation);
      expect(restored.lyricFade, s.lyricFade);
      expect(restored.lyricBlur, s.lyricBlur);
      expect(restored.yrcPlayed, s.yrcPlayed);
      expect(restored.yrcUnplayed, s.yrcUnplayed);
      expect(restored.highlightPlayed, s.highlightPlayed);
      expect(restored.lyricAlwaysCenter, s.lyricAlwaysCenter);
      expect(restored.coverLyrics, s.coverLyrics);
      expect(restored.useDominantColor, s.useDominantColor);
      expect(restored.miniBarEllipse, s.miniBarEllipse);
      // 需求（第四十批）：播放条形状默认经典
      expect(s.miniBarEllipse, isFalse);
      // 第十九批需求：取色时不修改播放页背景（往返保全）
      expect(
        restored.dominantColorKeepsBackground,
        s.dominantColorKeepsBackground,
      );
      expect(restored.stripButtons, s.stripButtons);
      // 第十五批需求：heartEffect 字段已移除，旧档键不再出现在 toMap
      expect(s.toMap().containsKey('heartEffect'), isFalse);
      // 第三十五批需求：miniStyle 字段已移除，旧档键不再出现在 toMap
      expect(s.toMap().containsKey('miniStyle'), isFalse);
      // 第十八批需求：coverScale/coverShadow 已移除，旧档键不再出现在 toMap
      expect(s.toMap().containsKey('coverScale'), isFalse);
      expect(s.toMap().containsKey('coverShadow'), isFalse);
    });

    test('自定义值往返：全部非默认字段保全', () {
      const NpPlayerSettings s = NpPlayerSettings(
        displayMode: NpDisplayMode.lyrics,
        coverStyle: NpCoverStyle.square,
        bgBlur: 8,
        bgDim: 30,
        lyricFontSize: 24,
        lyricLineGap: 30,
        lyricAlign: NpLyricAlign.center,
        showTranslation: false,
        lyricFade: 0.2,
        lyricBlur: 3,
        yrcPlayed: Color(0xFFFA233B),
        yrcUnplayed: Color(0x33FFFFFF),
        highlightPlayed: true,
        lyricAlwaysCenter: true,
        coverLyrics: NpCoverLyricsMode.two,
        useDominantColor: false,
        miniBarEllipse: true,
        dominantColorKeepsBackground: false,
        stripButtons: <String>['wiki', 'comments'],
      );
      final NpPlayerSettings restored = NpPlayerSettings.fromMap(s.toMap());

      expect(restored, isNot(same(s)));
      expect(restored.displayMode, NpDisplayMode.lyrics);
      // 需求迁移：封面只保留正方形/方形圆角；圆形等旧值一律回退方形圆角
      expect(restored.coverStyle, NpCoverStyle.square);
      expect(restored.bgBlur, 8);
      expect(restored.bgDim, 30);
      expect(restored.lyricFontSize, 24);
      expect(restored.lyricLineGap, 30);
      expect(restored.lyricAlign, NpLyricAlign.center);
      expect(restored.showTranslation, isFalse);
      expect(restored.lyricFade, closeTo(0.2, 1e-9));
      // 需求（第二十批）：非活跃行模糊上限 1.5px —— 越界旧值往返后收敛到 1.5
      expect(restored.lyricBlur, closeTo(1.5, 1e-9));
      expect(restored.yrcPlayed, const Color(0xFFFA233B));
      expect(restored.yrcUnplayed, const Color(0x33FFFFFF));
      expect(restored.highlightPlayed, isTrue);
      expect(restored.lyricAlwaysCenter, isTrue);
      expect(restored.coverLyrics, NpCoverLyricsMode.two);
      // 第三十五批需求：主色取色开关往返保全
      expect(restored.useDominantColor, isFalse);
      expect(restored.miniBarEllipse, isTrue);
      // 第十九批需求：背景保持开关往返保全
      expect(restored.dominantColorKeepsBackground, isFalse);
      // 第十六批：'output'（媒体输出）已移除 —— 存档含 output 被过滤丢弃
      expect(restored.stripButtons, <String>['wiki', 'comments']);
    });

    test('脏数据回退默认值：空 map / 非法枚举 / 越界数值', () {
      final NpPlayerSettings fromEmpty = NpPlayerSettings.fromMap(
        <Object?, Object?>{},
      );
      expect(fromEmpty.displayMode, NpDisplayMode.both);
      // 需求：封面默认样式为方形圆角
      expect(fromEmpty.coverStyle, NpCoverStyle.rounded);
      // 需求：歌词默认字号 20px
      expect(fromEmpty.lyricFontSize, 20);
      expect(fromEmpty.lyricAlign, NpLyricAlign.left);
      // 第三十五批需求：主色取色默认开启
      expect(fromEmpty.useDominantColor, isTrue);
      // 第十九批需求：取色时不修改播放页背景 —— 默认开启（背景保持原设置）
      expect(fromEmpty.dominantColorKeepsBackground, isTrue);
      expect(fromEmpty.stripButtons, kStripButtonDefaults);

      final NpPlayerSettings fromGarbage = NpPlayerSettings.fromMap(
        <Object?, Object?>{
          'displayMode': 'not-a-mode',
          'coverStyle': '???',
          'coverScale': 99, // 已移除字段 → 旧键自然忽略
          'lyricFontSize': -5, // 越界 → clamp 到 12
          'yrcPlayed': 0xFF112233,
          'useDominantColor': 'nope', // 非布尔 → 回落默认开启
          'dominantColorKeepsBackground': 'nope', // 非布尔 → 回落默认开启
          'stripButtons': <String>['wiki', 'bogus-id', 'settings'],
        },
      );
      expect(fromGarbage.displayMode, NpDisplayMode.both);
      expect(fromGarbage.coverStyle, NpCoverStyle.rounded);
      // 第十八批：coverScale 已移除 —— 旧键读取不报错、不参与解析
      expect(fromGarbage.toMap().containsKey('coverScale'), isFalse);
      expect(fromGarbage.lyricFontSize, 12);
      expect(fromGarbage.yrcPlayed, const Color(0xFF112233));
      expect(fromGarbage.useDominantColor, isTrue);
      expect(fromGarbage.dominantColorKeepsBackground, isTrue);
      // 非法按钮 id 被过滤，合法项按传入顺序保留
      expect(fromGarbage.stripButtons, <String>['wiki', 'settings']);
    });

    test('旧值迁移：circle（已移除的圆形样式）回退方形圆角；'
        '已移除的 miniStyle 键自然忽略', () {
      final NpPlayerSettings migrated = NpPlayerSettings.fromMap(
        <Object?, Object?>{'coverStyle': 'circle', 'miniStyle': 'overlay'},
      );
      expect(migrated.coverStyle, NpCoverStyle.rounded);
      // miniStyle 已移除：旧值读取不报错，也不再回写
      expect(migrated.toMap().containsKey('miniStyle'), isFalse);
    });

    test('copyWith 局部更新不影响其他字段', () {
      const NpPlayerSettings base = NpPlayerSettings();
      final NpPlayerSettings updated = base.copyWith(
        bgBlur: 20,
        highlightPlayed: true,
      );
      expect(updated.bgBlur, 20);
      expect(updated.highlightPlayed, isTrue);
      expect(updated.displayMode, base.displayMode);
      expect(updated.lyricFontSize, base.lyricFontSize);
    });

    test('第十九批：取色背景保持开关 —— 默认开启，显式关闭后往返保留', () {
      // 默认：取色开启且背景保持（第十八批背景跟随主色行为不再默认生效）
      expect(NpPlayerSettings.defaults.dominantColorKeepsBackground, isTrue);
      // 旧档（无该键）：回落默认开启 —— 更新后背景回退为原设置
      final NpPlayerSettings legacy = NpPlayerSettings.fromMap(
        <Object?, Object?>{'_v': NpPlayerSettings.version},
      );
      expect(legacy.dominantColorKeepsBackground, isTrue);
      // 用户显式关闭（背景跟随主色）后往返保留
      final NpPlayerSettings off = legacy.copyWith(
        dominantColorKeepsBackground: false,
      );
      expect(
        NpPlayerSettings.fromMap(off.toMap()).dominantColorKeepsBackground,
        isFalse,
      );
    });

    test('旧版本数据（含已废弃字段）向前兼容', () {
      // 旧数据含已移除的 directShowLyrics / hidePlayerControls /
      // animationSpeed：解析应忽略未知字段不报错
      final NpPlayerSettings legacy = NpPlayerSettings.fromMap(
        <Object?, Object?>{
          '_v': 1,
          'displayMode': 'both',
          'directShowLyrics': false, // 已废弃字段
          'hidePlayerControls': true, // 已移除（需求）
          'animationSpeed': 1.6, // 已移除（需求）
        },
      );
      expect(legacy.displayMode, NpDisplayMode.both);
      expect(legacy.highlightPlayed, isFalse);
      // 第十三批需求：v1 旧档迁移到 v2 —— 封面页歌词默认升为两行
      expect(legacy.coverLyrics, NpCoverLyricsMode.two);
      // 需求（第二十批）：v1-v5 旧档统一升为 v6 默认 —— 淡出 40%
      expect(legacy.lyricFade, closeTo(0.4, 1e-9));
      // 模糊上限收敛到 1.5px，旧档（含 v2 的 1.0 倍率）升为默认 0 = 关闭
      expect(legacy.lyricBlur, 0);
      // 第十五批需求：v4 迁移 —— 「时刻保持居中」默认开启
      expect(legacy.lyricAlwaysCenter, isTrue);
    });

    test('v2 旧档迁移到 v6：淡出/模糊统一升为新默认，其余字段保留', () {
      final NpPlayerSettings v2 = NpPlayerSettings.fromMap(<Object?, Object?>{
        '_v': 2,
        'lyricFade': 0.6,
        'lyricBlur': 2.0, // v2 的倍率语义
        'coverLyrics': 'one',
      });
      // 需求（第二十批）：v6 迁移统一重置淡出/模糊为新默认
      //（淡出 40% / 模糊 0 = 关闭），用户可在设置中再自行调整
      expect(v2.lyricFade, closeTo(0.4, 1e-9));
      expect(v2.lyricBlur, 0);
      expect(v2.coverLyrics, NpCoverLyricsMode.one);
      // 迁移后写回即为当前版本
      expect(v2.toMap()['_v'], NpPlayerSettings.version);
    });

    test('v5 旧档迁移到 v6：淡出默认 40%/模糊上限 1.5px', () {
      final NpPlayerSettings v5 = NpPlayerSettings.fromMap(<Object?, Object?>{
        '_v': 5,
        'lyricFade': 1.0,
        'lyricBlur': 3.0, // v5 上限 3，v6 收敛到 1.5
      });
      expect(v5.lyricFade, closeTo(0.4, 1e-9));
      expect(v5.lyricBlur, 0);
      // v6 新档：用户自定义值保留（模糊越界值收敛到 1.5）
      final NpPlayerSettings v6 = NpPlayerSettings.fromMap(<Object?, Object?>{
        '_v': NpPlayerSettings.version,
        'lyricFade': 0.7,
        'lyricBlur': 3.0,
      });
      expect(v6.lyricFade, closeTo(0.7, 1e-9));
      expect(v6.lyricBlur, closeTo(1.5, 1e-9));
    });

    test('v4 迁移：时刻保持居中升为开启；v4 档保留用户显式关闭', () {
      // v3 及更早旧档：lyricAlwaysCenter 升为 true（第十五批需求）
      final NpPlayerSettings old = NpPlayerSettings.fromMap(<Object?, Object?>{
        '_v': 3,
        'lyricAlwaysCenter': false,
      });
      expect(old.lyricAlwaysCenter, isTrue);
      // v4 新档：用户显式关闭后保留关闭态
      final NpPlayerSettings current = NpPlayerSettings.fromMap(
        <Object?, Object?>{'_v': 4, 'lyricAlwaysCenter': false},
      );
      expect(current.lyricAlwaysCenter, isFalse);
    });

    test('v5 迁移：播放页始终亮屏升为开启；v5 档保留用户显式关闭', () {
      // v4 及更早旧档：playerKeepScreenOn 升为 true（第十六批需求）
      final NpPlayerSettings old = NpPlayerSettings.fromMap(<Object?, Object?>{
        '_v': 4,
        'playerKeepScreenOn': false,
      });
      expect(old.playerKeepScreenOn, isTrue);
      // v5 新档：用户显式关闭后保留关闭态
      final NpPlayerSettings current = NpPlayerSettings.fromMap(
        <Object?, Object?>{'_v': 5, 'playerKeepScreenOn': false},
      );
      expect(current.playerKeepScreenOn, isFalse);
      // 默认值即为开启
      expect(NpPlayerSettings.defaults.playerKeepScreenOn, isTrue);
    });

    test('stripButtons 顺序按 kStripButtonIds 规范化', () {
      // setStripButtons 的排序逻辑在 notifier 层；fromMap 侧校验
      // 未知 id 过滤与默认回填
      final NpPlayerSettings s = NpPlayerSettings.fromMap(<Object?, Object?>{
        'stripButtons': <String>['settings', 'wiki'],
      });
      // fromMap 不过滤顺序（保存时已规范化），仅过滤非法 id
      expect(s.stripButtons, <String>['settings', 'wiki']);
    });
  });
}
