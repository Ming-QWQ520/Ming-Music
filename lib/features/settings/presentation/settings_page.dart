/// 设置页（kgka_Music_hl 风格分组重构）：
///
/// 需求（重构）：选择类设置项（音质/Mini 样式/主题/玻璃/背景类型）
/// 不再直接平铺可选 chips，行内显示当前值，点击弹底部选择弹窗。
///
/// 分组（需求：重构设置项，进行合理分类；第十二批 UI 排序优化 ——
/// 播放组提前到外观之前，Mini 样式并入播放组，Mini 颜色/透明度设置
/// 随「底板无色玻璃」需求一并移除）：
///  - 账号：个人主页 / 退出登录；
///  - 播放：播放音质 / 播放页自定义 / Mini 播放条样式 / MV 标识 / 常亮；
///  - 外观：主题模式 / 液态玻璃 / 应用图片背景 / 播放页背景；
///  - 缓存：歌曲音频缓存占用与清理 + 边听边缓存 + 预加载下一首；
///  - 数据源 / 关于（仓库链接真实可点；第十五批：移除运行诊断入口，
///    新增项目详情页 —— 实时请求 GitHub API 展示仓库/发布/贡献者数据）。
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/platform_actions.dart';
import '../../auth/providers/auth_providers.dart';
import '../../player/domain/np_settings.dart';
import '../../player/presentation/np_settings_sheet.dart';
import '../../player/providers/np_settings_providers.dart';
import '../../player/providers/player_providers.dart' show songCacheProvider;
import '../../player/services/song_cache.dart';
import '../domain/settings_models.dart';
import '../providers/settings_providers.dart';
import '../../../core/widgets/sheet_host.dart';
import 'project_detail_page.dart';

