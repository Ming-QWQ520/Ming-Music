/// 播放页自定义设置（参考 Zephyr-Music PlayerSettings）：
///
///  - 显示模式（双列/仅封面/仅歌词）；
///  - 封面样式（黑胶/圆角方形/圆形）+ 缩放 + 阴影；
///  - 背景模糊/变暗强度；
///  - 歌词排版（字号/行距/对齐/翻译/淡出/模糊）与逐字着色；
///  - 视图切换固定直显当前歌词（不再作为设置项）。
///
/// 持久化为单一 JSON key（PrefsKeys.npSettings），带版本号迁移
/// （仿 Zephyr rnp-settings + SETTINGS_VERSION）。
library;

import 'dart:ui' show Color;

/// 播放页显示模式
enum NpDisplayMode {
  /// 平板：双列（封面+歌词）；手机：封面⇄歌词可切换
  both,

  /// 锁定仅封面
  cover,

  /// 锁定仅歌词
  lyrics,
}

extension NpDisplayModeX on NpDisplayMode {
  String get label => switch (this) {
    NpDisplayMode.both => '自适应',
    NpDisplayMode.cover => '仅封面',
    NpDisplayMode.lyrics => '仅歌词',
  };
}

/// 封面样式（需求：只保留「正方形」与「正方形带圆角」，圆形/黑胶
/// 等其它样式全部移除；默认为方形圆角）
enum NpCoverStyle { square, rounded }

extension NpCoverStyleX on NpCoverStyle {
  String get label => switch (this) {
    NpCoverStyle.square => '正方形',
    NpCoverStyle.rounded => '方形圆角',
  };
}

/// 歌词水平对齐
enum NpLyricAlign { left, center }

extension NpLyricAlignX on NpLyricAlign {
  String get label => switch (this) {
    NpLyricAlign.left => '左对齐',
    NpLyricAlign.center => '居中',
  };
}

/// 封面页歌词显示行数（需求：借鉴 kgka_Music_hl 封面页，默认一行）
enum NpCoverLyricsMode { none, one, two }

extension NpCoverLyricsModeX on NpCoverLyricsMode {
  String get label => switch (this) {
    NpCoverLyricsMode.none => '关闭',
    NpCoverLyricsMode.one => '一行',
    NpCoverLyricsMode.two => '两行',
  };
}

/// 底部功能条按钮 id（「播放页底部功能自定义」面板可勾选显隐 +
/// 拖动自定义顺序）。需求：新增「音量条」按键 —— 勾选后播放页底部
/// 只保留音量条与设置键（音量条在设置键左侧，样式与进度条一致）。
const List<String> kStripButtonIds = <String>[
  'volume', // 音量条（勾选后独占模式：音量条 + 设置）
  // 需求（第十六批）：媒体输出 'output' 整体移除 —— 历史存档含 'output'
  // 的列表在反序列化时被 where 过滤丢弃。
  'similar', // 相似歌曲
  'wiki', // 歌词百科
  'download', // 下载
  'comments', // 评论
  'settings', // 设置
];

const List<String> kStripButtonDefaults = <String>[
  'similar',
  'wiki',
  'settings',
];

String stripButtonLabel(String id) => switch (id) {
  'volume' => '音量条',
  // 需求（第十六批）：媒体输出 'output' 移除
  'similar' => '相似歌曲',
  'wiki' => '歌词百科',
  'download' => '下载',
  'comments' => '评论',
  'settings' => '设置',
  _ => id,
};

