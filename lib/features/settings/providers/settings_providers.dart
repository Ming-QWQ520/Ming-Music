/// 设置域状态管理：
///  - BackgroundProvider：背景系统（模糊封面 / 纯色渐变 / 本地图片）
///  - GlassMode：液态玻璃总开关（第三十六批 hobo 化：仅开/关，档固定 standard）
///  - DockGlassPreset + 磨砂/折射数值：底栏液态玻璃样式（完全仿照 hobo）
///  - ThemeMode：亮暗主题
///  - AudioQuality：网易云播放音质等级
///  - MusicFetchMode：音乐获取方式（重定向 / 按需，需求第二十九批）
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:prism_ui/prism_ui.dart' as pri;
import 'package:shared_preferences/shared_preferences.dart';

/// 本地存储键名由 core/storage/prefs_keys.dart 统一管理
/// （import 供本文件使用，export 供下游使用）
import '../../../core/storage/prefs_keys.dart';
export '../../../core/storage/prefs_keys.dart';

import '../../../core/widgets/app_notify.dart';
import '../domain/settings_models.dart';

/// 由 main.dart override 注入
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>(
      (Ref ref) => throw UnimplementedError('必须在 main.dart 中 override 注入'),
    );

// ---------------------------------------------------------------- background

final NotifierProvider<BackgroundNotifier, BackgroundConfig>
backgroundProvider = NotifierProvider<BackgroundNotifier, BackgroundConfig>(
  BackgroundNotifier.new,
);

class BackgroundNotifier extends Notifier<BackgroundConfig> {
  late SharedPreferences _prefs;

  @override
  BackgroundConfig build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final String? raw = _prefs.getString(PrefsKeys.background);
    if (raw != null) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, Object?>) {
          return BackgroundConfig.fromMap(decoded);
        }
      } catch (_) {
        // 脏数据 → 使用默认配置
      }
    }
    return BackgroundConfig.defaults;
  }

  void _commit(BackgroundConfig next) {
    state = next;
    _prefs.setString(PrefsKeys.background, jsonEncode(next.toMap()));
  }

  void setType(BackgroundType type) => _commit(state.copyWith(type: type));

  /// 从相册选择本地图片并持久化（temp 文件会被系统回收，必须拷贝）
  Future<void> pickImage() async {
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
      );
    } catch (_) {
      // Windows/Linux 桌面端 image_picker 无平台实现：明确告知而非静默失败
      AppNotify.show('当前平台暂不支持相册选图');
      return;
    }
    if (picked == null) return;
    final Directory docs = await getApplicationDocumentsDirectory();
    final Directory bgDir = Directory('${docs.path}/backgrounds');
    if (!bgDir.existsSync()) bgDir.createSync(recursive: true);
    final String target =
        '${bgDir.path}/bg_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(target);
    // 清理旧背景文件，避免空间膨胀
    final String? old = state.imagePath;
    if (old != null && File(old).existsSync()) {
      try {
        File(old).deleteSync();
      } catch (_) {}
    }
    _commit(state.copyWith(type: BackgroundType.image, imagePath: target));
  }

  void clearImage() {
    final String? old = state.imagePath;
    if (old != null && File(old).existsSync()) {
      try {
        File(old).deleteSync();
      } catch (_) {}
    }
    _commit(state.copyWith(clearImage: true, type: BackgroundType.blurCover));
  }
}

// ---------------------------------------------------------------- glass mode

/// 液态玻璃总开关（第三十六批 hobo 化：hobo「模糊效果」同语义 ——
/// 只剩开/关，渲染档固定 standard，折射质感由 dockGlass* 三项独立调节）
final NotifierProvider<GlassModeNotifier, GlassMode> glassModeProvider =
    NotifierProvider<GlassModeNotifier, GlassMode>(GlassModeNotifier.new);

class GlassModeNotifier extends Notifier<GlassMode> {
  late SharedPreferences _prefs;

  @override
  GlassMode build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return GlassModeX.fromName(_prefs.getString(PrefsKeys.glassPref));
  }

  /// 开关玻璃（hobo 的 blurEffects 语义）：开 → standard 档
  /// （旧存储为 ultra/标准档自动归一），关 → none。
  void setEnabled(bool enabled) {
    final GlassMode mode = enabled ? GlassMode.standard : GlassMode.none;
    state = mode;
    _prefs.setString(PrefsKeys.glassPref, mode.name);
  }

  /// 旧三档兼容入口（残留调用点逐步迁移）。
  void set(GlassMode mode) {
    setEnabled(mode != GlassMode.none);
  }
}

// ------------------------------------------------------ dock glass (hobo 化)