import '../../../core/widgets/app_notify.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final ThemeMode mode = ref.watch(themeModeProvider);
    // 需求（第三十二批）：玻璃效果三档（与 FlClash 一致：关闭/标准/极致）
    final GlassMode glass = ref.watch(glassModeProvider);
    final bool glassEnabled = glass != GlassMode.none;
    final BackgroundConfig bg = ref.watch(backgroundProvider);
    final AudioQuality quality = ref.watch(audioQualityProvider);
    // 需求第二十九批：音乐获取方式（重定向/按需）
    final MusicFetchMode fetchMode = ref.watch(musicFetchModeProvider);
    final AuthState auth = ref.watch(authProvider);
    final NpPlayerSettings np = ref.watch(npSettingsProvider);
    // 需求：应用图片背景（除播放页外）
    final AppBackgroundConfig appBg = ref.watch(appBackgroundProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text(
          '设置',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: <Widget>[
          // ---------------- 账号 ----------------
          _GroupCard(
            title: '账号',
            children: <Widget>[
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                leading: const Icon(Icons.person_rounded, size: 22),
                title: Text(
                  auth.loggedIn ? (auth.profile?.nickname ?? '网易云用户') : '未登录',
                  style: const TextStyle(fontSize: 15),
                ),
                subtitle: Text(
                  auth.loggedIn
                      ? '查看个人主页（VIP / 等级 / 听歌数据 / 签到）'
                      : '登录后可使用喜欢、歌单、云盘',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                onTap: () => context.push('/profile'),
              ),
              if (auth.loggedIn)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 2,
                  ),
                  leading: Icon(
                    Icons.logout_rounded,
                    size: 21,
                    color: AppConstants.brandColor.withValues(alpha: 0.9),
                  ),
                  title: Text(
                    '退出登录',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppConstants.brandColor.withValues(alpha: 0.95),
                    ),
                  ),
                  subtitle: Text(
                    '退出当前网易云音乐账号',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  onTap: () => _confirmLogout(context, ref),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // ---------------- 播放 ----------------
          _GroupCard(
            title: '播放',
            children: <Widget>[
              _RadioRow<AudioQuality>(
                label: '播放音质',
                // 需求（songurl.txt）：档位扩到官方全量 10 档
                subtitle:
                    'Hi-Res/臻音/杜比等高档位需要对应权益或设备支持，'
                    '无权限时服务端自动回落',
                groups: const <(AudioQuality, String)>[
                  (AudioQuality.standard, '标准'),
                  (AudioQuality.higher, '较高'),
                  (AudioQuality.exhigh, '极高'),
                  (AudioQuality.lossless, '无损'),
                  (AudioQuality.hires, 'Hi-Res'),
                  (AudioQuality.jyeffect, '高清臻音'),
                  (AudioQuality.dolby, '杜比全景声'),
                  (AudioQuality.vivid, '臻音全景声'),
                  (AudioQuality.jymaster, '超清母带'),
                  (AudioQuality.sky, '沉浸环绕声'),
                ],
                value: quality,
                onChanged: (AudioQuality v) =>
                    ref.read(audioQualityProvider.notifier).set(v),
              ),
              // 需求第二十九批：音乐获取方式（默认按需，根治直链过期）
              _RadioRow<MusicFetchMode>(
                label: '音乐获取',
                subtitle:
                    '按需：播放时现取直链，临期自动刷新（默认）；'
                    '重定向：直达 302 端点，永不过期',
                groups: const <(MusicFetchMode, String)>[
                  (MusicFetchMode.redirectOnly, '重定向'),
                  (MusicFetchMode.onDemand, '按需'),
                ],
                value: fetchMode,
                onChanged: (MusicFetchMode v) =>
                    ref.read(musicFetchModeProvider.notifier).set(v),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                leading: const Icon(Icons.tune_rounded, size: 22),
                title: const Text('播放页自定义', style: TextStyle(fontSize: 15)),
                subtitle: Text(
                  '显示模式 / 封面 / 背景 / 歌词',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                onTap: () => showNpSettingsSheet(context),
              ),
              // 需求（第三十五批）：Mini 播放条样式设置已移除 —— 只保留
              // 经典条，悬浮导航坞上方紧贴坞顶，无需选择
              SwitchListTile(
                // 需求（第三十五批）：封面主色取色（背景主色叠层 +
                // 进度条主色），可在设置中开关
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                secondary: const Icon(Icons.palette_outlined, size: 22),
                title: const Text('封面主色取色', style: TextStyle(fontSize: 15)),
                subtitle: Text(
                  '从当前歌曲封面提取主色，用作播放页背景颜色与进度条颜色'
                  '（默认开启）',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                value: np.useDominantColor,
                activeThumbColor: AppConstants.brandColor,
                onChanged: (bool v) => ref
                    .read(npSettingsProvider.notifier)
                    .setUseDominantColor(v),
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                secondary: const Icon(Icons.movie_outlined, size: 22),
                title: const Text('MV 标识', style: TextStyle(fontSize: 15)),
                subtitle: Text(
                  '歌曲名旁显示 MV 入口（默认开启）',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                value: np.showMvBadge,
                activeThumbColor: AppConstants.brandColor,
                onChanged: (bool v) =>
                    ref.read(npSettingsProvider.notifier).setShowMvBadge(v),
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                secondary: const Icon(Icons.brightness_high_rounded, size: 22),
                title: const Text('播放页始终亮屏', style: TextStyle(fontSize: 15)),
                subtitle: Text(
                  '打开全屏播放页时保持屏幕常亮，离开播放页自动恢复'
                  '系统熄屏（默认关闭）',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                value: np.playerKeepScreenOn,
                activeThumbColor: AppConstants.brandColor,
                onChanged: (bool v) => ref
                    .read(npSettingsProvider.notifier)
                    .setPlayerKeepScreenOn(v),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ---------------- 外观 ----------------
          _GroupCard(
            title: '外观',
            children: <Widget>[
              _RadioRow<ThemeMode>(
                label: '主题模式',
                groups: const <(ThemeMode, String)>[
                  (ThemeMode.system, '跟随系统'),
                  (ThemeMode.light, '浅色'),
                  (ThemeMode.dark, '深色'),
                ],
                value: mode,
                onChanged: (ThemeMode v) =>
                    ref.read(themeModeProvider.notifier).set(v),
              ),
              // 需求（第三十二批）：玻璃效果设置 —— 与 FlClash 同款三档
              //（关闭 / 标准 / 极致，标准=标准玻璃渲染路径，极致=完整折射）。
              // 旧「自动降级」移除：设备能力探测保留作副标题提示，不再代选。
              // 需求（第三十四批）：首页底部栏（导航坞 + Mini 条）固定按
              // FlClash 完整折射色散渲染（PriUltraGlassScope 局部 ultra 档），
              // 不随本设置降档 —— 三档控制其余玻璃表面。
              _RadioRow<GlassMode>(
                label: '玻璃效果',
                subtitle: glassEnabled
                    ? (glass == GlassMode.ultra
                          ? '极致 —— 完整折射与高光（底部栏恒为完整玻璃）'
                          : '标准 —— 玻璃面板标准渲染路径（底部栏仍为完整玻璃）')
                    : '关闭 —— 表面为 70% 半透明实底',
                groups: const <(GlassMode, String)>[
                  (GlassMode.none, '关闭'),
                  (GlassMode.standard, '标准'),
                  (GlassMode.ultra, '极致'),
                ],
                value: glass,
                onChanged: (GlassMode v) =>
                    ref.read(glassModeProvider.notifier).set(v),
              ),
              // 需求：应用图片背景（除播放页外的全局背景）。
              // 修复「点击应用图片背景时无反应」：旧实现 value 依赖
              // imagePath != null，未选图时打开开关立即回弹且无任何反馈；
              // 现在开启且无图时自动拉起选图器（取消则保持关闭），
              // 开关状态只由 enabled 驱动。
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                secondary: const Icon(Icons.wallpaper_rounded, size: 22),
                title: const Text('应用图片背景', style: TextStyle(fontSize: 15)),
                subtitle: Text(
                  appBg.enabled
                      ? (appBg.imagePath != null
                            ? '已启用：除播放页外的所有页面显示自定义背景'
                            : '已开启，请选择背景图')
                      : '关闭时使用主题纯色底',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                value: appBg.enabled,
                activeThumbColor: AppConstants.brandColor,
                onChanged: (bool v) async {
                  final AppBackgroundConfig cfg = ref.read(
                    appBackgroundProvider,
                  );
                  if (!v) {
                    ref.read(appBackgroundProvider.notifier).setEnabled(false);
                    return;
                  }
                  if (cfg.imagePath == null) {
                    // 首次开启：直接选图（pickImage 成功后自动启用）
                    await ref.read(appBackgroundProvider.notifier).pickImage();
                    if (!context.mounted) return;
                    if (cfg.imagePath == null &&
                        !ref.read(appBackgroundProvider).enabled) {
                      AppNotify.show('请选择一张背景图以启用');
                    }
                  } else {
                    ref.read(appBackgroundProvider.notifier).setEnabled(true);
                  }
                },
              ),
              if (appBg.enabled)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: <Widget>[
                      if (appBg.imagePath != null &&
                          File(appBg.imagePath!).existsSync()) ...<Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(appBg.imagePath!),
                            width: 46,
                            height: 46,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox(width: 46, height: 46),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => ref
                              .read(appBackgroundProvider.notifier)
                              .pickImage(),
                          icon: const Icon(Icons.image_rounded, size: 18),
                          label: Text(
                            appBg.imagePath == null ? '选择背景图' : '更换背景图',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: () =>
                            ref.read(appBackgroundProvider.notifier).clear(),
                        child: const Text('清除'),
                      ),
                    ],
                  ),
                ),
              _RadioRow<BackgroundType>(
                label: '播放页背景',
                groups: const <(BackgroundType, String)>[
                  (BackgroundType.blurCover, '封面模糊'),
                  (BackgroundType.fluid, '流体'),
                  (BackgroundType.image, '自定义图片'),
                ],
                value: bg.type,
                onChanged: (BackgroundType v) =>
                    ref.read(backgroundProvider.notifier).setType(v),
              ),
              if (bg.type == BackgroundType.image)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              ref.read(backgroundProvider.notifier).pickImage(),
                          icon: const Icon(Icons.image_rounded, size: 18),
                          label: const Text('选择图片'),
                        ),
                      ),
                      if (bg.imagePath != null) ...<Widget>[
                        const SizedBox(width: 10),
                        TextButton(
                          onPressed: () => ref
                              .read(backgroundProvider.notifier)
                              .clearImage(),
                          child: const Text('恢复默认'),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // ---------------- 缓存 ----------------
          _CacheGroup(songCache: ref.watch(songCacheProvider)),

          const SizedBox(height: 16),

          // ---------------- 数据源 ----------------
          _GroupCard(
            title: '数据源',
            children: <Widget>[
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                title: const Text('网易云音乐 API'),
                subtitle: const Text(AppConstants.apiBaseUrl),
                trailing: Icon(
                  Icons.check_circle_rounded,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Text(
                  '数据来自第三方公开 API，VIP 专属歌曲在未登录状态下仅可试听或不可播放；'
                  '本应用仅供学习交流，请支持正版音乐。',
                  style: TextStyle(fontSize: 12.5, height: 1.5),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ---------------- 关于 ----------------
          _GroupCard(
            title: '关于',
            children: <Widget>[
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                title: const Text(AppConstants.appName),
                subtitle: const Text('版本 ${AppConstants.appVersion}'),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                title: const Text('项目仓库'),
                subtitle: const Text(AppConstants.repoUrl),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                // 需求：补全无实际作用功能 —— 仓库入口真实打开浏览器
                onTap: () async {
                  final bool ok = await PlatformActions.openUrl(
                    AppConstants.repoUrl,
                  );
                  if (!context.mounted) return;
                  if (!ok) {
                    AppNotify.show('无法打开浏览器');
                  }
                },
              ),
              // 第十五批需求：项目详情页 —— 实时请求 GitHub 数据
              //（仓库信息/Star/Fork/Issue/最新发布/贡献者），非硬编码
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                title: const Text('项目详情'),
                subtitle: const Text('仓库数据 · 版本发布 · 贡献者'),
                trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) =>
                        const GithubProjectPage(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定退出当前网易云音乐账号吗？'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('退出'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authProvider.notifier).logout();
    }
  }
}
// ---------------------------------------------------------------- 缓存组

class _CacheGroup extends ConsumerStatefulWidget {
  const _CacheGroup({required this.songCache});

  final SongCacheService songCache;

  @override
  ConsumerState<_CacheGroup> createState() => _CacheGroupState();
}

class _CacheGroupState extends ConsumerState<_CacheGroup> {
  String _songSizeText = '计算中…';

  @override
  void initState() {
    super.initState();
    _refreshSize();
  }

  Future<void> _refreshSize() async {
    // 需求：封面不再磁盘缓存（仅需内存缓存），设置页只展示歌曲音频缓存；
    // 通知栏封面走有界专用存储（自动淘汰，不单独列出）
    final int songBytes = await widget.songCache.totalSizeBytes();
    if (!mounted) return;
    setState(() {
      _songSizeText = _fmt(songBytes);
    });
  }

  static String _fmt(int b) {
    if (b <= 0) return '0 B';
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(0)} KB';
    if (b < 1024 * 1024 * 1024) {
      return '${(b / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    return '${(b / 1024 / 1024 / 1024).toStringAsFixed(2)} GB';
  }

  Future<void> _clearSongCache() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('清理歌曲缓存'),
        content: Text(
          '将删除已缓存的歌曲音频（当前占用 $_songSizeText）。'
          '清理后再次播放需重新联网加载，确定继续吗？',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('清理'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.songCache.clearAll();
    _refreshSize();
    if (!mounted) return;
    AppNotify.show('歌曲缓存已清理');
  }

  @override
  Widget build(BuildContext context) {
    final bool listenCache = ref.watch(listenCacheProvider);
    final bool preloadNext = ref.watch(preloadNextProvider);
    return _GroupCard(
      title: '缓存',
      children: <Widget>[
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 2,
          ),
          leading: const Icon(Icons.library_music_rounded, size: 22),
          title: const Text('歌曲缓存', style: TextStyle(fontSize: 15)),
          subtitle: Text(
            '边听边缓存占用：$_songSizeText（仅可在此清理，系统「清除缓存」不影响；封面不再缓存）',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: const Icon(Icons.delete_outline_rounded, size: 20),
          onTap: _clearSongCache,
        ),
        // 需求：UI 排列优化 —— 缓存相关开关聚拢到缓存组
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 2,
          ),
          secondary: const Icon(Icons.save_alt_rounded, size: 22),
          title: const Text('边听边缓存', style: TextStyle(fontSize: 15)),
          subtitle: Text(
            '播放到哪首缓存哪首（只缓存实际播放的歌曲），再次播放'
            '秒开且不耗流量（默认开启）',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          value: listenCache,
          activeThumbColor: AppConstants.brandColor,
          // 需求：关闭时弹确认弹窗（颜文字文案），防止误关
          onChanged: (bool v) async {
            if (v) {
              ref.read(listenCacheProvider.notifier).set(true);
              return;
            }
            final bool? confirm = await showDialog<bool>(
              context: context,
              builder: (BuildContext ctx) => AlertDialog(
                title: const Text('关闭边听边缓存'),
                content: const Text('关闭后没网不能听歌了哦(๑`^´๑)，真的要关吗'),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const Text("算了(●'◡'●)"),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppConstants.brandColor,
                    ),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('关闭╥_╥'),
                  ),
                ],
              ),
            );
            if (confirm == true) {
              ref.read(listenCacheProvider.notifier).set(false);
            }
          },
        ),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 2,
          ),
          secondary: const Icon(Icons.skip_next_rounded, size: 22),
          title: const Text('预加载下一首', style: TextStyle(fontSize: 15)),
          subtitle: Text(
            '提前加载队列下一首，切歌零等待（默认开启）',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          value: preloadNext,
          activeThumbColor: AppConstants.brandColor,
          onChanged: (bool v) => ref.read(preloadNextProvider.notifier).set(v),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- 组件

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white60,
            ),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

/// 需求（重构）：设置页选择类项不再直接平铺所有可选 chips ——
/// 行内只显示「标签 + 当前值 + >」，点击弹出底部选择弹窗（统一玻璃底）。
class _RadioRow<T extends Object> extends StatelessWidget {
  const _RadioRow({
    required this.label,
    required this.groups,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final List<(T, String)> groups;
  final T value;
  final ValueChanged<T> onChanged;

  String get _currentText {
    for (final (T, String) g in groups) {
      if (g.$1 == value) return g.$2;
    }
    return groups.isEmpty ? '' : groups.first.$2;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      title: Text(label, style: const TextStyle(fontSize: 15)),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            _currentText,
            style: TextStyle(
              fontSize: 13,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      onTap: () => _pick(context),
    );
  }

  void _pick(BuildContext context) {
    showMingSheet<void>(
      context,
      barrierLabel: '选择$label',
      builder: (BuildContext ctx) => GlassSheet(
        borderRadius: 24,
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.6,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '选择$label',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                children: <Widget>[
                  for (final (T, String) g in groups)
                    ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      title: Text(
                        g.$2,
                        style: TextStyle(
                          color: g.$1 == value
                              ? AppConstants.brandColor
                              : Colors.white.withValues(alpha: 0.88),
                          fontWeight: g.$1 == value
                              ? FontWeight.w700
                              : FontWeight.w400,
                          fontSize: 14.5,
                        ),
                      ),
                      trailing: g.$1 == value
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppConstants.brandColor,
                              size: 20,
                            )
                          : null,
                      onTap: () {
                        onChanged(g.$1);
                        Navigator.of(ctx).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