class NpPlayerSettings {
  const NpPlayerSettings({
    this.displayMode = NpDisplayMode.both,
    // 需求：封面默认样式为方形圆角
    this.coverStyle = NpCoverStyle.rounded,
    this.bgBlur = 25,
    this.bgDim = 75,
    // 需求：歌词默认字号 20px
    this.lyricFontSize = 20,
    this.lyricLineGap = 14,
    this.lyricAlign = NpLyricAlign.left,
    this.showTranslation = true,
    // 第十四批需求：非活跃行效果改统一强度（不再按行距辐射渐暗，
    // 用户反馈「以当前播放行向外辐射从亮变暗观感不好」）——
    // 需求（第二十批）：非活跃行淡出默认 40%（旧默认 1.0）
    this.lyricFade = 0.40,
    this.lyricBlur = 0,
    this.yrcPlayed = const Color(0xFFFFFFFF),
    this.yrcUnplayed = const Color(0x66FFFFFF),
    this.highlightPlayed = false,
    // 第十五批需求：「时刻保持居中」默认开启
    this.lyricAlwaysCenter = true,
    // 第三十八批需求：歌词页顶部歌曲信息条可在设置中开关显示（默认开启）
    this.showLyricsHeader = true,
    // 第十三批需求：封面页歌词预览默认两行（旧默认一行）
    this.coverLyrics = NpCoverLyricsMode.two,
    this.showMvBadge = true,
    // 第十六批需求：播放页始终亮屏默认开启（旧档统一升为开启）
    this.playerKeepScreenOn = true,
    // 第三十五批需求：封面主色取色 —— 主色用作进度条已播段颜色，
    // 默认开启，可在设置中关闭
    this.useDominantColor = true,
    // 第十九批需求：取色时不修改播放页背景 —— 默认开启 = 背景保持
    // 用户设置的模糊封面/流体/图片；关闭 = 背景即封面主色渐变
    this.dominantColorKeepsBackground = true,
    // 需求（第四十批）：Mini 播放条形状 —— 经典（圆角矩形）/ 椭圆（胶囊），
    // 默认经典；旧档 miniStyle 键读取时自然忽略
    this.miniBarEllipse = false,
    // 第三十五批需求：Mini 播放条样式设置已移除 —— 只保留经典条，
    // 悬浮导航坞上方（旧档 miniStyle 键读取时自然忽略）
    this.stripButtons = kStripButtonDefaults,
  });

  static const int version = 6;

  static const NpPlayerSettings defaults = NpPlayerSettings();

  // ---- 显示 ----

  /// 显示模式（平板双列 / 锁定单视图）
  final NpDisplayMode displayMode;

  // ---- 封面 ----

  /// 封面样式
  final NpCoverStyle coverStyle;

  // 第十八批需求：自定义封面大小与封面投影设置项已移除 ——
  // 封面固定 110%（kCoverScale，见 widgets/cover_art_view.dart）、
  // 投影恒开；旧档存的 coverScale/coverShadow 键读取时自然忽略。

  // ---- 背景 ----

  /// 背景模糊强度 px（0 - 40；需求默认 25）
  final double bgBlur;

  /// 背景变暗 %（0 - 100；需求默认 75）
  final double bgDim;

  // ---- 歌词 ----

  /// 歌词字号 px（12 - 40）
  final double lyricFontSize;

  /// 行距 px（8 - 48）
  final double lyricLineGap;

  /// 当前行对齐
  final NpLyricAlign lyricAlign;

  /// 显示翻译副行
  final bool showTranslation;

  /// 非活跃行淡出强度（0 - 1；默认 0.40 = 40%，需求第二十批；
  /// 作为边界扩散模糊/边缘减淡的强度系数，基线压暗恒定不随滑杆变化）
  final double lyricFade;

  /// 非活跃行模糊强度 px（0 - 1.5；0 = 关闭，Zephyr 默认；
  /// 需求第二十批：模糊最高 px 从 3 收敛到 1.5）
  final double lyricBlur;

  /// 逐字已唱颜色
  final Color yrcPlayed;

  /// 逐字未唱颜色
  final Color yrcUnplayed;

  /// 高亮已播放歌词（关 = 只高亮当前播放行/字，已播放行不高亮；开 = 经典卡拉OK）
  final bool highlightPlayed;