/// 底部导航坞玻璃样式（hobo 的 DockGlassPreset）：prism 磨砂 / crystal 清透。
/// 枚举直接用 prism_ui 的 `pri.DockGlassPreset`（与 hobo 同源）。
final NotifierProvider<DockGlassStyleNotifier, pri.DockGlassPreset>
dockGlassStyleProvider =
    NotifierProvider<DockGlassStyleNotifier, pri.DockGlassPreset>(
      DockGlassStyleNotifier.new,
    );

class DockGlassStyleNotifier extends Notifier<pri.DockGlassPreset> {
  late SharedPreferences _prefs;

  @override
  pri.DockGlassPreset build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final String? raw = _prefs.getString(PrefsKeys.dockGlassStyle);
    return raw == 'crystal'
        ? pri.DockGlassPreset.crystal
        : pri.DockGlassPreset.prism;
  }

  void set(pri.DockGlassPreset preset) {
    state = preset;
    _prefs.setString(PrefsKeys.dockGlassStyle, preset.name);
  }
}

/// 清透液态玻璃磨砂程度 [0,1]（hobo dockFrostAmount）
final NotifierProvider<DockFrostNotifier, double> dockFrostAmountProvider =
    NotifierProvider<DockFrostNotifier, double>(DockFrostNotifier.new);

class DockFrostNotifier extends Notifier<double> {
  late SharedPreferences _prefs;

  @override
  double build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return normalizeDockGlassAmount(
      _prefs.getDouble(PrefsKeys.dockFrostAmount) ?? kDefaultDockFrostAmount,
    );
  }

  void set(double value) {
    state = normalizeDockGlassAmount(value);
    _prefs.setDouble(PrefsKeys.dockFrostAmount, state);
  }
}

/// 清透液态玻璃折射强度 [0,1]（hobo dockRefractionAmount）
final NotifierProvider<DockRefractionNotifier, double>
dockRefractionAmountProvider = NotifierProvider<DockRefractionNotifier, double>(
  DockRefractionNotifier.new,
);

class DockRefractionNotifier extends Notifier<double> {
  late SharedPreferences _prefs;

  @override
  double build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return normalizeDockGlassAmount(
      _prefs.getDouble(PrefsKeys.dockRefractionAmount) ??
          kDefaultDockRefractionAmount,
    );
  }

  void set(double value) {
    state = normalizeDockGlassAmount(value);
    _prefs.setDouble(PrefsKeys.dockRefractionAmount, state);
  }
}

/// NavigationDock 直接消费的玻璃样式组合（hobo settings.navigationDockGlassStyle
/// 同语义）：crystal 档带 frost/refraction，prism 档回默认磨砂胶囊。
/// 玻璃总开关关闭时返回 null（dock 内部 `glass=false` 走实底）。
final Provider<pri.NavigationDockGlassStyle?> navigationDockGlassStyleProvider =
    Provider<pri.NavigationDockGlassStyle?>((Ref ref) {
      final bool glassOn = ref.watch(glassEnabledProvider);
      if (!glassOn) return null;
      final pri.DockGlassPreset preset = ref.watch(dockGlassStyleProvider);
      if (preset == pri.DockGlassPreset.crystal) {
        return pri.NavigationDockGlassStyle.crystal(
          frost: ref.watch(dockFrostAmountProvider),
          refraction: ref.watch(dockRefractionAmountProvider),
        );
      }
      return const pri.NavigationDockGlassStyle.prism();
    });

// ---------------------------------------------------------------- 我的页歌单排列

/// 我的页歌单排列方式（需求：宫格/列表切换，默认宫格，持久化）
final NotifierProvider<LibraryLayoutNotifier, LibraryPlaylistLayout>
libraryPlaylistLayoutProvider =
    NotifierProvider<LibraryLayoutNotifier, LibraryPlaylistLayout>(
      LibraryLayoutNotifier.new,
    );

class LibraryLayoutNotifier extends Notifier<LibraryPlaylistLayout> {
  late SharedPreferences _prefs;

  @override
  LibraryPlaylistLayout build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final String? raw = _prefs.getString(PrefsKeys.libraryPlaylistLayout);
    if (raw != null) {
      return LibraryPlaylistLayout.values.firstWhere(
        (LibraryPlaylistLayout v) => v.name == raw,
        orElse: () => LibraryPlaylistLayout.grid,
      );
    }
    return LibraryPlaylistLayout.grid; // 需求：默认宫格排序
  }

  void set(LibraryPlaylistLayout layout) {
    state = layout;
    _prefs.setString(PrefsKeys.libraryPlaylistLayout, layout.name);
  }

  void toggle() => set(
    state == LibraryPlaylistLayout.grid
        ? LibraryPlaylistLayout.list
        : LibraryPlaylistLayout.grid,
  );
}

