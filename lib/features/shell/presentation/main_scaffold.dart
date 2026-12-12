/// 主页面架构：手机/平板双端自适应导航 + Mini 播放条。
///
/// 布局规范（需求第三十二批：照搬 FlClash 的底部导航栏）：
///  - 手机底部导航 = prism_ui `NavigationDock`（FlClash 默认悬浮导航坞，
///    iOS 27 风格玻璃胶囊 + 镜片选中态，玻璃三档由 LiquidGlassScope 驱动）；
///  - Mini 播放条全部悬浮于导航坞上方（compact 圆球 / classic 长条），
///    与 FlClash 的悬浮层级一致；
///  - 平板（宽度 >= 600dp）：左侧 NavigationRail，右侧内容区底部 MiniPlayer；
///  - IndexedStack 保持各 Tab 状态（列表滚动位置等）。
///
/// 通知栏点击（需求）：点击媒体通知的封面区域 → 跳转音乐播放界面（封面视图）。
/// audio_service 会在通知点击时向 Dart 发出 notificationClicked 事件，
/// 于此监听并经 go_router 打开全屏播放页（有队列时）。
library;

import 'dart:async';
import 'dart:io' show Platform;

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart'
    hide Colors, Theme, ThemeData, ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router.dart' show openFullPlayer;
import '../../../core/storage/prefs_keys.dart';
import '../../../core/widgets/app_glyphs.dart';
import '../../discover/presentation/discover_page.dart';
import '../../discover/presentation/search_page.dart';
import '../../library/presentation/my_music_page.dart';
import '../../player/presentation/widgets/desktop_play_bar.dart';
import '../../player/presentation/widgets/mini_player.dart';
import '../../player/providers/player_providers.dart';
import '../../settings/presentation/widgets/update_dialog.dart';
import '../../settings/providers/settings_providers.dart'
    show navigationDockGlassStyleProvider;
import '../../settings/services/app_update_service.dart';

import '../../../core/widgets/app_notify.dart';

/// 当前 Tab
final NotifierProvider<TabNotifier, int> selectedTabProvider =
    NotifierProvider<TabNotifier, int>(TabNotifier.new);

class TabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  /// 需求（第三十六批）：底部导航栏三页 —— 发现 / 搜索 / 我的
  ///（搜索页从发现页右上角移入底部导航栏，顺序从左至右）
  static const List<Widget> _pages = <Widget>[
    DiscoverPage(),
    SearchPage(embedded: true),
    MyMusicPage(),
  ];

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  StreamSubscription<bool>? _notifClickSub;

  /// 播放页是否已由本监听打开（防止重复 push）
  bool _playerOpen = false;

  /// 需求：退出时再按一次退出 —— 首次返回提示，2 秒内再次返回才退出
  DateTime _lastBackAt = DateTime.fromMillisecondsSinceEpoch(0);

  void _handleExitIntent() {
    final DateTime now = DateTime.now();
    if (now.difference(_lastBackAt) < const Duration(seconds: 2)) {
      // 二次返回：真正退出应用（结束 Activity 与后台音频服务由系统回收）
      unawaited(SystemNavigator.pop());
      return;
    }
    _lastBackAt = now;
    // 需求（第二十四批）：应用内通知（SnackBar 已全面移除，无需 hide）
    AppNotify.show('再按一次退出应用');
  }

  @override
  void initState() {
    super.initState();
    // 通知栏点击 → 打开播放界面（封面视图）。
    // ValueStream 是 BehaviorSubject：冷启动若由通知点击拉起，会重放 true，
    // 同样落入本逻辑 —— 行为正确（点通知进来就该看到播放页）。
    _notifClickSub = AudioService.notificationClicked.listen((bool clicked) {
      if (!clicked || !mounted) return;
      if (_playerOpen) return;
      if (!ref.read(hasQueueProvider)) return;
      _playerOpen = true;
      openFullPlayer(context).whenComplete(() => _playerOpen = false);
    });
    // 第十七批需求：每次进入 App 后请求一次 Releases API，
    // 有更新且未被「跳过此版本」时弹出更新弹窗。
    // 延迟到首帧后（不阻塞渲染），整体超时兜底，失败静默。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      () async {
        try {
          await _checkUpdateOnLaunch().timeout(const Duration(seconds: 25));
        } catch (_) {
          // 更新检查失败静默：不影响使用
        }
      }();
    });
  }

  /// 启动时自动检查更新（每次进入 App 一次）
  Future<void> _checkUpdateOnLaunch() async {
    final AppRelease? latest = await AppUpdateService.fetchLatestRelease();
    if (latest == null || !mounted) return;
    final PackageInfo info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    // 版本比对：远端 tag 必须新于当前版本（package_info 的 version）
    if (!AppUpdateService.isNewer(latest.tagName, info.version)) return;
    // 「跳过此版本」：该 tag 不再提示（下次发新版自动恢复提示）
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String skipped =
        prefs.getString(PrefsKeys.updaterSkippedVersion) ?? '';
    if (skipped.isNotEmpty && skipped == latest.tagName) return;
    if (!mounted) return;
    await showUpdateDialog(context, release: latest);
  }

  @override
  void dispose() {
    _notifClickSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int tab = ref.watch(selectedTabProvider);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= AppConstants.wideBreakpoint;

        if (isWide) {
          return _tabletScaffold(context, ref, tab);
        }
        return _phoneScaffold(context, ref, tab);
      },
    );
  }

  // ---------------------------------------------------------------- 平板

  Widget _tabletScaffold(BuildContext context, WidgetRef ref, int tab) {
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _handleExitIntent();
      },
      child: Scaffold(
        body: SafeArea(
          child: Row(
            children: <Widget>[
              _RailNav(
                selectedIndex: tab,
                onSelect: (int i) =>
                    ref.read(selectedTabProvider.notifier).select(i),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: IndexedStack(
                        index: tab,
                        children: MainScaffold._pages,
                      ),
                    ),
                    // 需求：平板 Mini 条同样带 上滑放大/下滑缩小 出入动画；
                    // 第三十六批：全局 standard 档作用域驱动，与导航坞同
                    // 配方（crystal 档 crystalBar），撤第三十四批局部 ultra。
                    // 需求（第三十七批）：桌面端（Windows/Linux/macOS）改用
                    // 椭圆胶囊分段播放栏（对齐用户提供的桌面截图样式），
                    // Android/iOS 平板保持 Mini 条
                    if (Platform.isWindows ||
                        Platform.isLinux ||
                        Platform.isMacOS)
                      const DesktopPlayBar()
                    else
                      MiniBarSwitcher(
                        visible: ref.watch(hasQueueProvider),
                        child: const MiniPlayer(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- 手机

  Widget _phoneScaffold(BuildContext context, WidgetRef ref, int tab) {
    final bool hasQueue = ref.watch(hasQueueProvider);

    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _handleExitIntent();
      },
      child: Scaffold(
        // 需求：玻璃导航坞真透明 —— extendBody 让页面内容延伸到
        // 导航坞/悬浮 Mini 条背后，玻璃采样才有真实内容可折射，
        // 否则玻璃底色只剩 Scaffold 背景色（看起来就是一块不透明黑板）。
        extendBody: true,
        body: IndexedStack(index: tab, children: MainScaffold._pages),
        // 需求（第三十六批）：完全仿照 hobo —— 撤 PriUltraGlassScope，
        // 底部栏由全局 standard 档作用域驱动；导航坞接 glassStyle
        //（hobo settings.navigationDockGlassStyle 同源：crystal 档带
        // 磨砂/折射数值，prism 磨砂档回 pill）与 tintSelection（hobo
        // 同语义：blurEffects && crystal 时选中态着主色）。导航坞再
        // 偏下移动 8px（第三十四批）保留。
        bottomNavigationBar: Transform.translate(
          offset: const Offset(0, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // 需求（第三十五批）：Mini 条只保留经典条 —— 悬浮坞上方、
              // 紧贴坞顶；出现/消失带 上滑放大/下滑缩小 动画，与全局
              // 宿主（子页面）共用 MiniBarSwitcher，显隐规则一致。
              MiniBarSwitcher(visible: hasQueue, child: const MiniPlayer()),
              // 需求（第三十二批）：照搬 FlClash 的底部导航栏 ——
              // prism_ui NavigationDock（悬浮玻璃坞 + 镜片选中态）。
              // 坞内自管安全区（_bottomMarginOf 取 edgeMargin/safearea 最大值），
              // 在 bottomNavigationBar 槽位须剥掉系统底部 padding 防双倍留白；
              // 槽位整体已被 Scaffold 抬到系统导航条之上。
              MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: _dock(context, ref, tab),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 导航坞（第三十六批：hobo glassStyle 接线）
  Widget _dock(BuildContext context, WidgetRef ref, int tab) {
    final NavigationDockGlassStyle? glassStyle = ref.watch(
      navigationDockGlassStyleProvider,
    );
    // hobo shell.dart 同语义：清透液态玻璃时选中态才着主色
    //（tintSelection: blurEffects && dockGlassStyle == crystal）。
    final bool tintSelection = glassStyle?.isCrystal ?? false;
    return NavigationDock(
      // 需求（第三十六批）：三页导航 —— 发现 / 搜索 / 我的
      destinations: const <NavigationDockDestination>[
        NavigationDockDestination(glyph: MingGlyphs.discover, label: '发现'),
        NavigationDockDestination(glyph: MingGlyphs.search, label: '搜索'),
        NavigationDockDestination(glyph: MingGlyphs.profile, label: '我的'),
      ],
      selectedIndex: tab,
      onSelected: (int i) => ref.read(selectedTabProvider.notifier).select(i),
      tintSelection: tintSelection,
      glassStyle: glassStyle,
    );
  }
}

// ---------------------------------------------------------------- Rail

class _RailNav extends StatelessWidget {
  const _RailNav({required this.selectedIndex, required this.onSelect});

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelect,
      labelType: NavigationRailLabelType.all,
      groupAlignment: -0.85,
      leading: const Padding(
        padding: EdgeInsets.only(top: 12, bottom: 6),
        child: _BrandBadge(),
      ),
      destinations: const <NavigationRailDestination>[
        NavigationRailDestination(
          icon: Icon(Icons.explore_outlined),
          selectedIcon: Icon(Icons.explore_rounded),
          label: Text('发现'),
        ),
        // 需求（第三十六批）：平板侧栏同步三页导航
        NavigationRailDestination(
          icon: Icon(Icons.search_rounded),
          selectedIcon: Icon(Icons.search_rounded),
          label: Text('搜索'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: Text('我的'),
        ),
      ],
    );
  }
}

class _BrandBadge extends StatelessWidget {
  const _BrandBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppConstants.brandColor, const Color(0xFFB31F1F)],
        ),
      ),
      child: const Icon(
        Icons.music_note_rounded,
        color: Colors.white,
        size: 22,
      ),
    );
  }
}