  /// 歌词「时刻保持居中」（需求：并非无法拖动，而是让当前行始终位于可视区
  /// 中部；歌曲开头/结尾行不贴顶/贴底。拖动浏览不受影响，松手后恢复跟随）
  final bool lyricAlwaysCenter;

  /// 歌词页顶部歌曲信息条（第三十八批需求）：设置中可开关显示；
  /// 信息条左右滑动可切换上一首/下一首封面
  final bool showLyricsHeader;

  /// 封面页歌词（需求：借鉴 kgka_Music_hl —— 封面下方显示当前行歌词，
  /// 可选 一行/两行；第十三批起默认两行）
  final NpCoverLyricsMode coverLyrics;

  /// MV 徽标开关（需求：播放页歌名旁 MV 胶囊可开关显示，默认开启）
  final bool showMvBadge;

  /// 播放页始终亮屏（需求：设置中可开启，进入播放页保持屏幕常亮）
  final bool playerKeepScreenOn;

  /// 封面主色取色（第三十五批需求）：开启后从当前歌曲封面提取主色，
  /// 用作进度条已播段颜色；背景是否跟随主色由
  /// [dominantColorKeepsBackground] 决定；关闭后回落白系
  final bool useDominantColor;

  /// 取色时不修改播放页背景（第十九批需求）：
  ///  - 默认 true：播放页背景保持用户设置的模糊封面/流体/图片，
  ///    主色仅用于进度条已播段与主色渐变叠层（第三十五批观感）；
  ///  - false：背景本身即封面主色的纵向渐变（第十八批行为）。
  final bool dominantColorKeepsBackground;

  /// Mini 播放条形状（需求第四十批）：false = 经典圆角矩形，
  /// true = 椭圆胶囊（圆角 = 条高一半）
  final bool miniBarEllipse;

  /// 播放页底部功能条按钮（有序 id 列表，来自 kStripButtonIds）
  final List<String> stripButtons;