/// 设备是否具备流畅运行液态玻璃的能力（异步探测，默认按支持处理）。
/// 仅作参考信息（设置页提示文案），不再自动降级 —— 三档由用户自选。
final FutureProvider<bool> deviceGlassCapableProvider = FutureProvider<bool>((
  Ref ref,
) async {
  try {
    if (!Platform.isAndroid) return true;
    final AndroidDeviceInfo info = await DeviceInfoPlugin().androidInfo;
    return info.version.sdkInt >= kGlassAutoMinSdk;
  } catch (_) {
    return true;
  }
});

/// 玻璃效果最终开关（UI 只读此值）：非关闭档即开启玻璃
final Provider<bool> glassEnabledProvider = Provider<bool>((Ref ref) {
  return ref.watch(glassModeProvider) != GlassMode.none;
});

// ---------------------------------------------------------------- theme

final NotifierProvider<ThemeModeNotifier, ThemeMode> themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  late SharedPreferences _prefs;

  @override
  ThemeMode build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final String? raw = _prefs.getString(PrefsKeys.themeMode);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        // 需求第二十九批：默认跟随系统（旧默认深色，已选过的用户不受影响）
        return ThemeMode.system;
    }
  }

  void set(ThemeMode mode) {
    state = mode;
    _prefs.setString(PrefsKeys.themeMode, mode.name);
  }
}

// ---------------------------------------------------------------- 音乐获取

/// 音乐获取方式（需求第二十九批，默认**按需**）：
///  - 按需 onDemand：播放时现取直链（/song/url/v1 JSON + expi≈20min），
///    临期自动重取热替换 —— 根治「播放一段时间后 URL 过期暂停」；
///  - 重定向 redirect：播放源直接指向 /song/url/v1/302 端点，
///    服务端 302 跳转真实音频，本地永不缓存直链。
final NotifierProvider<MusicFetchModeNotifier, MusicFetchMode>
musicFetchModeProvider =
    NotifierProvider<MusicFetchModeNotifier, MusicFetchMode>(
      MusicFetchModeNotifier.new,
    );

class MusicFetchModeNotifier extends Notifier<MusicFetchMode> {
  late SharedPreferences _prefs;

  @override
  MusicFetchMode build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return MusicFetchModeX.fromName(_prefs.getString(PrefsKeys.musicFetchMode));
  }

  void set(MusicFetchMode mode) {
    state = mode;
    _prefs.setString(PrefsKeys.musicFetchMode, mode.name);
  }
}

// ---------------------------------------------------------------- 同时播放

/// 允许与其他应用同时播放（需求第三十六批）：开启后忽略系统音频焦点
/// 打断事件 —— 刷抖音/使用网易云等其它应用发声时本应用不再被自动暂停；
/// 默认关闭保持标准焦点行为（被其它应用抢焦点时自动暂停）。
/// 实际生效点在 MingAudioHandler（构造时 handleInterruptions 关闭，
/// 改为自行监听打断事件并按本开关决定是否暂停）。
final NotifierProvider<AllowSimultaneousNotifier, bool>
allowSimultaneousPlaybackProvider =
    NotifierProvider<AllowSimultaneousNotifier, bool>(
      AllowSimultaneousNotifier.new,
    );

class AllowSimultaneousNotifier extends Notifier<bool> {
  late SharedPreferences _prefs;

  @override
  bool build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return _prefs.getBool(PrefsKeys.allowSimultaneousPlayback) ?? false;
  }

  void set(bool on) {
    state = on;
    _prefs.setBool(PrefsKeys.allowSimultaneousPlayback, on);
  }
}

// ---------------------------------------------------------------- audio quality

final NotifierProvider<AudioQualityNotifier, AudioQuality>
audioQualityProvider = NotifierProvider<AudioQualityNotifier, AudioQuality>(
  AudioQualityNotifier.new,
);

class AudioQualityNotifier extends Notifier<AudioQuality> {
  late SharedPreferences _prefs;

  @override
  AudioQuality build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return AudioQualityX.fromName(_prefs.getString(PrefsKeys.audioQuality));
  }

  void set(AudioQuality quality) {
    state = quality;
    _prefs.setString(PrefsKeys.audioQuality, quality.name);
  }
}

// ---------------------------------------------------------------- 边听边缓存 / 预加载

/// 边听边缓存（需求：默认开启，并非下载；缓存文件仅可在设置中清理）
final NotifierProvider<ListenCacheNotifier, bool> listenCacheProvider =
    NotifierProvider<ListenCacheNotifier, bool>(ListenCacheNotifier.new);

class ListenCacheNotifier extends Notifier<bool> {
  late SharedPreferences _prefs;

  @override
  bool build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return _prefs.getBool(PrefsKeys.listenCache) ?? true;
  }

  void set(bool on) {
    state = on;
    _prefs.setBool(PrefsKeys.listenCache, on);
  }
}

