/// 设置页（第三十六批：完全仿照 hobo 项目 iOS 分组列表风重构）。
///
/// 结构（hobo settings_page.dart 同骨架：MingPage + MingSection + MingRow，
/// 选择类行 = 行内当前值 + [showMingChoices] 浮动选项卡，开关行 =
/// GestureDetector 包 MingRow + 尾部 Switch）：
///  - 账号：个人主页 / 退出登录；
///  - 播放：播放音质 / 音乐获取 / 播放页自定义 / 封面主色取色 / MV 标识 / 常亮；
///  - 外观：主题模式 / 模糊效果（hobo blurEffects 同语义开关）/
///    底栏液态玻璃样式（独立设置页，实时预览 + 磨砂/折射滑杆）/
///    应用图片背景 / 播放页背景；
///  - 缓存：歌曲缓存清理 + 边听边缓存 + 预加载下一首；
///  - 数据源 / 关于。
library;

import 'dart:io';

// 与 ming_settings_ui.dart 同一套冲突消解：Switch/Slider/FilledButton 等
// 用 prism 的 iOS 风格版本（hobo 同款），Colors/Theme/ThemeMode 用 Material 版。
import 'package:flutter/material.dart'
    hide
        AlertDialog,
        AppBar,
        ColorScheme,
        FilledButton,
        IconButton,
        OutlinedButton,
        Slider,
        Switch,
        TextButton,
        TextField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prism_ui/prism_ui.dart' hide Colors, Theme, ThemeMode;

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/platform_actions.dart';
import '../../../core/widgets/cover_image.dart' show CoverImage;
import '../../../core/widgets/ming_settings_ui.dart';
import '../../auth/providers/auth_providers.dart';
import '../../discover/data/netease_providers.dart';
import '../../player/domain/np_settings.dart';
import '../../player/presentation/np_settings_sheet.dart';
import '../../player/providers/np_settings_providers.dart';
import '../../player/providers/player_providers.dart' show songCacheProvider;
import '../../player/services/song_cache.dart';
import '../domain/settings_models.dart';
import '../providers/settings_providers.dart';
import 'project_detail_page.dart';