  NpPlayerSettings copyWith({
    NpDisplayMode? displayMode,
    NpCoverStyle? coverStyle,
    double? bgBlur,
    double? bgDim,
    double? lyricFontSize,
    double? lyricLineGap,
    NpLyricAlign? lyricAlign,
    bool? showTranslation,
    double? lyricFade,
    double? lyricBlur,
    Color? yrcPlayed,
    Color? yrcUnplayed,
    bool? highlightPlayed,
    bool? lyricAlwaysCenter,
    bool? showLyricsHeader,
    NpCoverLyricsMode? coverLyrics,
    bool? showMvBadge,
    bool? playerKeepScreenOn,
    bool? useDominantColor,
    bool? dominantColorKeepsBackground,
    bool? miniBarEllipse,
    List<String>? stripButtons,
  }) {
    return NpPlayerSettings(
      displayMode: displayMode ?? this.displayMode,
      coverStyle: coverStyle ?? this.coverStyle,
      bgBlur: bgBlur ?? this.bgBlur,
      bgDim: bgDim ?? this.bgDim,
      lyricFontSize: lyricFontSize ?? this.lyricFontSize,
      lyricLineGap: lyricLineGap ?? this.lyricLineGap,
      lyricAlign: lyricAlign ?? this.lyricAlign,
      showTranslation: showTranslation ?? this.showTranslation,
      lyricFade: lyricFade ?? this.lyricFade,
      lyricBlur: lyricBlur ?? this.lyricBlur,
      yrcPlayed: yrcPlayed ?? this.yrcPlayed,
      yrcUnplayed: yrcUnplayed ?? this.yrcUnplayed,
      highlightPlayed: highlightPlayed ?? this.highlightPlayed,
      lyricAlwaysCenter: lyricAlwaysCenter ?? this.lyricAlwaysCenter,
      showLyricsHeader: showLyricsHeader ?? this.showLyricsHeader,
      coverLyrics: coverLyrics ?? this.coverLyrics,
      showMvBadge: showMvBadge ?? this.showMvBadge,
      playerKeepScreenOn: playerKeepScreenOn ?? this.playerKeepScreenOn,
      useDominantColor: useDominantColor ?? this.useDominantColor,
      dominantColorKeepsBackground:
          dominantColorKeepsBackground ?? this.dominantColorKeepsBackground,
      miniBarEllipse: miniBarEllipse ?? this.miniBarEllipse,
      stripButtons: stripButtons ?? this.stripButtons,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    '_v': version,
    'displayMode': displayMode.name,
    'coverStyle': coverStyle.name,
    'bgBlur': bgBlur,
    'bgDim': bgDim,
    'lyricFontSize': lyricFontSize,
    'lyricLineGap': lyricLineGap,
    'lyricAlign': lyricAlign.name,
    'showTranslation': showTranslation,
    'lyricFade': lyricFade,
    'lyricBlur': lyricBlur,
    'yrcPlayed': yrcPlayed.toARGB32(),
    'yrcUnplayed': yrcUnplayed.toARGB32(),
    'highlightPlayed': highlightPlayed,
    'lyricAlwaysCenter': lyricAlwaysCenter,
    'showLyricsHeader': showLyricsHeader,
    'coverLyrics': coverLyrics.name,
    'showMvBadge': showMvBadge,
    'playerKeepScreenOn': playerKeepScreenOn,
    'useDominantColor': useDominantColor,
    'miniBarEllipse': miniBarEllipse,
    'dominantColorKeepsBackground': dominantColorKeepsBackground,
    'stripButtons': stripButtons,
  };

  factory NpPlayerSettings.fromMap(Map<Object?, Object?> map) {
    double clampD(Object? v, double min, double max, double fallback) {
      if (v is num) return (v.toDouble()).clamp(min, max);
      return fallback;
    }

    Color colorOf(Object? v, Color fallback) => v is int ? Color(v) : fallback;

    final List<String> strip =
        (map['stripButtons'] as List<Object?>?)
            ?.whereType<String>()
            .where((String id) => kStripButtonIds.contains(id))
            .toList() ??
        List<String>.of(kStripButtonDefaults);

    // 版本迁移（v2，第十三批需求）：
    //  - 非活跃行淡出/模糊改用 Zephyr（RNP）按行距公式，旧档统一升到
    //    新标准（淡出 1.0 / 模糊倍率 1.0），用户后续可再自行调整；
    //  - 封面页歌词预览默认从一行升为两行（旧档存的 'one' 升级）。
    // 版本迁移（v3，第十四批需求）：
    //  - 非活跃行效果改统一强度（不再按行距辐射渐暗）；模糊由倍率
    //    改为直接 px 且默认关闭（Zephyr 默认 lyricBlur=0），旧档
    //    （含 v2 的 1.0 倍率）统一升为 0，需要时可在设置中重开。
    // 版本迁移（v4，第十五批需求）：
    //  - 「时刻保持居中」默认开启（旧档未开启的用户升为开启，
    //    升级后可再自行关闭）；红心动效设置项已移除，旧键自然忽略。
    // 版本迁移（v5，第十六批需求）：
    //  - 播放页始终亮屏默认开启（旧档未开启的用户升为开启，
    //    升级后可再自行关闭）。
    // 版本迁移（v6，第二十批需求）：
    //  - 非活跃行淡出默认 40%、模糊上限收敛到 1.5px —— 旧档两值
    //    统一升为新默认，用户可在设置中再自行调整。
    final int storedVersion = (map['_v'] as num?)?.toInt() ?? 1;
    final bool migrateToV2 = storedVersion < 2;
    final bool migrateToV4 = storedVersion < 4;
    final bool migrateToV5 = storedVersion < 5;
    final bool migrateToV6 = storedVersion < 6;

    return NpPlayerSettings(
      displayMode: NpDisplayMode.values.firstWhere(
        (NpDisplayMode m) => m.name == map['displayMode'],
        orElse: () => NpDisplayMode.both,
      ),
      // 版本迁移（需求：封面只保留正方形/方形圆角）——
      // 历史 circle（圆形）/黑胶等旧值统一回退方形圆角；
      // 第十八批：coverScale/coverShadow 设置项移除，旧键自然忽略
      coverStyle: switch (map['coverStyle']) {
        'square' => NpCoverStyle.square,
        'rounded' => NpCoverStyle.rounded,
        _ => NpCoverStyle.rounded,
      },
      bgBlur: clampD(map['bgBlur'], 0, 40, defaults.bgBlur),
      bgDim: clampD(map['bgDim'], 0, 100, defaults.bgDim),
      lyricFontSize: clampD(
        map['lyricFontSize'],
        12,
        40,
        defaults.lyricFontSize,
      ),
      lyricLineGap: clampD(map['lyricLineGap'], 8, 48, defaults.lyricLineGap),
      lyricAlign: NpLyricAlign.values.firstWhere(
        (NpLyricAlign a) => a.name == map['lyricAlign'],
        orElse: () => NpLyricAlign.left,
      ),
      showTranslation: map['showTranslation'] is bool
          ? map['showTranslation']! as bool
          : defaults.showTranslation,
      // v6：淡出默认 40%/模糊上限 1.5px（第二十批需求），旧档统一升为新默认
      lyricFade: migrateToV6
          ? defaults.lyricFade
          : clampD(map['lyricFade'], 0, 1, defaults.lyricFade),
      lyricBlur: migrateToV6
          ? defaults.lyricBlur
          : clampD(map['lyricBlur'], 0, 1.5, defaults.lyricBlur),
      yrcPlayed: colorOf(map['yrcPlayed'], defaults.yrcPlayed),
      yrcUnplayed: colorOf(map['yrcUnplayed'], defaults.yrcUnplayed),
      highlightPlayed: map['highlightPlayed'] == true,
      lyricAlwaysCenter: migrateToV4 || map['lyricAlwaysCenter'] == true,
      // 第三十八批需求：顶部歌曲信息条开关（旧档无键回默认开启）
      showLyricsHeader: map['showLyricsHeader'] is bool
          ? map['showLyricsHeader']! as bool
          : defaults.showLyricsHeader,
      // 需求（第四十批）：播放条形状 —— 旧档缺省回落经典
      miniBarEllipse: map['miniBarEllipse'] is bool
          ? map['miniBarEllipse']! as bool
          : defaults.miniBarEllipse,
      coverLyrics: migrateToV2
          ? NpCoverLyricsMode.two
          : NpCoverLyricsMode.values.firstWhere(
              (NpCoverLyricsMode m) => m.name == map['coverLyrics'],
              orElse: () => defaults.coverLyrics,
            ),
      // 第十五批需求：heartEffect（红心动效）字段已移除，旧档键自然忽略
      showMvBadge: map['showMvBadge'] is bool
          ? map['showMvBadge']! as bool
          : defaults.showMvBadge,
      // v5 迁移：始终亮屏默认开启；v5 新档保留用户显式关闭态
      playerKeepScreenOn: migrateToV5 || map['playerKeepScreenOn'] == true,
      // Mini 播放条样式设置已移除（第三十五批需求）：旧档 'miniStyle'
      // 键自然忽略，一律渲染经典条
      useDominantColor: map['useDominantColor'] is bool
          ? map['useDominantColor']! as bool
          : defaults.useDominantColor,
      // 第十九批需求：取色时不修改播放页背景（默认开启 = 背景保持原设置）
      dominantColorKeepsBackground: map['dominantColorKeepsBackground'] is bool
          ? map['dominantColorKeepsBackground']! as bool
          : defaults.dominantColorKeepsBackground,
      stripButtons: strip.isEmpty
          ? List<String>.of(kStripButtonDefaults)
          : strip,
    );
  }

  /// 供 AnimatedSwitcher / 测试断言使用
  Object get identityKey => toMap().toString();
}
