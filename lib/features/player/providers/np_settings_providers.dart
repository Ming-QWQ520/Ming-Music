/// 播放页自定义设置 provider：加载 / 持久化 / 局部更新。
library;

import 'dart:convert';
import 'dart:ui' show Color;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../settings/providers/settings_providers.dart';
import '../domain/np_settings.dart'
    show
        NpCoverLyricsMode,
        NpCoverStyle,
        NpDisplayMode,
        NpLyricAlign,
        NpPlayerSettings,
        kStripButtonDefaults,
        kStripButtonIds;

final NotifierProvider<NpSettingsNotifier, NpPlayerSettings>
npSettingsProvider = NotifierProvider<NpSettingsNotifier, NpPlayerSettings>(
  NpSettingsNotifier.new,
);

class NpSettingsNotifier extends Notifier<NpPlayerSettings> {
  @override
  NpPlayerSettings build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(PrefsKeys.npSettings);
    if (raw == null || raw.isEmpty) return NpPlayerSettings.defaults;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        // 需求（第二十一批）：设置默认值版本 v6 → v1 —— 存量设置的存储
        // 版本一次性降回 v1，重跑 v2~v6 全部默认值迁移（非活跃行淡出
        // 40%/模糊上限 1.5px/时刻保持居中/始终亮屏/封面歌词两行/方形
        // 圆角等），修复「默认值未生效」的历史存量。仅执行一次：迁移
        // 结果立即以 _v=6 回写，此后用户手动调整照常保留、不再被覆盖。
        if (!(prefs.getBool(PrefsKeys.npDefaultsReset) ?? false)) {
          prefs.setBool(PrefsKeys.npDefaultsReset, true);
          final Map<String, Object?> forced = Map<String, Object?>.of(decoded)
            ..['_v'] = 1;
          final NpPlayerSettings migrated = NpPlayerSettings.fromMap(forced);
          prefs.setString(PrefsKeys.npSettings, jsonEncode(migrated.toMap()));
          return migrated;
        }
        return NpPlayerSettings.fromMap(decoded);
      }
    } catch (_) {
      // 脏数据 → 默认值
    }
    return NpPlayerSettings.defaults;
  }

  void _commit(NpPlayerSettings next) {
    state = next;
    ref
        .read(sharedPreferencesProvider)
        .setString(PrefsKeys.npSettings, jsonEncode(next.toMap()));
  }

  void update(NpPlayerSettings Function(NpPlayerSettings) fn) =>
      _commit(fn(state));

  void setDisplayMode(NpDisplayMode mode) =>
      _commit(state.copyWith(displayMode: mode));

  void setCoverStyle(NpCoverStyle style) =>
      _commit(state.copyWith(coverStyle: style));

  // 第十八批需求：自定义封面大小/封面投影设置项移除 ——
  // setCoverScale/setCoverShadow 删除，旧持久化 JSON 键由 fromMap 自然忽略。

  /// Mini 播放条形状（需求第四十批）：经典圆角矩形 / 椭圆胶囊
  void setMiniBarEllipse(bool on) =>
      _commit(state.copyWith(miniBarEllipse: on));

  // 第三十五批需求：Mini 播放条样式设置已移除 —— 只保留经典条，
  // 历史 setMiniStyle 删除；旧持久化 JSON 中的 miniStyle 键由
  // fromMap 自然忽略。

  /// 封面主色取色（第三十五批需求：背景主色叠层 + 进度条主色）
  void setUseDominantColor(bool on) =>
      _commit(state.copyWith(useDominantColor: on));

  /// 取色时不修改播放页背景（第十九批需求）：默认开启 = 背景保持
  /// 用户设置的模糊封面/流体/图片；关闭 = 背景即封面主色渐变
  void setDominantColorKeepsBackground(bool on) =>
      _commit(state.copyWith(dominantColorKeepsBackground: on));

  // 第十二批需求：Mini 条颜色/透明度设置项已移除（底板统一无色玻璃），
  // 历史 setMiniColor / setMiniTransparency 一并删除；旧持久化 JSON
  // 中的 miniColor / miniTransparency 键由 fromMap 自然忽略。

  /// 播放页始终亮屏（需求：设置中可开启）
  void setPlayerKeepScreenOn(bool on) =>
      _commit(state.copyWith(playerKeepScreenOn: on));

  void setBgBlur(double px) => _commit(state.copyWith(bgBlur: px.clamp(0, 40)));

  void setBgDim(double pct) =>
      _commit(state.copyWith(bgDim: pct.clamp(0, 100)));

  void setLyricFontSize(double px) =>
      _commit(state.copyWith(lyricFontSize: px.clamp(12, 40)));

  void setLyricLineGap(double px) =>
      _commit(state.copyWith(lyricLineGap: px.clamp(8, 48)));

  void setLyricAlign(NpLyricAlign align) =>
      _commit(state.copyWith(lyricAlign: align));

  void setShowTranslation(bool show) =>
      _commit(state.copyWith(showTranslation: show));

  void setLyricFade(double v) =>
      _commit(state.copyWith(lyricFade: v.clamp(0, 1)));

  void setLyricBlur(double px) =>
      _commit(state.copyWith(lyricBlur: px.clamp(0, 1.5)));

  void setYrcColors(Color played, Color unplayed) =>
      _commit(state.copyWith(yrcPlayed: played, yrcUnplayed: unplayed));

  void setHighlightPlayed(bool on) =>
      _commit(state.copyWith(highlightPlayed: on));

  void setLyricAlwaysCenter(bool on) =>
      _commit(state.copyWith(lyricAlwaysCenter: on));

  /// 歌词页顶部歌曲信息条开关（第三十八批需求：设置中可开关显示）
  void setShowLyricsHeader(bool on) =>
      _commit(state.copyWith(showLyricsHeader: on));

  void setCoverLyrics(NpCoverLyricsMode mode) =>
      _commit(state.copyWith(coverLyrics: mode));

  // 第十五批需求：红心动效已整体移除（模型字段/设置项/播放页动效），
  // 历史 setHeartEffect 删除；旧持久化 JSON 中的 heartEffect 键由
  // fromMap 自然忽略。

  void setShowMvBadge(bool on) => _commit(state.copyWith(showMvBadge: on));

  /// 底部功能条按钮显隐与顺序（需求：预览从左到右可拖动自定义）——
  /// 持久化保留用户拖动后的顺序（不再按 kStripButtonIds 重排），
  /// 仅过滤非法 id 与去重；全空时回退默认集合。
  void setStripButtons(List<String> enabled) {
    final List<String> ordered = <String>[];
    for (final String id in enabled) {
      if (kStripButtonIds.contains(id) && !ordered.contains(id)) {
        ordered.add(id);
      }
    }
    _commit(
      state.copyWith(
        stripButtons: ordered.isEmpty
            ? List<String>.of(kStripButtonDefaults)
            : ordered,
      ),
    );
  }

  void reset() => _commit(NpPlayerSettings.defaults);

  /// 歌词设置恢复默认（需求：仅重置歌词相关字段——字号/行距/对齐/翻译/
  /// 居中/淡出/模糊/高亮/逐字颜色/顶部信息条/封面歌词；播放页显示模式、
  /// 背景与播放条形状等其它设置不受影响）。
  void resetLyrics() => _commit(
        state.copyWith(
          lyricFontSize: NpPlayerSettings.defaults.lyricFontSize,
          lyricLineGap: NpPlayerSettings.defaults.lyricLineGap,
          lyricAlign: NpPlayerSettings.defaults.lyricAlign,
          showTranslation: NpPlayerSettings.defaults.showTranslation,
          lyricAlwaysCenter: NpPlayerSettings.defaults.lyricAlwaysCenter,
          lyricFade: NpPlayerSettings.defaults.lyricFade,
          lyricBlur: NpPlayerSettings.defaults.lyricBlur,
          highlightPlayed: NpPlayerSettings.defaults.highlightPlayed,
          yrcPlayed: NpPlayerSettings.defaults.yrcPlayed,
          yrcUnplayed: NpPlayerSettings.defaults.yrcUnplayed,
          showLyricsHeader: NpPlayerSettings.defaults.showLyricsHeader,
          coverLyrics: NpPlayerSettings.defaults.coverLyrics,
        ),
      );
}