/// 预加载下一首（需求：默认开启；开启缓存时预下载，否则预热连接）
final NotifierProvider<PreloadNextNotifier, bool> preloadNextProvider =
    NotifierProvider<PreloadNextNotifier, bool>(PreloadNextNotifier.new);

class PreloadNextNotifier extends Notifier<bool> {
  late SharedPreferences _prefs;

  @override
  bool build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return _prefs.getBool(PrefsKeys.preloadNext) ?? true;
  }

  void set(bool on) {
    state = on;
    _prefs.setBool(PrefsKeys.preloadNext, on);
  }
}

// ---------------------------------------------------------------- LRU 缓存上限

/// LRU 缓存容量上限（字节）：需求「默认最大缓存 3GB，可在缓存音乐页
/// 自行更改最大缓存，也可关闭此功能（关闭走确认弹窗）」。
/// 纯持久化状态；与 SongCacheService 的同步由 player 层
/// cacheConfigSyncProvider 统一执行（避免循环依赖）。
final NotifierProvider<CacheLimitNotifier, int> cacheLimitProvider =
    NotifierProvider<CacheLimitNotifier, int>(CacheLimitNotifier.new);

class CacheLimitNotifier extends Notifier<int> {
  late SharedPreferences _prefs;

  @override
  int build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final int saved = _prefs.getInt(PrefsKeys.cacheMaxBytes) ?? 0;
    if (saved > 0) return saved;
    return 3 * 1024 * 1024 * 1024; // 默认 3GB（需求）
  }

  void set(int bytes) {
    // 下限 512MB，防止误设极小值导致频繁清理
    final int v = bytes < 512 * 1024 * 1024 ? 512 * 1024 * 1024 : bytes;
    state = v;
    _prefs.setInt(PrefsKeys.cacheMaxBytes, v);
  }
}

// ---------------------------------------------------------------- 应用图片背景

/// 应用图片背景配置（需求：除播放页面外的全局图片背景）：
/// enabled=false 时所有页面回退主题纯色底。
class AppBackgroundConfig {
  const AppBackgroundConfig({this.enabled = false, this.imagePath});

  static const AppBackgroundConfig defaults = AppBackgroundConfig();

  final bool enabled;
  final String? imagePath;

  Object get identityKey => '$enabled-${imagePath ?? 'none'}';

  Map<String, Object?> toMap() => <String, Object?>{
    'enabled': enabled,
    'imagePath': imagePath,
  };

  AppBackgroundConfig copyWith({bool? enabled, String? imagePath}) {
    return AppBackgroundConfig(
      enabled: enabled ?? this.enabled,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  static AppBackgroundConfig fromMap(Map<Object?, Object?> map) {
    return AppBackgroundConfig(
      enabled: map['enabled'] == true,
      imagePath: map['imagePath'] as String?,
    );
  }
}

final NotifierProvider<AppBackgroundNotifier, AppBackgroundConfig>
appBackgroundProvider =
    NotifierProvider<AppBackgroundNotifier, AppBackgroundConfig>(
      AppBackgroundNotifier.new,
    );

class AppBackgroundNotifier extends Notifier<AppBackgroundConfig> {
  late SharedPreferences _prefs;

  @override
  AppBackgroundConfig build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final String? raw = _prefs.getString(PrefsKeys.appBackground);
    if (raw != null) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, Object?>) {
          return AppBackgroundConfig.fromMap(decoded);
        }
      } catch (_) {
        // 脏数据 → 默认
      }
    }
    return AppBackgroundConfig.defaults;
  }

  void _commit(AppBackgroundConfig next) {
    state = next;
    _prefs.setString(PrefsKeys.appBackground, jsonEncode(next.toMap()));
  }

  /// 从相册选择图片并持久化（temp 文件会被系统回收，必须拷贝）
  Future<void> pickImage() async {
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
    } catch (_) {
      // Windows/Linux 桌面端 image_picker 无平台实现：明确告知而非静默失败
      AppNotify.show('当前平台暂不支持相册选图');
      return;
    }
    if (picked == null) return;
    final Directory docs = await getApplicationDocumentsDirectory();
    final Directory bgDir = Directory('${docs.path}/app_backgrounds');
    if (!bgDir.existsSync()) bgDir.createSync(recursive: true);
    final String target =
        '${bgDir.path}/app_bg_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(target);
    // 清理旧图避免空间膨胀
    final String? old = state.imagePath;
    if (old != null && File(old).existsSync()) {
      try {
        File(old).deleteSync();
      } catch (_) {}
    }
    _commit(AppBackgroundConfig(enabled: true, imagePath: target));
  }

  void setEnabled(bool on) => _commit(state.copyWith(enabled: on));

  void clear() {
    final String? old = state.imagePath;
    if (old != null && File(old).existsSync()) {
      try {
        File(old).deleteSync();
      } catch (_) {}
    }
    _commit(AppBackgroundConfig.defaults);
  }
}