import '../../../core/widgets/app_notify.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode mode = ref.watch(themeModeProvider);
    // 第三十六批：玻璃只剩总开关（hobo「模糊效果」语义），底栏玻璃样式
    // 独立页调节
    final bool glassEnabled = ref.watch(glassEnabledProvider);
    final DockGlassPreset dockPreset = ref.watch(dockGlassStyleProvider);
    final double dockFrost = ref.watch(dockFrostAmountProvider);
    final double dockRefraction = ref.watch(dockRefractionAmountProvider);
    final BackgroundConfig bg = ref.watch(backgroundProvider);
    final AudioQuality quality = ref.watch(audioQualityProvider);
    // 需求第二十九批：音乐获取方式（重定向/按需）
    final MusicFetchMode fetchMode = ref.watch(musicFetchModeProvider);
    final AuthState auth = ref.watch(authProvider);
    final NpPlayerSettings np = ref.watch(npSettingsProvider);
    // 需求（第三十六批）：允许与其他应用同时播放开关
    final bool allowSimultaneous = ref.watch(allowSimultaneousPlaybackProvider);
    // 需求：应用图片背景（除播放页外）
    final AppBackgroundConfig appBg = ref.watch(appBackgroundProvider);

    String dockGlassSummary() {
      if (!glassEnabled) return '已关闭（需先开启模糊效果）';
      if (dockPreset == DockGlassPreset.prism) return 'Prism 磨砂';
      return '清透液态玻璃 · 磨砂 ${(dockFrost * 100).round()}% · '
          '折射 ${(dockRefraction * 100).round()}%';
    }

    return MingPage(
      title: '设置',
      leading: const MingBackButton(),
      body: ListView(
        padding: EdgeInsets.fromLTRB(0, pageTopInset(context), 0, 32),
        children: <Widget>[
          // ---------------- 账号 ----------------
          MingSection(
            title: '账号',
            children: <Widget>[
              MingRow(
                title: auth.loggedIn
                    ? (auth.profile?.nickname ?? '网易云用户')
                    : '未登录',
                subtitle: auth.loggedIn
                    ? '查看个人主页（VIP / 等级 / 听歌数据 / 签到）'
                    : '登录后可使用喜欢、歌单、云盘',
                leading: const Icon(Icons.person_rounded, size: 22),
                showChevron: true,
                onPressed: () => context.push('/profile'),
              ),
              if (auth.loggedIn)
                MingRow(
                  title: '乐签',
                  subtitle: '今天的网易云乐签，点开看看',
                  leading: const Icon(Icons.auto_awesome_rounded, size: 22),
                  showChevron: true,
                  onPressed: () => _showHappyInfo(context, ref),
                ),
              if (auth.loggedIn)
                MingRow(
                  title: '退出登录',
                  subtitle: '退出当前网易云音乐账号',
                  leading: const Icon(Icons.logout_rounded, size: 21),
                  danger: true,
                  onPressed: () => _confirmLogout(context, ref),
                ),
            ],
          ),

          // ---------------- 播放 ----------------
          MingSection(
            title: '播放',
            children: <Widget>[
              _ChoiceRow<AudioQuality>(
                label: '播放音质',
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
              _ChoiceRow<MusicFetchMode>(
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
              // 第三十六批 home.md 新功能：历史日推（/history/recommend/songs）
              MingRow(
                title: '历史日推',
                subtitle: '回看往期每日推荐，任意日期一键入队',
                leading: const Icon(Icons.history_rounded, size: 22),
                showChevron: true,
                onPressed: () => context.push('/daily-history'),
              ),
              // 需求（第三十六批）：允许与其他应用同时播放 —— 开启后
              // 忽略音频焦点打断，刷抖音/网易云同放时不再被自动暂停
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ref
                    .read(allowSimultaneousPlaybackProvider.notifier)
                    .set(!allowSimultaneous),
                child: MingRow(
                  title: '允许与其他应用同时播放',
                  subtitle:
                      '开启后刷抖音或使用其它音乐应用时本应用不会被'
                      '暂停；关闭后保持标准音频焦点行为（默认关闭）',
                  leading: const Icon(Icons.surround_sound_rounded, size: 22),
                  trailing: Switch(
                    value: allowSimultaneous,
                    onChanged: (bool v) => ref
                        .read(allowSimultaneousPlaybackProvider.notifier)
                        .set(v),
                  ),
                ),
              ),
              MingRow(
                title: '播放页自定义',
                subtitle: '显示模式 / 封面 / 背景 / 歌词',
                leading: const Icon(Icons.tune_rounded, size: 22),
                showChevron: true,
                onPressed: () => showNpSettingsSheet(context),
              ),
              // hobo 模式：开关也点得动、整行也能点（行本身不传 onPressed，
              // Switch 自己吃掉自己的那块）
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ref
                    .read(npSettingsProvider.notifier)
                    .setUseDominantColor(!np.useDominantColor),
                child: MingRow(
                  // 需求（第三十五批）：封面主色取色（进度条主色 +
                  // 主色叠层），可在设置中开关
                  title: '封面主色取色',
                  subtitle:
                      '从当前歌曲封面提取主色，用作进度条颜色与'
                      '主色叠层（默认开启；背景是否跟随见下一行）',
                  leading: const Icon(Icons.palette_outlined, size: 22),
                  trailing: Switch(
                    value: np.useDominantColor,
                    onChanged: (bool v) => ref
                        .read(npSettingsProvider.notifier)
                        .setUseDominantColor(v),
                  ),
                ),
              ),
              // 需求（第十九批）：取色时不修改播放页背景 —— 开启（默认）
              // 时背景保持模糊封面/流体/图片设置，主色仅用于进度条与叠层
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ref
                    .read(npSettingsProvider.notifier)
                    .setDominantColorKeepsBackground(
                      !np.dominantColorKeepsBackground,
                    ),
                child: MingRow(
                  title: '取色时不修改播放页背景',
                  subtitle:
                      '开启后播放页背景保持原设置，主色仅用于进度条与'
                      '叠层；关闭后背景为主色渐变（默认开启）',
                  leading: const Icon(Icons.wallpaper_rounded, size: 22),
                  trailing: Switch(
                    value: np.dominantColorKeepsBackground,
                    onChanged: (bool v) => ref
                        .read(npSettingsProvider.notifier)
                        .setDominantColorKeepsBackground(v),
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ref
                    .read(npSettingsProvider.notifier)
                    .setShowMvBadge(!np.showMvBadge),
                child: MingRow(
                  title: 'MV 标识',
                  subtitle: '歌曲名旁显示 MV 入口（默认开启）',
                  leading: const Icon(Icons.movie_outlined, size: 22),
                  trailing: Switch(
                    value: np.showMvBadge,
                    onChanged: (bool v) =>
                        ref.read(npSettingsProvider.notifier).setShowMvBadge(v),
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ref
                    .read(npSettingsProvider.notifier)
                    .setPlayerKeepScreenOn(!np.playerKeepScreenOn),
                child: MingRow(
                  title: '播放页始终亮屏',
                  subtitle:
                      '打开全屏播放页时保持屏幕常亮，离开播放页自动恢复'
                      '系统熄屏（默认关闭）',
                  leading: const Icon(Icons.brightness_high_rounded, size: 22),
                  trailing: Switch(
                    value: np.playerKeepScreenOn,
                    onChanged: (bool v) => ref
                        .read(npSettingsProvider.notifier)
                        .setPlayerKeepScreenOn(v),
                  ),
                ),
              ),
            ],
          ),

          // ---------------- 外观 ----------------
          MingSection(
            title: '外观',
            children: <Widget>[
              _ChoiceRow<ThemeMode>(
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
              // 第三十六批（hobo 化）：玻璃只剩「模糊效果」总开关；
              // 折射质感由底栏玻璃样式独立调节。
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ref
                    .read(glassModeProvider.notifier)
                    .setEnabled(!glassEnabled),
                child: MingRow(
                  title: '模糊效果',
                  subtitle: glassEnabled
                      ? '顶栏与玻璃面的实时模糊（固定标准渲染档）'
                      : '关闭时玻璃表面回退 70% 半透明实底',
                  leading: const Icon(Icons.blur_on_rounded, size: 22),
                  trailing: Switch(
                    value: glassEnabled,
                    onChanged: (bool v) =>
                        ref.read(glassModeProvider.notifier).setEnabled(v),
                  ),
                ),
              ),
              MingRow(
                title: '底栏液态玻璃',
                subtitle: dockGlassSummary(),
                leading: const Icon(Icons.water_drop_outlined, size: 22),
                showChevron: true,
                onPressed: () => context.push('/dock-glass'),
              ),
              // 需求：应用图片背景（除播放页外的全局背景）。
              // 修复「点击应用图片背景时无反应」：开启且无图时自动拉起选图器
              //（取消则保持关闭），开关状态只由 enabled 驱动。
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  final AppBackgroundConfig cfg = ref.read(
                    appBackgroundProvider,
                  );
                  final bool target = !appBg.enabled;
                  if (!target) {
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
                child: MingRow(
                  title: '应用图片背景',
                  subtitle: appBg.enabled
                      ? (appBg.imagePath != null
                            ? '已启用：除播放页外的所有页面显示自定义背景'
                            : '已开启，请选择背景图')
                      : '关闭时使用主题纯色底',
                  leading: const Icon(Icons.wallpaper_rounded, size: 22),
                  trailing: Switch(
                    value: appBg.enabled,
                    onChanged: (bool v) async {
                      final AppBackgroundConfig cfg = ref.read(
                        appBackgroundProvider,
                      );
                      if (!v) {
                        ref
                            .read(appBackgroundProvider.notifier)
                            .setEnabled(false);
                        return;
                      }
                      if (cfg.imagePath == null) {
                        await ref
                            .read(appBackgroundProvider.notifier)
                            .pickImage();
                        if (!context.mounted) return;
                        if (cfg.imagePath == null &&
                            !ref.read(appBackgroundProvider).enabled) {
                          AppNotify.show('请选择一张背景图以启用');
                        }
                      } else {
                        ref
                            .read(appBackgroundProvider.notifier)
                            .setEnabled(true);
                      }
                    },
                  ),
                ),
              ),
              if (appBg.enabled)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
              _ChoiceRow<BackgroundType>(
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
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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

          // ---------------- 缓存 ----------------
          _CacheGroup(songCache: ref.watch(songCacheProvider)),

          // ---------------- 数据源 ----------------
          MingSection(
            title: '数据源',
            footer:
                '数据来自第三方公开 API，VIP 专属歌曲在未登录状态下仅可试听'
                '或不可播放；本应用仅供学习交流，请支持正版音乐。',
            children: <Widget>[
              MingRow(
                title: '网易云音乐 API',
                subtitle: AppConstants.apiBaseUrl,
                leading: const Icon(Icons.dns_rounded, size: 22),
                trailing: Icon(
                  Icons.check_circle_rounded,
                  color: context.colorScheme.primary,
                  size: 20,
                ),
              ),
            ],
          ),

          // ---------------- 关于 ----------------
          MingSection(
            title: '关于',
            children: <Widget>[
              MingRow(
                title: AppConstants.appName,
                subtitle: '版本 ${AppConstants.appVersion}',
                leading: const Icon(Icons.music_note_rounded, size: 22),
              ),
              MingRow(
                title: '项目仓库',
                subtitle: AppConstants.repoUrl,
                leading: const Icon(Icons.code_rounded, size: 22),
                showChevron: true,
                // 需求：仓库入口真实打开浏览器
                onPressed: () async {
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
              MingRow(
                title: '项目详情',
                subtitle: '仓库数据 · 版本发布 · 贡献者',
                leading: const Icon(Icons.assessment_outlined, size: 22),
                showChevron: true,
                onPressed: () => Navigator.of(context).push(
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
    final bool? ok = await showMingConfirm(
      context,
      title: '退出登录',
      message: '确定退出当前网易云音乐账号吗？',
      confirmText: '退出',
      destructive: true,
    );
    if (ok == true) {
      await ref.read(authProvider.notifier).logout();
    }
  }

  /// 乐签（第三十六批 home.md 新功能：/sign/happy/info —— 每日乐签，
  /// 彩蛋性质，接口异常静默为空提示）
  Future<void> _showHappyInfo(BuildContext context, WidgetRef ref) async {
    final Map<String, Object?>? info = await ref
        .read(neteaseRepositoryProvider)
        .happyInfoSign();
    if (!context.mounted) return;
    final String title = ((info?['title'] as String?) ?? '').trim().isEmpty
        ? '今日乐签'
        : (info?['title'] as String).trim();
    final String content = info?['content'] as String? ?? '今天没有拿到乐签，改天再来看看吧';
    final String? cover = info?['cover'] as String?;
    await showFloatingDialog<void>(
      context: context,
      child: AlertDialog(
        title: title,
        showRim: false,
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('知道了'),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              content,
              style: AppTextStyle.body.of(context).copyWith(height: 1.5),
            ),
            if (cover != null && cover.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CoverImage(src: cover, size: 220),
              ),
            ],
          ],
        ),
      ),
    );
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
    final bool? ok = await showMingConfirm(
      context,
      title: '清理歌曲缓存',
      message:
          '将删除已缓存的歌曲音频（当前占用 $_songSizeText）。'
          '清理后再次播放需重新联网加载，确定继续吗？',
      confirmText: '清理',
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
    return MingSection(
      title: '缓存',
      children: <Widget>[
        MingRow(
          title: '歌曲缓存',
          subtitle:
              '边听边缓存占用：$_songSizeText（仅可在此清理，系统「清除缓存」'
              '不影响；封面不再缓存）',
          leading: const Icon(Icons.library_music_rounded, size: 22),
          trailing: const Icon(Icons.delete_outline_rounded, size: 20),
          onPressed: _clearSongCache,
        ),
        // 需求：UI 排列优化 —— 缓存相关开关聚拢到缓存组。
        // 关闭时弹确认弹窗（颜文字文案），防止误关。
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () async {
            if (listenCache) {
              ref.read(listenCacheProvider.notifier).set(false);
              return;
            }
            ref.read(listenCacheProvider.notifier).set(true);
          },
          child: MingRow(
            title: '边听边缓存',
            subtitle:
                '播放到哪首缓存哪首（只缓存实际播放的歌曲），再次播放'
                '秒开且不耗流量（默认开启）',
            leading: const Icon(Icons.save_alt_rounded, size: 22),
            trailing: Switch(
              value: listenCache,
              onChanged: (bool v) async {
                if (v) {
                  ref.read(listenCacheProvider.notifier).set(true);
                  return;
                }
                final bool? confirm = await showMingConfirm(
                  context,
                  title: '关闭边听边缓存',
                  message: '关闭后没网不能听歌了哦(๑`^´๑)，真的要关吗',
                  confirmText: '关闭╥_╥',
                  cancelText: "算了(●'◡'●)",
                );
                if (confirm == true) {
                  ref.read(listenCacheProvider.notifier).set(false);
                }
              },
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ref.read(preloadNextProvider.notifier).set(!preloadNext),
          child: MingRow(
            title: '预加载下一首',
            subtitle: '提前加载队列下一首，切歌零等待（默认开启）',
            leading: const Icon(Icons.skip_next_rounded, size: 22),
            trailing: Switch(
              value: preloadNext,
              onChanged: (bool v) =>
                  ref.read(preloadNextProvider.notifier).set(v),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- 选择行

/// 需求（重构）：设置页选择类项行内只显示「标题 + 当前值 + >」，
/// 点击弹出 hobo 同款浮动选项卡（showMingChoices）。
class _ChoiceRow<T extends Object> extends StatelessWidget {
  const _ChoiceRow({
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

  Future<void> _pick(BuildContext context) async {
    final T? picked = await showMingChoices<T>(
      context,
      title: '选择$label',
      choices: <MingChoice<T>>[
        for (final (T, String) g in groups)
          MingChoice<T>(value: g.$1, label: g.$2, selected: g.$1 == value),
      ],
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return MingRow(
      title: label,
      subtitle: subtitle,
      showChevron: true,
      onPressed: () => _pick(context),
      trailing: Text(
        _currentText,
        style: AppTextStyle.subheadline
            .of(context)
            .copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
