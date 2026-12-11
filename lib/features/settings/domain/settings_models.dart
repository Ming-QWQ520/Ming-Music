/// 设置域模型：背景系统配置 / 液态玻璃偏好 / 网易云音质等级。
library;

/// 背景系统类型（需求：播放页去除纯色渐变，改为流体背景）
enum BackgroundType { blurCover, fluid, image }

/// 背景系统配置（持久化到 SharedPreferences）
class BackgroundConfig {
  const BackgroundConfig({
    this.type = BackgroundType.blurCover,
    this.gradientIndex = 0,
    this.imagePath,
  });

  static const BackgroundConfig defaults = BackgroundConfig();

  final BackgroundType type;

  /// 渐变预设下标（kGradientPresets）
  final int gradientIndex;

  /// 自定义背景图片的持久化文件路径
  final String? imagePath;

  /// 用于 AnimatedSwitcher 的 ValueKey：任一维度变化即触发平滑过渡
  Object get identityKey => switch (type) {
        BackgroundType.blurCover => 'blurCover',
        BackgroundType.fluid => 'fluid',
        BackgroundType.image => 'image-${imagePath ?? 'none'}',
      };

  BackgroundConfig copyWith({
    BackgroundType? type,
    int? gradientIndex,
    String? imagePath,
    bool clearImage = false,
  }) {
    return BackgroundConfig(
      type: type ?? this.type,
      gradientIndex: gradientIndex ?? this.gradientIndex,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        'type': type.name,
        'gradientIndex': gradientIndex,
        'imagePath': imagePath,
      };

  factory BackgroundConfig.fromMap(Map<Object?, Object?> map) {
    final String typeName = map['type'] as String? ?? 'blurCover';
    return BackgroundConfig(
      // 需求：纯色渐变已移除 —— 历史 gradient 值统一迁移为流体背景
      type: switch (typeName) {
        'blurCover' => BackgroundType.blurCover,
        'image' => BackgroundType.image,
        _ => BackgroundType.fluid,
      },
      gradientIndex: map['gradientIndex'] as int? ?? 0,
      imagePath: map['imagePath'] as String?,
    );
  }
}

/// 液态玻璃总开关（第三十六批 hobo 化：与 hobo 项目「模糊效果」同语义）。
///
/// hobo 的玻璃体系只有「开/关」一个布尔（PrismApp.liquidGlass 固定标准档，
/// 注释原话「液态玻璃固定标准档，不再让用户分级」）；折射质感由底栏玻璃
/// 样式（[DockGlassPreset] + 磨砂/折射数值）独立调节，不再依赖渲染档位。
/// 本枚举仅为兼容旧存储保留 —— [GlassModeX.fromName] 会把旧「标准/极致」
/// 两个开启档都归一为 [standard]，写入路径不再产出 [ultra]。
enum GlassMode { none, standard, ultra }

extension GlassModeX on GlassMode {
  String get label => switch (this) {
        GlassMode.none => '关闭',
        GlassMode.standard => '开启',
        GlassMode.ultra => '开启',
      };

  /// 旧档迁移（第三十二批前为 auto/on/off）：
  /// auto/on 原本开玻璃 → 迁移为标准档；off → 关闭。
  static GlassMode fromName(String? name) {
    switch (name) {
      case 'auto': // 旧档（跟随设备能力，支持时即开启）兼容
      case 'on': // 旧档（手动开启）兼容
      case 'standard':
      case 'ultra': // 第三十六批：ultra 档废弃，hobo 固定标准档
        return GlassMode.standard;
      case 'off': // 旧档（手动关闭）兼容
      case 'none':
        return GlassMode.none;
      default:
        // 需求（第十六批）：默认开启液态玻璃效果，使用 Prism 磨砂效果
        //（hobo 化后渲染档固定 standard；此前默认关闭）。用户显式选择
        // 「关闭」时存档为 'none'，不会被本默认覆盖。
        return GlassMode.standard;
    }
  }
}

/// 底部导航坞玻璃样式枚举直接用 prism_ui 的 `DockGlassPreset`
///（packages/prism_ui/lib/navigation_dock.dart，prism 磨砂 / crystal 清透）——
/// 第三十六批 hobo 化：与 hobo 同源同一枚举，不再自建副本。

/// 清透液态玻璃底栏默认参数（hobo 同款：0% 磨砂 + 100% 折射）。
const double kDefaultDockFrostAmount = 0.0;
const double kDefaultDockRefractionAmount = 1.0;

/// 将底栏磨砂/折射比例规范到 `[0.0, 1.0]` 并消除浮点尾差（hobo 同款）。
double normalizeDockGlassAmount(double? value) {
  if (value == null || !value.isFinite) return 0.0;
  final double clamped = value.clamp(0.0, 1.0).toDouble();
  return (clamped * 100).round() / 100;
}

/// 我的页歌单排列方式（需求：宫格/列表可切换，默认宫格；
/// 宫格下收藏的歌单不显示收起/弹出栏，直接续排在最后一个创建的歌单下方）
enum LibraryPlaylistLayout { grid, list }

extension LibraryPlaylistLayoutX on LibraryPlaylistLayout {
  String get label => switch (this) {
        LibraryPlaylistLayout.grid => '宫格',
        LibraryPlaylistLayout.list => '列表',
      };
}

/// 玻璃效果标准档的最低降级判定阈值（仅用于低端机能力探测）。
///
/// 需求修复（荣耀 LRA-AL00 / Android 10 实测）：旧值 31 (Android 12) 使
/// Android 10 设备全部降级为 0.88+ 高不透明实底 —— 底部导航栏与经典
/// Mini 条"不透明、周围黑边"。本应用已强制 Skia+GLES 渲染路径，且
/// BackdropFilter 仅用于导航栏/Mini 条/底部 Sheet（性能红线内），
/// RenderEffect 缺失时 Skia 仍可软件路径执行（模糊半径 ≤ 22 无可感知
/// 掉帧）。阈值下调到 27（Android 8.1）。
const int kGlassAutoMinSdk = 27;

/// 音乐获取方式（需求第二十九批：根治播放直链过期导致的暂停）：
///
///  - [onDemand] 按需（**默认**）：播放时现取播放直链 —— /song/url/v1
///    返回 JSON（data[].url + expi 过期秒数，官方约 20 分钟）。客户端
///    记录每条直链的获取时间，临期自动重取并原位热替换，直链永远新鲜；
///  - [redirectOnly] 重定向：播放源直接指向 /song/url/v1/302 端点（单 id），
///    由服务端 302 跳转到真实音频地址 —— 端点本身永不过期，本地不再
///    缓存直链、不预解析整队（VIP 试听行为交由服务端 302 决定）。
///
/// 需求第三十一批（逆向 MingMusic Release APK v0.1.0+2003 百分百还原）：
/// 枚举值名以 Release 产物为准 `redirectOnly`（libapp.so 字符串取证
/// `get:redirectOnly`）；[MusicFetchModeX.fromName] 兼容旧档 'redirect'
/// （改名前持久化的存量设置仍可还原为重定向模式）。
enum MusicFetchMode { redirectOnly, onDemand }

extension MusicFetchModeX on MusicFetchMode {
  String get label => switch (this) {
        MusicFetchMode.redirectOnly => '重定向',
        MusicFetchMode.onDemand => '按需',
      };

