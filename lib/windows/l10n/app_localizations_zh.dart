// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get navHome => '首页';

  @override
  String get navDiscover => '发现';

  @override
  String get navLibrary => '音乐库';

  @override
  String get navSearch => '搜索';

  @override
  String get navSearchPage => '搜索页';

  @override
  String get navSettings => '设置';

  @override
  String get actionPlay => '播放';

  @override
  String get actionPause => '暂停';

  @override
  String get actionPlayAll => '播放全部';

  @override
  String get actionShuffle => '随机播放';

  @override
  String get actionNext => '下一首';

  @override
  String get actionPrev => '上一首';

  @override
  String get actionLike => '喜欢';

  @override
  String get actionUnlike => '取消喜欢';

  @override
  String get actionSaveAlbum => '收藏专辑';

  @override
  String get actionSavePlaylist => '收藏歌单';

  @override
  String get actionUnsave => '取消收藏';

  @override
  String get actionFollow => '关注';

  @override
  String get actionFollowing => '已关注';

  @override
  String get actionUnfollow => '取消关注';

  @override
  String get actionMore => '更多';

  @override
  String get actionBack => '返回';

  @override
  String get actionClose => '关闭';

  @override
  String get windowMinimize => '最小化';

  @override
  String get windowMaximize => '最大化';

  @override
  String get windowRestore => '向下还原';

  @override
  String get actionCancel => '取消';

  @override
  String get actionConfirm => '确定';

  @override
  String get actionClear => '清除';

  @override
  String get actionClearShort => '清空';

  @override
  String get actionRetry => '重试';

  @override
  String get actionOpen => '打开';

  @override
  String get actionReset => '重置';

  @override
  String get actionAdd => '添加';

  @override
  String get actionSelect => '选择';

  @override
  String get actionAll => '全部';

  @override
  String get actionCollapse => '收起';

  @override
  String get actionExpandAllCategories => '全部分类';

  @override
  String get actionPrevPage => '上一页';

  @override
  String get actionNextPage => '下一页';

  @override
  String get actionViewFullText => '查看全文';

  @override
  String get actionSignIn => '登录';

  @override
  String get actionSignOut => '退出登录';

  @override
  String get actionManageSources => '管理音乐源';

  @override
  String get actionGoSearch => '去搜索';

  @override
  String get actionLoadMore => '加载更多';

  @override
  String get stateLoading => '正在加载…';

  @override
  String get stateLoadingShort => '加载中…';

  @override
  String get stateLoadFailed => '加载失败';

  @override
  String get stateCouldNotLoad => '没能加载';

  @override
  String get stateSigningIn => '正在登录…';

  @override
  String get stateSignedIn => '已登录';

  @override
  String get stateNotSignedIn => '未登录';

  @override
  String get stateCopied => '已复制';

  @override
  String get miniShuffleOn => '随机播放：开';

  @override
  String get miniRepeatOn => '列表循环';

  @override
  String get miniRepeatOne => '单曲循环';

  @override
  String get miniRepeatOff => '不循环';

  @override
  String get miniQueue => '播放队列';

  @override
  String get miniOpenNowPlaying => '打开正在播放';

  @override
  String get miniMute => '静音';

  @override
  String get npTitle => '正在播放';

  @override
  String get npComments => '评论';

  @override
  String get npSimilar => '相似歌曲';

  @override
  String npSimilarTo(String title) {
    return '和 $title 相似';
  }

  @override
  String get npNoSimilar => '没有找到相似的歌曲';

  @override
  String get npUpNext => '接下来';

  @override
  String get npQueueEmpty => '队列里没有更多歌曲了';

  @override
  String get npFromPrefix => '来自 ';

  @override
  String get npViewAlbum => '查看专辑';

  @override
  String get npViewArtist => '查看艺人';

  @override
  String get menuPlayNext => '下一首播放';

  @override
  String get menuAddedNext => '将在下一首播放';

  @override
  String get menuAddToQueue => '加入播放队列';

  @override
  String get menuAddedToQueue => '已加入播放队列';

  @override
  String get menuAddToPlaylist => '添加到歌单';

  @override
  String get menuCreatePlaylist => '新建歌单';

  @override
  String get menuPlaylistNamePlaceholder => '歌单名字';

  @override
  String get menuCreateAndAdd => '新建并添加';

  @override
  String get menuPlaySimilar => '播放相似歌曲';

  @override
  String get menuDislike => '不喜欢';

  @override
  String get menuRemoveFromPlaylist => '从歌单中删除';

  @override
  String get menuRenamePlaylist => '重命名歌单';

  @override
  String get menuDeletePlaylist => '删除歌单';

  @override
  String get shortcutGroupPlayback => '播放';

  @override
  String get shortcutGroupMediaKeys => '媒体键';

  @override
  String get shortcutPlayPause => '播放 / 暂停';

  @override
  String get shortcutSpaceKey => '空格';

  @override
  String get shortcutSeekForward => '快进 5 秒';

  @override
  String get shortcutSeekBackward => '快退 5 秒';

  @override
  String get shortcutVolumeUp => '增大音量';

  @override
  String get shortcutVolumeDown => '减小音量';

  @override
  String get shortcutMute => '静音';

  @override
  String get shortcutRepeat => '循环模式';

  @override
  String get shortcutLikeCurrent => '喜欢 / 取消喜欢';

  @override
  String get shortcutDismissOverlay => '收起正在播放，关闭弹窗';

  @override
  String get shortcutBack => '后退';

  @override
  String get shortcutForward => '前进';

  @override
  String get shortcutSwitchTab => '切换侧边栏页面';

  @override
  String get shortcutMediaKeysLabel => '键盘媒体键与耳机按键';

  @override
  String get menuBarSettings => '设置…';

  @override
  String get menuBarView => '显示';

  @override
  String get menuBarWindow => '窗口';

  @override
  String get swatchLilac => '丁香紫';

  @override
  String get swatchSky => '天蓝';

  @override
  String get swatchMint => '薄荷';

  @override
  String get swatchSun => '日光';

  @override
  String get swatchRose => '玫瑰';

  @override
  String get swatchFlame => '橙焰';

  @override
  String get settingsGeneral => '通用';

  @override
  String get settingsShortcuts => '快捷键';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsLyrics => '歌词';

  @override
  String get settingsPlayback => '播放';

  @override
  String get settingsStorage => '存储';

  @override
  String get settingsAccentColor => '主题色';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLibraryDefaultPage => '音乐库默认页面';

  @override
  String get langSystem => '跟随系统';

  @override
  String get settingsMiniLyric => '迷你播放器始终显示歌词';

  @override
  String get settingsKeepRunning => '关闭窗口后继续在后台运行';

  @override
  String get settingsTrackChangeNotification => '切歌时发送系统通知';

  @override
  String get trayShowWindow => '显示窗口';

  @override
  String get trayQuit => '退出';

  @override
  String get settingsDynamicIsland => '灵动岛';

  @override
  String get settingsDynamicIslandHint => '在屏幕顶部的刘海处显示正在播放，鼠标移上去展开控制';

  @override
  String get settingsDockArt => '播放时将 Dock 图标显示为专辑封面';

  @override
  String aboutDownloadVersion(String version) {
    return '下载 $version';
  }

  @override
  String get aboutChecking => '正在检查…';

  @override
  String get aboutCheckUpdate => '检查更新';

  @override
  String get aboutAutoCheck => '自动检查更新';

  @override
  String get aboutSourceAndFeedback => '源代码与问题反馈';

  @override
  String aboutVersion(String version) {
    return '版本 $version';
  }

  @override
  String get aboutLogs => '日志文件';

  @override
  String get aboutLogsHint => '反馈问题时附上';

  @override
  String get aboutOpenFolder => '打开文件夹';

  @override
  String get aboutOpen => '打开';

  @override
  String updaterNewVersion(String version) {
    return '发现新版本 $version';
  }

  @override
  String get updaterUpToDate => '已经是最新版本';

  @override
  String get updaterCheckFailed => '检查更新失败';

  @override
  String storageCleared(String size) {
    return '已清除 $size 缓存';
  }

  @override
  String storageLimit(String size) {
    return '/ $size 缓存上限';
  }

  @override
  String storageApi(String size) {
    return 'API $size';
  }

  @override
  String storageAudio(String size) {
    return '音频 $size';
  }

  @override
  String storageImage(String size) {
    return '图片 $size';
  }

  @override
  String get storageClearing => '正在清除…';

  @override
  String get storageClearCache => '清除缓存';

  @override
  String get storageCacheLimit => '缓存上限';

  @override
  String get storageUnlimited => '不限';

  @override
  String get storageCategoryImages => '图片缓存';

  @override
  String get storageCategoryAudio => '音频缓存';

  @override
  String get storageCategoryApi => 'API 缓存';

  @override
  String get storageCategoryCoverColors => '封面取色缓存';

  @override
  String get storageCacheFolder => '缓存文件夹';

  @override
  String get storageChangeFolder => '更改';

  @override
  String get storageFolderChanged => '已更改缓存文件夹';

  @override
  String get sourceMusicSource => '音乐来源';

  @override
  String get sourceLocal => '本地音乐';

  @override
  String get sourceLocalDesc => '播放电脑上的音乐文件';

  @override
  String get sourceBuiltIn => '内置';

  @override
  String get sourceInUse => '正在使用';

  @override
  String get sourceScanning => '正在扫描…';

  @override
  String get sourceNoFolders => '未添加文件夹';

  @override
  String sourceFolderAlbums(int folders, int albums) {
    return '$folders 个文件夹，$albums 张专辑';
  }

  @override
  String get sourceAddFolderEllipsis => '添加音乐文件夹…';

  @override
  String get sourceAddFolder => '添加文件夹';

  @override
  String get sourceAddMusicFolder => '添加音乐文件夹';

  @override
  String get sourceRescan => '重新扫描';

  @override
  String get sourceMusicFolders => '音乐文件夹';

  @override
  String get sourceNoFoldersAdded => '还没有添加音乐文件夹';

  @override
  String get sourceOpenInFileManager => '在文件管理器中打开';

  @override
  String get sourceStopScanningFolder => '不再扫描这个文件夹';

  @override
  String sourceSwitchedTo(String name) {
    return '已切换到「$name」';
  }

  @override
  String get sourceFolderAlreadyScanned => '这个文件夹已经在扫描范围里了';

  @override
  String get sourceNoMusicFound => '没有找到音乐';

  @override
  String sourceScanningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '正在扫描… 已读取 $countString 首';
  }

  @override
  String sourceFoldersUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 个文件夹无法读取，已跳过';
  }

  @override
  String get sourceFolderUnreadable => '无法读取，已跳过';

  @override
  String get sourceCancelScan => '取消扫描';

  @override
  String get sourceNotFound => '没有找到这个音乐源';

  @override
  String pluginSignedInAs(String name) {
    return '已登录 $name';
  }

  @override
  String get tabSongs => '歌曲';

  @override
  String get tabAlbums => '专辑';

  @override
  String get tabPlaylists => '歌单';

  @override
  String get tabArtists => '艺人';

  @override
  String get tabArtistSearch => '歌手';

  @override
  String get sortTitleAZ => '标题 A-Z';

  @override
  String get sortTitleZA => '标题 Z-A';

  @override
  String get sortReleaseDate => '发行时间';

  @override
  String get sortDefault => '默认';

  @override
  String get sortAddedTime => '加入时间';

  @override
  String get sortArtistAZ => '艺人 A-Z';

  @override
  String get sortArtistZA => '艺人 Z-A';

  @override
  String get sortAlbumAZ => '专辑 A-Z';

  @override
  String get sortAlbumZA => '专辑 Z-A';

  @override
  String get libraryEmptyTitle => '音乐库还是空的';

  @override
  String get libraryAddSource => '添加音乐源';

  @override
  String get libraryNoAlbums => '还没有专辑';

  @override
  String get libraryNoSongs => '还没有歌曲';

  @override
  String get libraryNoPlaylists => '还没有歌单';

  @override
  String get libraryNoArtists => '还没有艺人';

  @override
  String get libraryEarlier => '更早';

  @override
  String get libraryCreatedByMe => '我创建的';

  @override
  String get libraryCollected => '收藏的';

  @override
  String countTracks(int count) {
    return '$count 首';
  }

  @override
  String countSongs(int count) {
    return '$count 首歌曲';
  }

  @override
  String countAlbums(int count) {
    return '$count 张专辑';
  }

  @override
  String countPlays(String count) {
    return '$count 次';
  }

  @override
  String countComments(String count) {
    return '$count 条评论';
  }

  @override
  String durationHours(int count) {
    return '$count 小时';
  }

  @override
  String durationMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String albumTracksDuration(int tracks, int minutes) {
    return '$tracks 首 · $minutes 分钟';
  }

  @override
  String get albumNotFound => '找不到这张专辑';

  @override
  String get albumKindAlbum => '专辑';

  @override
  String get albumKindSingle => '单曲';

  @override
  String get albumKindCompilation => '合集';

  @override
  String get albumTracksTitle => '曲目';

  @override
  String albumReleasedIn(int year) {
    return '发行于 $year 年';
  }

  @override
  String albumReleasedOn(String date) {
    return '发行于 $date';
  }

  @override
  String artistFollowed(String name) {
    return '已关注 $name';
  }

  @override
  String get artistUnfollowed => '已取消关注';

  @override
  String get artistFollowFailed => '没能关注，稍后再试';

  @override
  String get artistUnfollowFailed => '没能取消关注，稍后再试';

  @override
  String get artistSimilar => '相似艺人';

  @override
  String artistHotTracksOf(String name) {
    return '$name 的热门歌曲';
  }

  @override
  String get artistLatestRelease => '最新发布';

  @override
  String get artistHotTracks => '热门歌曲';

  @override
  String get artistSinglesAndEps => '单曲与 EP';

  @override
  String get playlistSearchPlaceholder => '在歌单内搜索';

  @override
  String playlistDeleteConfirmTitle(String name) {
    return '删除「$name」？';
  }

  @override
  String get playlistDeleteConfirmMessage => '这个歌单会被永久删除。';

  @override
  String get playlistColTitle => '标题';

  @override
  String get playlistColAlbum => '专辑';

  @override
  String get playlistColAdded => '加入时间';

  @override
  String get playlistEmpty => '歌单里还没有歌';

  @override
  String playlistNoMatch(String query) {
    return '没有找到「$query」';
  }

  @override
  String playlistTagCount(String tag, int count) {
    return '「$tag」有 $count 首';
  }

  @override
  String get searchPlaceholder => '搜索歌曲、专辑、歌手和歌单';

  @override
  String get searchSuggestions => '搜索建议';

  @override
  String get searchUnsupported => '这个插件不支持搜索。';

  @override
  String get searchRecent => '最近搜索';

  @override
  String get searchRecentResults => '最近搜索结果';

  @override
  String get searchHot => '热门搜索';

  @override
  String get searchRemoveHistory => '从记录里删掉';

  @override
  String get searchNoSongs => '没有找到歌曲';

  @override
  String get searchNoAlbums => '没有找到专辑';

  @override
  String get searchNoArtists => '没有找到歌手';

  @override
  String get searchNoPlaylists => '没有找到歌单';

  @override
  String searchNoResults(String query) {
    return '没有找到「$query」';
  }

  @override
  String searchViewAllSongs(int count) {
    return '查看全部 $count 首歌';
  }

  @override
  String searchViewAllAlbums(int count) {
    return '查看全部 $count 张专辑';
  }

  @override
  String searchAllCount(int count) {
    return '全部 $count';
  }

  @override
  String searchQueueName(String query) {
    return '搜索「$query」';
  }

  @override
  String get commentSortHot => '热门';

  @override
  String get commentSortLatest => '最新';

  @override
  String get commentWrite => '写评论';

  @override
  String get commentEmpty => '还没有评论';

  @override
  String get commentLoadFailed => '评论加载失败';

  @override
  String get commentLikeFailed => '点赞失败';

  @override
  String get commentAnonymous => '匿名';

  @override
  String get commentReply => '回复';

  @override
  String get commentPosted => '评论已发布';

  @override
  String get commentReplyPosted => '回复已发布';

  @override
  String get commentPostFailed => '发布失败';

  @override
  String get commentWriteTo => '写给';

  @override
  String get commentPosting => '正在发布…';

  @override
  String get commentPost => '发布';

  @override
  String get commentPlaceholder => '写点什么…';

  @override
  String commentReplyPlaceholder(String name) {
    return '回复 $name…';
  }

  @override
  String get profileLocalUnsupported => '本地音乐没有个人主页。';

  @override
  String profileSourceUnsupported(String name) {
    return '「$name」没有个人主页。';
  }

  @override
  String profileSignInHint(String name) {
    return '登录「$name」后可以看到你的个人主页。';
  }

  @override
  String get profileTopArtists => '最常听的艺人';

  @override
  String get profileMostPlayed => '最常听';

  @override
  String get profileMyPlaylists => '我创建的歌单';

  @override
  String signOutConfirmTitle(String name) {
    return '退出「$name」？';
  }

  @override
  String get signOutConfirmMessage => '退出后这个源的音乐库、歌单和推荐都看不到了，\n重新登录就能回来。';

  @override
  String signInDialogTitle(String name) {
    return '登录$name';
  }

  @override
  String get signInQrFailed => '二维码生成失败';

  @override
  String get remoteNeedSignIn => '需要先登录';

  @override
  String remoteErrorKind(String kind) {
    return '出错了（$kind）';
  }

  @override
  String remotePluginMissing(String id) {
    return '插件 $id 没有加载。可以在设置里重新加载插件。';
  }

  @override
  String get remoteSwitchToLocalHint => '可以在设置里换回本地音乐';

  @override
  String get remoteNoDiscover => '这个插件没有发现页，可以用搜索找歌。';

  @override
  String get remoteNoHome => '这个插件没有首页，可以用搜索找歌。';

  @override
  String get remoteNoContent => '这里暂时没有内容。';

  @override
  String get remotePlayAlbumFailed => '没能播放这张专辑，稍后再试';

  @override
  String get greetingLateNight => '夜深了';

  @override
  String get greetingMorning => '早上好';

  @override
  String get greetingNoon => '中午好';

  @override
  String get greetingAfternoon => '下午好';

  @override
  String get greetingEvening => '晚上好';

  @override
  String get localRecentlyAdded => '最近添加';

  @override
  String get localArtistNotFound => '找不到这位艺人';

  @override
  String get localFileMovedOrDeleted => '文件已被移动或删除';

  @override
  String get timeJustNow => '刚刚';

  @override
  String timeMinutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count 天前';
  }

  @override
  String get timeToday => '今天';

  @override
  String get timeYesterday => '昨天';

  @override
  String dateYear(int year) {
    return '$year 年';
  }

  @override
  String dateYearMonth(int year, int month) {
    return '$year 年 $month 月';
  }

  @override
  String dateMonthDay(int month, int day) {
    return '$month 月 $day 日';
  }

  @override
  String dateYearMonthDay(int year, int month, int day) {
    return '$year 年 $month 月 $day 日';
  }

  @override
  String toastSignedInAs(String name) {
    return '已登录：$name';
  }

  @override
  String get toastNotSignedIn => '没有登录';

  @override
  String get toastSignOutFailed => '退出失败';

  @override
  String get toastPlayAlbumFailed => '放不了这张专辑';

  @override
  String get toastPlayPlaylistFailed => '放不了这个歌单';

  @override
  String toastPlaybackError(String error) {
    return '播放出错：$error';
  }

  @override
  String toastCannotPlayTrack(String title) {
    return '无法播放「$title」';
  }

  @override
  String toastStationEmpty(String name) {
    return '$name 暂时没有歌';
  }

  @override
  String toastStationOpenFailed(String name) {
    return '$name 打不开';
  }

  @override
  String toastAddedToPlaylist(String name) {
    return '已添加到「$name」';
  }

  @override
  String toastAddToPlaylistFailed(String name) {
    return '没能添加到「$name」';
  }

  @override
  String toastPlaylistCreated(String name) {
    return '已新建歌单「$name」';
  }

  @override
  String get toastCreatePlaylistFailed => '没能新建歌单';

  @override
  String get toastRemovedFromPlaylist => '已从歌单中删除';

  @override
  String get toastRemoveFromPlaylistFailed => '没能从歌单中删除';

  @override
  String toastPlaylistRenamed(String name) {
    return '已重命名为「$name」';
  }

  @override
  String get toastRenamePlaylistFailed => '没能重命名歌单';

  @override
  String toastPlaylistDeleted(String name) {
    return '已删除「$name」';
  }

  @override
  String get toastDeletePlaylistFailed => '没能删除歌单';

  @override
  String get toastMovePlaylistTrackFailed => '没能调整歌曲顺序';

  @override
  String get toastNoSimilarFound => '没找到相似的歌';

  @override
  String toastSimilarQueueName(String title) {
    return '「$title」的相似歌曲';
  }

  @override
  String get toastFindSimilarFailed => '没能找到相似的歌';

  @override
  String toastActionFailed(String title) {
    return '「$title」没有成功';
  }

  @override
  String get toastDisliked => '以后少推荐这样的歌';

  @override
  String toastDislikeFailed(String name) {
    return '没能告诉$name';
  }

  @override
  String get toastLikeFailed => '没能喜欢这首歌';

  @override
  String get toastUnlikeFailed => '没能取消喜欢';

  @override
  String get toastSaveAlbumFailed => '没能收藏这张专辑';

  @override
  String get toastUnsaveAlbumFailed => '没能取消收藏';

  @override
  String toastAlbumSaved(String title) {
    return '已收藏「$title」';
  }

  @override
  String get toastAlbumUnsaved => '已取消收藏';

  @override
  String get toastSavePlaylistFailed => '没能收藏这个歌单';

  @override
  String get toastUnsavePlaylistFailed => '没能取消收藏';

  @override
  String toastPlaylistSaved(String title) {
    return '已收藏「$title」';
  }

  @override
  String get toastPlaylistUnsaved => '已取消收藏';

  @override
  String sourceErrUnsupported(String name, String op) {
    return '$name 不支持 $op';
  }

  @override
  String sourceErrNotFound(String source) {
    return '找不到源 $source';
  }

  @override
  String get settingsReplayGain => '音量均衡';

  @override
  String get settingsReplayGainHint => '让不同歌曲听起来一样响';

  @override
  String get gainModeOff => '关闭';

  @override
  String get gainModeTrack => '按单曲';

  @override
  String get gainModeAlbum => '按专辑';

  @override
  String get gainModeSmart => '智能';

  @override
  String get gainModeOffInfo => '按歌曲本来的音量播放，不做调整。';

  @override
  String get gainModeTrackInfo => '每首歌各自调到差不多的响度。适合随机播放，或者歌单里的歌来自不同专辑。';

  @override
  String get gainModeAlbumInfo => '整张专辑一起调，专辑里歌曲之间的轻重对比保持原样。适合完整地听专辑。';

  @override
  String get gainModeSmartInfo => '按顺序播放一张专辑时用「按专辑」，其他时候（随机、歌单、电台）用「按单曲」。';

  @override
  String get gainModeNote => '歌曲文件里要有 ReplayGain 标签，或者插件提供了响度信息；都没有的歌曲不调整。';

  @override
  String get settingsEqualizer => '均衡器';

  @override
  String get eqPresetFlat => '平直';

  @override
  String get eqPresetPop => '流行';

  @override
  String get eqPresetRock => '摇滚';

  @override
  String get eqPresetVocal => '人声';

  @override
  String get eqPresetBassBoost => '低音增强';

  @override
  String get eqPresetTrebleBoost => '高音增强';

  @override
  String get eqPresetClassical => '古典';

  @override
  String get eqPresetJazz => '爵士';

  @override
  String get eqPresetElectronic => '电子';

  @override
  String get eqPresetCustom => '自定义';

  @override
  String get sleepTimer => '睡眠定时';

  @override
  String sleepMinutes(int n) {
    return '$n 分钟';
  }

  @override
  String get sleepCustom => '自定义…';

  @override
  String get sleepAfterTrack => '放完这首';

  @override
  String get sleepOff => '关闭定时';

  @override
  String sleepLeft(String time) {
    return '剩余 $time';
  }

  @override
  String get sleepCustomTitle => '定时停止播放';

  @override
  String get sleepCustomPlaceholder => '分钟数';

  @override
  String get sleepCustomAction => '开始';

  @override
  String toastSleepIn(int n) {
    return '$n 分钟后停止播放';
  }

  @override
  String get toastSleepAfterTrack => '放完这首后停止播放';

  @override
  String get toastSleepOff => '已关闭睡眠定时';

  @override
  String get shortcutEnableGlobal => '启用全局快捷键';

  @override
  String get shortcutResetDefaults => '恢复默认';

  @override
  String get shortcutColumnAction => '操作';

  @override
  String get shortcutScopeApp => '应用内';

  @override
  String get shortcutScopeGlobal => '全局';

  @override
  String get shortcutUnset => '未设置';

  @override
  String get shortcutOpenSearch => '打开搜索';

  @override
  String get shortcutModifiers => '修饰键';

  @override
  String get shortcutMainKey => '主键';

  @override
  String get shortcutMoreKeys => '更多按键';

  @override
  String get shortcutCommonKeys => '常用按键';

  @override
  String get shortcutClear => '清除';

  @override
  String get shortcutReplace => '替换';

  @override
  String shortcutConflictUsedBy(String action) {
    return '已用于「$action」';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get navHome => '首頁';

  @override
  String get navDiscover => '探索';

  @override
  String get navLibrary => '音樂庫';

  @override
  String get navSearch => '搜尋';

  @override
  String get navSearchPage => '搜尋頁';

  @override
  String get navSettings => '設定';

  @override
  String get actionPlay => '播放';

  @override
  String get actionPause => '暫停';

  @override
  String get actionPlayAll => '播放全部';

  @override
  String get actionShuffle => '隨機播放';

  @override
  String get actionNext => '下一首';

  @override
  String get actionPrev => '上一首';

  @override
  String get actionLike => '喜歡';

  @override
  String get actionUnlike => '取消喜歡';

  @override
  String get actionSaveAlbum => '收藏專輯';

  @override
  String get actionSavePlaylist => '收藏歌單';

  @override
  String get actionUnsave => '取消收藏';

  @override
  String get actionFollow => '追蹤';

  @override
  String get actionFollowing => '已追蹤';

  @override
  String get actionUnfollow => '取消追蹤';

  @override
  String get actionMore => '更多';

  @override
  String get actionBack => '返回';

  @override
  String get actionClose => '關閉';

  @override
  String get windowMinimize => '最小化';

  @override
  String get windowMaximize => '最大化';

  @override
  String get windowRestore => '還原';

  @override
  String get actionCancel => '取消';

  @override
  String get actionConfirm => '確定';

  @override
  String get actionClear => '清除';

  @override
  String get actionClearShort => '清空';

  @override
  String get actionRetry => '重試';

  @override
  String get actionOpen => '開啟';

  @override
  String get actionReset => '重設';

  @override
  String get actionAdd => '新增';

  @override
  String get actionSelect => '選擇';

  @override
  String get actionAll => '全部';

  @override
  String get actionCollapse => '收合';

  @override
  String get actionExpandAllCategories => '全部分類';

  @override
  String get actionPrevPage => '上一頁';

  @override
  String get actionNextPage => '下一頁';

  @override
  String get actionViewFullText => '檢視全文';

  @override
  String get actionSignIn => '登入';

  @override
  String get actionSignOut => '登出';

  @override
  String get actionManageSources => '管理音樂來源';

  @override
  String get actionGoSearch => '前往搜尋';

  @override
  String get actionLoadMore => '載入更多';

  @override
  String get stateLoading => '正在載入…';

  @override
  String get stateLoadingShort => '載入中…';

  @override
  String get stateLoadFailed => '載入失敗';

  @override
  String get stateCouldNotLoad => '無法載入';

  @override
  String get stateSigningIn => '正在登入…';

  @override
  String get stateSignedIn => '已登入';

  @override
  String get stateNotSignedIn => '未登入';

  @override
  String get stateCopied => '已複製';

  @override
  String get miniShuffleOn => '隨機播放：開';

  @override
  String get miniRepeatOn => '重複播放全部';

  @override
  String get miniRepeatOne => '單曲重複播放';

  @override
  String get miniRepeatOff => '不重複播放';

  @override
  String get miniQueue => '播放佇列';

  @override
  String get miniOpenNowPlaying => '開啟正在播放';

  @override
  String get miniMute => '靜音';

  @override
  String get npTitle => '正在播放';

  @override
  String get npComments => '評論';

  @override
  String get npSimilar => '相似歌曲';

  @override
  String npSimilarTo(String title) {
    return '與 $title 相似';
  }

  @override
  String get npNoSimilar => '找不到相似的歌曲';

  @override
  String get npUpNext => '接下來';

  @override
  String get npQueueEmpty => '佇列中沒有更多歌曲了';

  @override
  String get npFromPrefix => '來自 ';

  @override
  String get npViewAlbum => '檢視專輯';

  @override
  String get npViewArtist => '檢視藝人';

  @override
  String get menuPlayNext => '下一首播放';

  @override
  String get menuAddedNext => '將在下一首播放';

  @override
  String get menuAddToQueue => '加入播放佇列';

  @override
  String get menuAddedToQueue => '已加入播放佇列';

  @override
  String get menuAddToPlaylist => '加入歌單';

  @override
  String get menuCreatePlaylist => '建立歌單';

  @override
  String get menuPlaylistNamePlaceholder => '歌單名稱';

  @override
  String get menuCreateAndAdd => '建立並加入';

  @override
  String get menuPlaySimilar => '播放相似歌曲';

  @override
  String get menuDislike => '不喜歡';

  @override
  String get menuRemoveFromPlaylist => '從歌單中移除';

  @override
  String get menuRenamePlaylist => '重新命名歌單';

  @override
  String get menuDeletePlaylist => '刪除歌單';

  @override
  String get shortcutGroupPlayback => '播放';

  @override
  String get shortcutGroupMediaKeys => '媒體鍵';

  @override
  String get shortcutPlayPause => '播放 / 暫停';

  @override
  String get shortcutSpaceKey => '空白鍵';

  @override
  String get shortcutSeekForward => '快轉 5 秒';

  @override
  String get shortcutSeekBackward => '倒轉 5 秒';

  @override
  String get shortcutVolumeUp => '提高音量';

  @override
  String get shortcutVolumeDown => '降低音量';

  @override
  String get shortcutMute => '靜音';

  @override
  String get shortcutRepeat => '重複播放模式';

  @override
  String get shortcutLikeCurrent => '喜歡 / 取消喜歡';

  @override
  String get shortcutDismissOverlay => '收合正在播放，關閉彈窗';

  @override
  String get shortcutBack => '上一頁';

  @override
  String get shortcutForward => '下一頁';

  @override
  String get shortcutSwitchTab => '切換側邊欄頁面';

  @override
  String get shortcutMediaKeysLabel => '鍵盤媒體鍵與耳機按鍵';

  @override
  String get menuBarSettings => '設定…';

  @override
  String get menuBarView => '顯示';

  @override
  String get menuBarWindow => '視窗';

  @override
  String get swatchLilac => '丁香紫';

  @override
  String get swatchSky => '天藍';

  @override
  String get swatchMint => '薄荷';

  @override
  String get swatchSun => '日光';

  @override
  String get swatchRose => '玫瑰';

  @override
  String get swatchFlame => '橙焰';

  @override
  String get settingsGeneral => '一般';

  @override
  String get settingsShortcuts => '快速鍵';

  @override
  String get settingsAbout => '關於';

  @override
  String get settingsAppearance => '外觀';

  @override
  String get settingsLyrics => '歌詞';

  @override
  String get settingsPlayback => '播放';

  @override
  String get settingsStorage => '儲存空間';

  @override
  String get settingsAccentColor => '主題色';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLibraryDefaultPage => '音樂庫預設頁面';

  @override
  String get langSystem => '跟隨系統';

  @override
  String get settingsMiniLyric => '迷你播放器一律顯示歌詞';

  @override
  String get settingsKeepRunning => '關閉視窗後繼續在背景執行';

  @override
  String get settingsTrackChangeNotification => '切換歌曲時傳送系統通知';

  @override
  String get trayShowWindow => '顯示視窗';

  @override
  String get trayQuit => '結束';

  @override
  String get settingsDynamicIsland => '動態島';

  @override
  String get settingsDynamicIslandHint => '在螢幕頂部的瀏海處顯示正在播放，滑鼠移上去展開控制';

  @override
  String get settingsDockArt => '播放時將 Dock 圖像顯示為專輯封面';

  @override
  String aboutDownloadVersion(String version) {
    return '下載 $version';
  }

  @override
  String get aboutChecking => '正在檢查…';

  @override
  String get aboutCheckUpdate => '檢查更新';

  @override
  String get aboutAutoCheck => '自動檢查更新';

  @override
  String get aboutSourceAndFeedback => '原始碼與問題回報';

  @override
  String aboutVersion(String version) {
    return '版本 $version';
  }

  @override
  String get aboutLogs => '記錄檔';

  @override
  String get aboutLogsHint => '回報問題時附上';

  @override
  String get aboutOpenFolder => '開啟資料夾';

  @override
  String get aboutOpen => '開啟';

  @override
  String updaterNewVersion(String version) {
    return '發現新版本 $version';
  }

  @override
  String get updaterUpToDate => '已是最新版本';

  @override
  String get updaterCheckFailed => '檢查更新失敗';

  @override
  String storageCleared(String size) {
    return '已清除 $size 快取';
  }

  @override
  String storageLimit(String size) {
    return '/ $size 快取上限';
  }

  @override
  String storageApi(String size) {
    return 'API $size';
  }

  @override
  String storageAudio(String size) {
    return '音訊 $size';
  }

  @override
  String storageImage(String size) {
    return '圖片 $size';
  }

  @override
  String get storageClearing => '正在清除…';

  @override
  String get storageClearCache => '清除快取';

  @override
  String get storageCacheLimit => '快取上限';

  @override
  String get storageUnlimited => '不限';

  @override
  String get storageCategoryImages => '圖片快取';

  @override
  String get storageCategoryAudio => '音訊快取';

  @override
  String get storageCategoryApi => 'API 快取';

  @override
  String get storageCategoryCoverColors => '封面取色快取';

  @override
  String get storageCacheFolder => '快取資料夾';

  @override
  String get storageChangeFolder => '變更';

  @override
  String get storageFolderChanged => '已變更快取資料夾';

  @override
  String get sourceMusicSource => '音樂來源';

  @override
  String get sourceLocal => '本機音樂';

  @override
  String get sourceLocalDesc => '播放電腦上的音樂檔案';

  @override
  String get sourceBuiltIn => '內建';

  @override
  String get sourceInUse => '使用中';

  @override
  String get sourceScanning => '正在掃描…';

  @override
  String get sourceNoFolders => '未新增資料夾';

  @override
  String sourceFolderAlbums(int folders, int albums) {
    return '$folders 個資料夾，$albums 張專輯';
  }

  @override
  String get sourceAddFolderEllipsis => '新增音樂資料夾…';

  @override
  String get sourceAddFolder => '新增資料夾';

  @override
  String get sourceAddMusicFolder => '新增音樂資料夾';

  @override
  String get sourceRescan => '重新掃描';

  @override
  String get sourceMusicFolders => '音樂資料夾';

  @override
  String get sourceNoFoldersAdded => '尚未新增音樂資料夾';

  @override
  String get sourceOpenInFileManager => '在檔案管理員中開啟';

  @override
  String get sourceStopScanningFolder => '不再掃描此資料夾';

  @override
  String sourceSwitchedTo(String name) {
    return '已切換至「$name」';
  }

  @override
  String get sourceFolderAlreadyScanned => '此資料夾已在掃描範圍內';

  @override
  String get sourceNoMusicFound => '找不到音樂';

  @override
  String sourceScanningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '正在掃描… 已讀取 $countString 首';
  }

  @override
  String sourceFoldersUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '有 $countString 個資料夾無法讀取，已略過';
  }

  @override
  String get sourceFolderUnreadable => '無法讀取，已略過';

  @override
  String get sourceCancelScan => '取消掃描';

  @override
  String get sourceNotFound => '找不到此音樂來源';

  @override
  String pluginSignedInAs(String name) {
    return '已登入 $name';
  }

  @override
  String get tabSongs => '歌曲';

  @override
  String get tabAlbums => '專輯';

  @override
  String get tabPlaylists => '歌單';

  @override
  String get tabArtists => '藝人';

  @override
  String get tabArtistSearch => '歌手';

  @override
  String get sortTitleAZ => '標題 A-Z';

  @override
  String get sortTitleZA => '標題 Z-A';

  @override
  String get sortReleaseDate => '發行時間';

  @override
  String get sortDefault => '預設';

  @override
  String get sortAddedTime => '加入時間';

  @override
  String get sortArtistAZ => '藝人 A-Z';

  @override
  String get sortArtistZA => '藝人 Z-A';

  @override
  String get sortAlbumAZ => '專輯 A-Z';

  @override
  String get sortAlbumZA => '專輯 Z-A';

  @override
  String get libraryEmptyTitle => '音樂庫還是空的';

  @override
  String get libraryAddSource => '新增音樂來源';

  @override
  String get libraryNoAlbums => '還沒有專輯';

  @override
  String get libraryNoSongs => '還沒有歌曲';

  @override
  String get libraryNoPlaylists => '還沒有歌單';

  @override
  String get libraryNoArtists => '還沒有藝人';

  @override
  String get libraryEarlier => '更早';

  @override
  String get libraryCreatedByMe => '我建立的';

  @override
  String get libraryCollected => '收藏的';

  @override
  String countTracks(int count) {
    return '$count 首';
  }

  @override
  String countSongs(int count) {
    return '$count 首歌曲';
  }

  @override
  String countAlbums(int count) {
    return '$count 張專輯';
  }

  @override
  String countPlays(String count) {
    return '$count 次';
  }

  @override
  String countComments(String count) {
    return '$count 則評論';
  }

  @override
  String durationHours(int count) {
    return '$count 小時';
  }

  @override
  String durationMinutes(int count) {
    return '$count 分鐘';
  }

  @override
  String albumTracksDuration(int tracks, int minutes) {
    return '$tracks 首 · $minutes 分鐘';
  }

  @override
  String get albumNotFound => '找不到這張專輯';

  @override
  String get albumKindAlbum => '專輯';

  @override
  String get albumKindSingle => '單曲';

  @override
  String get albumKindCompilation => '精選輯';

  @override
  String get albumTracksTitle => '曲目';

  @override
  String albumReleasedIn(int year) {
    return '發行於 $year 年';
  }

  @override
  String albumReleasedOn(String date) {
    return '發行於 $date';
  }

  @override
  String artistFollowed(String name) {
    return '已追蹤 $name';
  }

  @override
  String get artistUnfollowed => '已取消追蹤';

  @override
  String get artistFollowFailed => '無法追蹤，請稍後再試';

  @override
  String get artistUnfollowFailed => '無法取消追蹤，請稍後再試';

  @override
  String get artistSimilar => '相似藝人';

  @override
  String artistHotTracksOf(String name) {
    return '$name 的熱門歌曲';
  }

  @override
  String get artistLatestRelease => '最新發行';

  @override
  String get artistHotTracks => '熱門歌曲';

  @override
  String get artistSinglesAndEps => '單曲與 EP';

  @override
  String get playlistSearchPlaceholder => '在歌單內搜尋';

  @override
  String playlistDeleteConfirmTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String get playlistDeleteConfirmMessage => '此歌單將被永久刪除。';

  @override
  String get playlistColTitle => '標題';

  @override
  String get playlistColAlbum => '專輯';

  @override
  String get playlistColAdded => '加入時間';

  @override
  String get playlistEmpty => '歌單裡還沒有歌';

  @override
  String playlistNoMatch(String query) {
    return '找不到「$query」';
  }

  @override
  String playlistTagCount(String tag, int count) {
    return '「$tag」有 $count 首';
  }

  @override
  String get searchPlaceholder => '搜尋歌曲、專輯、歌手與歌單';

  @override
  String get searchSuggestions => '搜尋建議';

  @override
  String get searchUnsupported => '此外掛不支援搜尋。';

  @override
  String get searchRecent => '最近搜尋';

  @override
  String get searchRecentResults => '最近搜尋結果';

  @override
  String get searchHot => '熱門搜尋';

  @override
  String get searchRemoveHistory => '從紀錄中移除';

  @override
  String get searchNoSongs => '找不到歌曲';

  @override
  String get searchNoAlbums => '找不到專輯';

  @override
  String get searchNoArtists => '找不到歌手';

  @override
  String get searchNoPlaylists => '找不到歌單';

  @override
  String searchNoResults(String query) {
    return '找不到「$query」';
  }

  @override
  String searchViewAllSongs(int count) {
    return '檢視全部 $count 首歌';
  }

  @override
  String searchViewAllAlbums(int count) {
    return '檢視全部 $count 張專輯';
  }

  @override
  String searchAllCount(int count) {
    return '全部 $count';
  }

  @override
  String searchQueueName(String query) {
    return '搜尋「$query」';
  }

  @override
  String get commentSortHot => '熱門';

  @override
  String get commentSortLatest => '最新';

  @override
  String get commentWrite => '寫評論';

  @override
  String get commentEmpty => '還沒有評論';

  @override
  String get commentLoadFailed => '評論載入失敗';

  @override
  String get commentLikeFailed => '按讚失敗';

  @override
  String get commentAnonymous => '匿名';

  @override
  String get commentReply => '回覆';

  @override
  String get commentPosted => '評論已發佈';

  @override
  String get commentReplyPosted => '回覆已發佈';

  @override
  String get commentPostFailed => '發佈失敗';

  @override
  String get commentWriteTo => '寫給';

  @override
  String get commentPosting => '正在發佈…';

  @override
  String get commentPost => '發佈';

  @override
  String get commentPlaceholder => '寫點什麼…';

  @override
  String commentReplyPlaceholder(String name) {
    return '回覆 $name…';
  }

  @override
  String get profileLocalUnsupported => '本機音樂沒有個人主頁。';

  @override
  String profileSourceUnsupported(String name) {
    return '「$name」沒有個人主頁。';
  }

  @override
  String profileSignInHint(String name) {
    return '登入「$name」後即可檢視您的個人主頁。';
  }

  @override
  String get profileTopArtists => '最常聽的藝人';

  @override
  String get profileMostPlayed => '最常聽';

  @override
  String get profileMyPlaylists => '我建立的歌單';

  @override
  String signOutConfirmTitle(String name) {
    return '登出「$name」？';
  }

  @override
  String get signOutConfirmMessage => '登出後此來源的音樂庫、歌單與推薦將無法檢視，\n重新登入即可恢復。';

  @override
  String signInDialogTitle(String name) {
    return '登入 $name';
  }

  @override
  String get signInQrFailed => 'QR Code 產生失敗';

  @override
  String get remoteNeedSignIn => '需要先登入';

  @override
  String remoteErrorKind(String kind) {
    return '發生錯誤（$kind）';
  }

  @override
  String remotePluginMissing(String id) {
    return '外掛 $id 未載入，可在設定中重新載入外掛。';
  }

  @override
  String get remoteSwitchToLocalHint => '可在設定中切換回本機音樂';

  @override
  String get remoteNoDiscover => '此外掛沒有探索頁，可使用搜尋找歌。';

  @override
  String get remoteNoHome => '此外掛沒有首頁，可使用搜尋找歌。';

  @override
  String get remoteNoContent => '這裡暫時沒有內容。';

  @override
  String get remotePlayAlbumFailed => '無法播放此專輯，請稍後再試';

  @override
  String get greetingLateNight => '夜深了';

  @override
  String get greetingMorning => '早安';

  @override
  String get greetingNoon => '午安';

  @override
  String get greetingAfternoon => '下午好';

  @override
  String get greetingEvening => '晚安';

  @override
  String get localRecentlyAdded => '最近新增';

  @override
  String get localArtistNotFound => '找不到這位藝人';

  @override
  String get localFileMovedOrDeleted => '檔案已被移動或刪除';

  @override
  String get timeJustNow => '剛剛';

  @override
  String timeMinutesAgo(int count) {
    return '$count 分鐘前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count 小時前';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count 天前';
  }

  @override
  String get timeToday => '今天';

  @override
  String get timeYesterday => '昨天';

  @override
  String dateYear(int year) {
    return '$year 年';
  }

  @override
  String dateYearMonth(int year, int month) {
    return '$year 年 $month 月';
  }

  @override
  String dateMonthDay(int month, int day) {
    return '$month 月 $day 日';
  }

  @override
  String dateYearMonthDay(int year, int month, int day) {
    return '$year 年 $month 月 $day 日';
  }

  @override
  String toastSignedInAs(String name) {
    return '已登入：$name';
  }

  @override
  String get toastNotSignedIn => '尚未登入';

  @override
  String get toastSignOutFailed => '登出失敗';

  @override
  String get toastPlayAlbumFailed => '無法播放此專輯';

  @override
  String get toastPlayPlaylistFailed => '無法播放此歌單';

  @override
  String toastPlaybackError(String error) {
    return '播放出錯：$error';
  }

  @override
  String toastCannotPlayTrack(String title) {
    return '無法播放「$title」';
  }

  @override
  String toastStationEmpty(String name) {
    return '$name 暫時沒有歌';
  }

  @override
  String toastStationOpenFailed(String name) {
    return '$name 無法開啟';
  }

  @override
  String toastAddedToPlaylist(String name) {
    return '已加入「$name」';
  }

  @override
  String toastAddToPlaylistFailed(String name) {
    return '無法加入「$name」';
  }

  @override
  String toastPlaylistCreated(String name) {
    return '已建立歌單「$name」';
  }

  @override
  String get toastCreatePlaylistFailed => '無法建立歌單';

  @override
  String get toastRemovedFromPlaylist => '已從歌單中移除';

  @override
  String get toastRemoveFromPlaylistFailed => '無法從歌單中移除';

  @override
  String toastPlaylistRenamed(String name) {
    return '已重新命名為「$name」';
  }

  @override
  String get toastRenamePlaylistFailed => '無法重新命名歌單';

  @override
  String toastPlaylistDeleted(String name) {
    return '已刪除「$name」';
  }

  @override
  String get toastDeletePlaylistFailed => '無法刪除歌單';

  @override
  String get toastMovePlaylistTrackFailed => '無法調整歌曲順序';

  @override
  String get toastNoSimilarFound => '找不到相似的歌';

  @override
  String toastSimilarQueueName(String title) {
    return '「$title」的相似歌曲';
  }

  @override
  String get toastFindSimilarFailed => '無法找到相似的歌';

  @override
  String toastActionFailed(String title) {
    return '「$title」未能成功';
  }

  @override
  String get toastDisliked => '之後會減少推薦這類歌曲';

  @override
  String toastDislikeFailed(String name) {
    return '無法通知 $name';
  }

  @override
  String get toastLikeFailed => '無法喜歡這首歌';

  @override
  String get toastUnlikeFailed => '無法取消喜歡';

  @override
  String get toastSaveAlbumFailed => '無法收藏此專輯';

  @override
  String get toastUnsaveAlbumFailed => '無法取消收藏';

  @override
  String toastAlbumSaved(String title) {
    return '已收藏「$title」';
  }

  @override
  String get toastAlbumUnsaved => '已取消收藏';

  @override
  String get toastSavePlaylistFailed => '無法收藏此歌單';

  @override
  String get toastUnsavePlaylistFailed => '無法取消收藏';

  @override
  String toastPlaylistSaved(String title) {
    return '已收藏「$title」';
  }

  @override
  String get toastPlaylistUnsaved => '已取消收藏';

  @override
  String sourceErrUnsupported(String name, String op) {
    return '$name 不支援 $op';
  }

  @override
  String sourceErrNotFound(String source) {
    return '找不到來源 $source';
  }

  @override
  String get settingsReplayGain => '音量均衡';

  @override
  String get settingsReplayGainHint => '讓不同歌曲聽起來一樣響';

  @override
  String get gainModeOff => '關閉';

  @override
  String get gainModeTrack => '依單曲';

  @override
  String get gainModeAlbum => '依專輯';

  @override
  String get gainModeSmart => '智慧';

  @override
  String get gainModeOffInfo => '依歌曲原本的音量播放，不做調整。';

  @override
  String get gainModeTrackInfo => '每首歌各自調到差不多的響度。適合隨機播放，或者歌單裡的歌來自不同專輯。';

  @override
  String get gainModeAlbumInfo => '整張專輯一起調，專輯裡歌曲之間的輕重對比保持原樣。適合完整地聽專輯。';

  @override
  String get gainModeSmartInfo => '依順序播放一張專輯時用「依專輯」，其他時候（隨機、歌單、電台）用「依單曲」。';

  @override
  String get gainModeNote => '歌曲檔案裡要有 ReplayGain 標籤，或者外掛提供了響度資訊；都沒有的歌曲不調整。';

  @override
  String get settingsEqualizer => '等化器';

  @override
  String get eqPresetFlat => '平直';

  @override
  String get eqPresetPop => '流行';

  @override
  String get eqPresetRock => '搖滾';

  @override
  String get eqPresetVocal => '人聲';

  @override
  String get eqPresetBassBoost => '低音增強';

  @override
  String get eqPresetTrebleBoost => '高音增強';

  @override
  String get eqPresetClassical => '古典';

  @override
  String get eqPresetJazz => '爵士';

  @override
  String get eqPresetElectronic => '電子';

  @override
  String get eqPresetCustom => '自訂';

  @override
  String get sleepTimer => '睡眠定時';

  @override
  String sleepMinutes(int n) {
    return '$n 分鐘';
  }

  @override
  String get sleepCustom => '自訂…';

  @override
  String get sleepAfterTrack => '播完這首';

  @override
  String get sleepOff => '關閉定時';

  @override
  String sleepLeft(String time) {
    return '剩餘 $time';
  }

  @override
  String get sleepCustomTitle => '定時停止播放';

  @override
  String get sleepCustomPlaceholder => '分鐘數';

  @override
  String get sleepCustomAction => '開始';

  @override
  String toastSleepIn(int n) {
    return '$n 分鐘後停止播放';
  }

  @override
  String get toastSleepAfterTrack => '播完這首後停止播放';

  @override
  String get toastSleepOff => '已關閉睡眠定時';

  @override
  String get shortcutEnableGlobal => '啟用全域快捷鍵';

  @override
  String get shortcutResetDefaults => '還原預設';

  @override
  String get shortcutColumnAction => '操作';

  @override
  String get shortcutScopeApp => '應用程式內';

  @override
  String get shortcutScopeGlobal => '全域';

  @override
  String get shortcutUnset => '未設定';

  @override
  String get shortcutOpenSearch => '開啟搜尋';

  @override
  String get shortcutModifiers => '修飾鍵';

  @override
  String get shortcutMainKey => '主鍵';

  @override
  String get shortcutMoreKeys => '更多按鍵';

  @override
  String get shortcutCommonKeys => '常用按鍵';

  @override
  String get shortcutClear => '清除';

  @override
  String get shortcutReplace => '取代';

  @override
  String shortcutConflictUsedBy(String action) {
    return '已用於「$action」';
  }
}