  static MusicFetchMode fromName(String? name) {
    switch (name) {
      case 'redirect': // 旧档值名（redirectOnly 改名前）兼容
      case 'redirectOnly':
        return MusicFetchMode.redirectOnly;
      case 'onDemand':
        return MusicFetchMode.onDemand;
      default:
        return MusicFetchMode.onDemand; // 需求：默认按需
    }
  }
}

/// 网易云播放音质等级（对应 /song/url/v1 的 level 参数）。
///
/// 需求（songurl.txt）：新增高清臻音 / 杜比全景声 / 臻音全景声 /
/// 超清母带 / 沉浸环绕声 / Hi-Res 六档 —— 与官方档位全量对齐：
/// standard / higher / exhigh / lossless / hires / jyeffect / dolby /
/// vivid / jymaster / sky。枚举顺序沿用「低 → 高、旧档在前」，
/// 反序列化按 name 匹配（历史存档不受新增档位影响）。
enum AudioQuality {
  standard,
  higher,
  exhigh,
  lossless,
  hires,
  jyeffect,
  dolby,
  vivid,
  jymaster,
  sky,
}

extension AudioQualityX on AudioQuality {
  /// 选择面板/更多菜单的完整展示名
  String get label => switch (this) {
        AudioQuality.standard => '标准 (128K)',
        AudioQuality.higher => '较高 (192K)',
        AudioQuality.exhigh => '极高 (320K)',
        AudioQuality.lossless => '无损 FLAC',
        AudioQuality.hires => 'Hi-Res',
        AudioQuality.jyeffect => '高清臻音',
        AudioQuality.dolby => '杜比全景声',
        AudioQuality.vivid => '臻音全景声',
        AudioQuality.jymaster => '超清母带',
        AudioQuality.sky => '沉浸环绕声',
      };

  /// 进度行中央音质胶囊的短名（宽度敏感）
  String get shortLabel => switch (this) {
        AudioQuality.standard => '标准',
        AudioQuality.higher => '较高',
        AudioQuality.exhigh => '极高',
        AudioQuality.lossless => '无损',
        AudioQuality.hires => 'Hi-Res',
        AudioQuality.jyeffect => '臻音',
        AudioQuality.dolby => '杜比',
        AudioQuality.vivid => '全景声',
        AudioQuality.jymaster => '母带',
        AudioQuality.sky => '环绕声',
      };

  String get apiValue => name;

  static AudioQuality fromName(String? name) => AudioQuality.values.firstWhere(
        (AudioQuality q) => q.name == name,
        orElse: () => AudioQuality.standard,
      );
}

/// /song/url/v1 返回的 level（实际下发档位）→ 展示名。
/// 用于播放设置「音质」项展示当前播放歌曲的**真实品质**
///（请求档位因权限回落时与请求值不同，如未登录请求无损实际返回极高）。
String audioQualityLevelLabel(String? level) => switch (level) {
      'standard' => '标准',
      'higher' => '较高',
      'exhigh' => '极高',
      'lossless' => '无损',
      'hires' => 'Hi-Res',
      'jyeffect' => '高清臻音',
      'dolby' => '杜比全景声',
      'vivid' => '臻音全景声',
      'jymaster' => '超清母带',
      'sky' => '沉浸环绕声',
      _ => (level == null || level.isEmpty) ? '' : level,
    };

/// 采样率 Hz → 展示串：44100 → 44.1kHz / 48000 → 48kHz / 96000 → 96kHz。
/// 用于播放设置「音质」项展示当前播放歌曲的**真实频率**。
String formatSampleRate(int? sr) {
  if (sr == null || sr <= 0) return '';
  final double khz = sr / 1000;
  if (khz >= 100) return '${khz.round()}kHz';
  final String text = khz.toStringAsFixed(1);
  return '${text.endsWith('.0') ? khz.round().toString() : text}kHz';
}
