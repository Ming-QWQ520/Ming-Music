// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get navHome => 'ホーム';

  @override
  String get navDiscover => '見つける';

  @override
  String get navLibrary => 'ライブラリ';

  @override
  String get navSearch => '検索';

  @override
  String get navSearchPage => '検索';

  @override
  String get navSettings => '設定';

  @override
  String get actionPlay => '再生';

  @override
  String get actionPause => '一時停止';

  @override
  String get actionPlayAll => 'すべて再生';

  @override
  String get actionShuffle => 'シャッフル';

  @override
  String get actionNext => '次の曲';

  @override
  String get actionPrev => '前の曲';

  @override
  String get actionLike => 'いいね';

  @override
  String get actionUnlike => 'いいねを解除';

  @override
  String get actionSaveAlbum => 'アルバムを保存';

  @override
  String get actionSavePlaylist => 'プレイリストを保存';

  @override
  String get actionUnsave => '保存を解除';

  @override
  String get actionFollow => 'フォロー';

  @override
  String get actionFollowing => 'フォロー中';

  @override
  String get actionUnfollow => 'フォロー解除';

  @override
  String get actionMore => 'その他';

  @override
  String get actionBack => '戻る';

  @override
  String get actionClose => '閉じる';

  @override
  String get windowMinimize => '最小化';

  @override
  String get windowMaximize => '最大化';

  @override
  String get windowRestore => '元に戻す (縮小)';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionConfirm => 'OK';

  @override
  String get actionClear => '消去';

  @override
  String get actionClearShort => '消去';

  @override
  String get actionRetry => '再試行';

  @override
  String get actionOpen => '開く';

  @override
  String get actionReset => 'リセット';

  @override
  String get actionAdd => '追加';

  @override
  String get actionSelect => '選択';

  @override
  String get actionAll => 'すべて';

  @override
  String get actionCollapse => '折りたたむ';

  @override
  String get actionExpandAllCategories => 'すべてのカテゴリ';

  @override
  String get actionPrevPage => '前のページ';

  @override
  String get actionNextPage => '次のページ';

  @override
  String get actionViewFullText => '全文を表示';

  @override
  String get actionSignIn => 'ログイン';

  @override
  String get actionSignOut => 'ログアウト';

  @override
  String get actionManageSources => '音楽ソースを管理';

  @override
  String get actionGoSearch => '検索へ';

  @override
  String get actionLoadMore => 'もっと読み込む';

  @override
  String get stateLoading => '読み込み中…';

  @override
  String get stateLoadingShort => '読み込み中…';

  @override
  String get stateLoadFailed => '読み込みに失敗しました';

  @override
  String get stateCouldNotLoad => '読み込めませんでした';

  @override
  String get stateSigningIn => 'ログイン中…';

  @override
  String get stateSignedIn => 'ログイン済み';

  @override
  String get stateNotSignedIn => '未ログイン';

  @override
  String get stateCopied => 'コピーしました';

  @override
  String get miniShuffleOn => 'シャッフル：オン';

  @override
  String get miniRepeatOn => 'リピート再生';

  @override
  String get miniRepeatOne => '1曲リピート';

  @override
  String get miniRepeatOff => 'リピートオフ';

  @override
  String get miniQueue => '再生キュー';

  @override
  String get miniOpenNowPlaying => '再生中画面を開く';

  @override
  String get miniMute => 'ミュート';

  @override
  String get npTitle => '再生中';

  @override
  String get npComments => 'コメント';

  @override
  String get npSimilar => '類似曲';

  @override
  String npSimilarTo(String title) {
    return '$title に似た曲';
  }

  @override
  String get npNoSimilar => '似た曲が見つかりませんでした';

  @override
  String get npUpNext => '次に再生';

  @override
  String get npQueueEmpty => 'キューにこれ以上曲がありません';

  @override
  String get npFromPrefix => '再生元：';

  @override
  String get npViewAlbum => 'アルバムを見る';

  @override
  String get npViewArtist => 'アーティストを見る';

  @override
  String get menuPlayNext => '次に再生';

  @override
  String get menuAddedNext => '次に再生に追加しました';

  @override
  String get menuAddToQueue => 'キューに追加';

  @override
  String get menuAddedToQueue => '再生キューに追加しました';

  @override
  String get menuAddToPlaylist => 'プレイリストに追加';

  @override
  String get menuCreatePlaylist => '新規プレイリスト';

  @override
  String get menuPlaylistNamePlaceholder => 'プレイリスト名';

  @override
  String get menuCreateAndAdd => '作成して追加';

  @override
  String get menuPlaySimilar => '類似曲を再生';

  @override
  String get menuDislike => '興味なし';

  @override
  String get menuRemoveFromPlaylist => 'プレイリストから削除';

  @override
  String get menuRenamePlaylist => 'プレイリスト名を変更';

  @override
  String get menuDeletePlaylist => 'プレイリストを削除';

  @override
  String get shortcutGroupPlayback => '再生';

  @override
  String get shortcutGroupMediaKeys => 'メディアキー';

  @override
  String get shortcutPlayPause => '再生 / 一時停止';

  @override
  String get shortcutSpaceKey => 'スペース';

  @override
  String get shortcutSeekForward => '5 秒進む';

  @override
  String get shortcutSeekBackward => '5 秒戻る';

  @override
  String get shortcutVolumeUp => '音量を上げる';

  @override
  String get shortcutVolumeDown => '音量を下げる';

  @override
  String get shortcutMute => 'ミュート';

  @override
  String get shortcutRepeat => 'リピートモード';

  @override
  String get shortcutLikeCurrent => '再生中の曲にいいね';

  @override
  String get shortcutDismissOverlay => '再生中画面・ダイアログを閉じる';

  @override
  String get shortcutBack => '戻る';

  @override
  String get shortcutForward => '進む';

  @override
  String get shortcutSwitchTab => 'サイドバーのタブを切替';

  @override
  String get shortcutMediaKeysLabel => 'キーボードのメディアキーとイヤホンボタン';

  @override
  String get menuBarSettings => '設定…';

  @override
  String get menuBarView => '表示';

  @override
  String get menuBarWindow => 'ウィンドウ';

  @override
  String get swatchLilac => 'ライラック';

  @override
  String get swatchSky => 'スカイ';

  @override
  String get swatchMint => 'ミント';

  @override
  String get swatchSun => 'サン';

  @override
  String get swatchRose => 'ローズ';

  @override
  String get swatchFlame => 'フレイム';

  @override
  String get settingsGeneral => '一般';

  @override
  String get settingsShortcuts => 'ショートカット';

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsLyrics => '歌詞';

  @override
  String get settingsPlayback => '再生';

  @override
  String get settingsStorage => 'ストレージ';

  @override
  String get settingsAccentColor => 'アクセントカラー';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLibraryDefaultPage => 'ライブラリのデフォルトページ';

  @override
  String get langSystem => 'システムに従う';

  @override
  String get settingsMiniLyric => 'ミニプレイヤーに常に歌詞を表示';

  @override
  String get settingsKeepRunning => 'ウィンドウを閉じてもバックグラウンドで実行';

  @override
  String get settingsTrackChangeNotification => '曲の切り替え時にシステム通知を表示';

  @override
  String get trayShowWindow => 'ウィンドウを表示';

  @override
  String get trayQuit => '終了';

  @override
  String get settingsDynamicIsland => 'ダイナミックアイランド';

  @override
  String get settingsDynamicIslandHint =>
      '画面上部のノッチ周りに再生中の曲を表示。マウスを重ねると操作パネルが開きます';

  @override
  String get settingsDockArt => '再生中は Dock アイコンをアルバムアートにする';

  @override
  String aboutDownloadVersion(String version) {
    return '$version をダウンロード';
  }

  @override
  String get aboutChecking => '確認中…';

  @override
  String get aboutCheckUpdate => 'アップデートを確認';

  @override
  String get aboutAutoCheck => 'アップデートを自動確認';

  @override
  String get aboutSourceAndFeedback => 'ソースコードとフィードバック';

  @override
  String aboutVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get aboutLogs => 'ログファイル';

  @override
  String get aboutLogsHint => '不具合の報告時に添付';

  @override
  String get aboutOpenFolder => 'フォルダを開く';

  @override
  String get aboutOpen => '開く';

  @override
  String updaterNewVersion(String version) {
    return '新バージョン $version が利用可能です';
  }

  @override
  String get updaterUpToDate => '最新バージョンです';

  @override
  String get updaterCheckFailed => 'アップデートの確認に失敗しました';

  @override
  String storageCleared(String size) {
    return '$size のキャッシュを消去しました';
  }

  @override
  String storageLimit(String size) {
    return '/ 上限 $size';
  }

  @override
  String storageApi(String size) {
    return 'API $size';
  }

  @override
  String storageAudio(String size) {
    return '音声 $size';
  }

  @override
  String storageImage(String size) {
    return '画像 $size';
  }

  @override
  String get storageClearing => '消去中…';

  @override
  String get storageClearCache => 'キャッシュを消去';

  @override
  String get storageCacheLimit => 'キャッシュ上限';

  @override
  String get storageUnlimited => '無制限';

  @override
  String get storageCategoryImages => '画像キャッシュ';

  @override
  String get storageCategoryAudio => '音声キャッシュ';

  @override
  String get storageCategoryApi => 'API キャッシュ';

  @override
  String get storageCategoryCoverColors => 'カバー色キャッシュ';

  @override
  String get storageCacheFolder => 'キャッシュフォルダ';

  @override
  String get storageChangeFolder => '変更';

  @override
  String get storageFolderChanged => 'キャッシュフォルダを変更しました';

  @override
  String get sourceMusicSource => '音楽ソース';

  @override
  String get sourceLocal => 'ローカル音楽';

  @override
  String get sourceLocalDesc => 'PC 内の音楽ファイルを再生';

  @override
  String get sourceBuiltIn => '内蔵';

  @override
  String get sourceInUse => '使用中';

  @override
  String get sourceScanning => 'スキャン中…';

  @override
  String get sourceNoFolders => 'フォルダ未追加';

  @override
  String sourceFolderAlbums(int folders, int albums) {
    return '$folders フォルダ、$albums アルバム';
  }

  @override
  String get sourceAddFolderEllipsis => '音楽フォルダを追加…';

  @override
  String get sourceAddFolder => 'フォルダを追加';

  @override
  String get sourceAddMusicFolder => '音楽フォルダを追加';

  @override
  String get sourceRescan => '再スキャン';

  @override
  String get sourceMusicFolders => '音楽フォルダ';

  @override
  String get sourceNoFoldersAdded => '音楽フォルダがまだ追加されていません';

  @override
  String get sourceOpenInFileManager => 'ファイルマネージャーで開く';

  @override
  String get sourceStopScanningFolder => 'このフォルダのスキャンを停止';

  @override
  String sourceSwitchedTo(String name) {
    return '「$name」に切り替えました';
  }

  @override
  String get sourceFolderAlreadyScanned => 'このフォルダは既にスキャン対象です';

  @override
  String get sourceNoMusicFound => '音楽が見つかりませんでした';

  @override
  String sourceScanningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'スキャン中… $countString 曲';
  }

  @override
  String sourceFoldersUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 個のフォルダを読み取れなかったため、スキップしました';
  }

  @override
  String get sourceFolderUnreadable => '読み取れないためスキップしました';

  @override
  String get sourceCancelScan => 'スキャンをキャンセル';

  @override
  String get sourceNotFound => 'この音楽ソースが見つかりません';

  @override
  String pluginSignedInAs(String name) {
    return '$name としてログイン中';
  }

  @override
  String get tabSongs => '曲';

  @override
  String get tabAlbums => 'アルバム';

  @override
  String get tabPlaylists => 'プレイリスト';

  @override
  String get tabArtists => 'アーティスト';

  @override
  String get tabArtistSearch => 'アーティスト';

  @override
  String get sortTitleAZ => 'タイトル A-Z';

  @override
  String get sortTitleZA => 'タイトル Z-A';

  @override
  String get sortReleaseDate => 'リリース日';

  @override
  String get sortDefault => 'デフォルト';

  @override
  String get sortAddedTime => '追加日';

  @override
  String get sortArtistAZ => 'アーティスト A-Z';

  @override
  String get sortArtistZA => 'アーティスト Z-A';

  @override
  String get sortAlbumAZ => 'アルバム A-Z';

  @override
  String get sortAlbumZA => 'アルバム Z-A';

  @override
  String get libraryEmptyTitle => 'ライブラリは空です';

  @override
  String get libraryAddSource => '音楽ソースを追加';

  @override
  String get libraryNoAlbums => 'アルバムがありません';

  @override
  String get libraryNoSongs => '曲がありません';

  @override
  String get libraryNoPlaylists => 'プレイリストがありません';

  @override
  String get libraryNoArtists => 'アーティストがいません';

  @override
  String get libraryEarlier => 'それ以前';

  @override
  String get libraryCreatedByMe => '作成したプレイリスト';

  @override
  String get libraryCollected => '保存済み';

  @override
  String countTracks(int count) {
    return '$count 曲';
  }

  @override
  String countSongs(int count) {
    return '$count 曲';
  }

  @override
  String countAlbums(int count) {
    return '$count アルバム';
  }

  @override
  String countPlays(String count) {
    return '$count 回';
  }

  @override
  String countComments(String count) {
    return '$count 件のコメント';
  }

  @override
  String durationHours(int count) {
    return '$count 時間';
  }

  @override
  String durationMinutes(int count) {
    return '$count 分';
  }

  @override
  String albumTracksDuration(int tracks, int minutes) {
    return '$tracks 曲 · $minutes 分';
  }

  @override
  String get albumNotFound => 'アルバムが見つかりません';

  @override
  String get albumKindAlbum => 'アルバム';

  @override
  String get albumKindSingle => 'シングル';

  @override
  String get albumKindCompilation => 'コンピレーション';

  @override
  String get albumTracksTitle => 'トラック';

  @override
  String albumReleasedIn(int year) {
    return '$year 年リリース';
  }

  @override
  String albumReleasedOn(String date) {
    return '$date リリース';
  }

  @override
  String artistFollowed(String name) {
    return '$name をフォローしました';
  }

  @override
  String get artistUnfollowed => 'フォローを解除しました';

  @override
  String get artistFollowFailed => 'フォローできませんでした。後でお試しください';

  @override
  String get artistUnfollowFailed => 'フォロー解除できませんでした。後でお試しください';

  @override
  String get artistSimilar => '似たアーティスト';

  @override
  String artistHotTracksOf(String name) {
    return '$name の人気曲';
  }

  @override
  String get artistLatestRelease => '最新リリース';

  @override
  String get artistHotTracks => '人気曲';

  @override
  String get artistSinglesAndEps => 'シングル & EP';

  @override
  String get playlistSearchPlaceholder => 'プレイリスト内を検索';

  @override
  String playlistDeleteConfirmTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get playlistDeleteConfirmMessage => 'このプレイリストは完全に削除されます。';

  @override
  String get playlistColTitle => 'タイトル';

  @override
  String get playlistColAlbum => 'アルバム';

  @override
  String get playlistColAdded => '追加日';

  @override
  String get playlistEmpty => 'プレイリストに曲がありません';

  @override
  String playlistNoMatch(String query) {
    return '「$query」に一致する曲はありません';
  }

  @override
  String playlistTagCount(String tag, int count) {
    return '「$tag」には $count 曲あります';
  }

  @override
  String get searchPlaceholder => '曲、アルバム、アーティスト、プレイリストを検索';

  @override
  String get searchSuggestions => '検索候補';

  @override
  String get searchUnsupported => 'このプラグインは検索に対応していません。';

  @override
  String get searchRecent => '最近の検索';

  @override
  String get searchRecentResults => '最近の検索結果';

  @override
  String get searchHot => '人気の検索';

  @override
  String get searchRemoveHistory => '履歴から削除';

  @override
  String get searchNoSongs => '曲が見つかりませんでした';

  @override
  String get searchNoAlbums => 'アルバムが見つかりませんでした';

  @override
  String get searchNoArtists => 'アーティストが見つかりませんでした';

  @override
  String get searchNoPlaylists => 'プレイリストが見つかりませんでした';

  @override
  String searchNoResults(String query) {
    return '「$query」の結果が見つかりませんでした';
  }

  @override
  String searchViewAllSongs(int count) {
    return '全 $count 曲を表示';
  }

  @override
  String searchViewAllAlbums(int count) {
    return '全 $count アルバムを表示';
  }

  @override
  String searchAllCount(int count) {
    return 'すべて $count';
  }

  @override
  String searchQueueName(String query) {
    return '検索「$query」';
  }

  @override
  String get commentSortHot => '人気順';

  @override
  String get commentSortLatest => '新着順';

  @override
  String get commentWrite => 'コメントを書く';

  @override
  String get commentEmpty => 'まだコメントはありません';

  @override
  String get commentLoadFailed => 'コメントの読み込みに失敗しました';

  @override
  String get commentLikeFailed => 'いいねに失敗しました';

  @override
  String get commentAnonymous => '匿名';

  @override
  String get commentReply => '返信';

  @override
  String get commentPosted => 'コメントを投稿しました';

  @override
  String get commentReplyPosted => '返信を投稿しました';

  @override
  String get commentPostFailed => '投稿に失敗しました';

  @override
  String get commentWriteTo => 'コメント先：';

  @override
  String get commentPosting => '投稿中…';

  @override
  String get commentPost => '投稿';

  @override
  String get commentPlaceholder => 'コメントを入力…';

  @override
  String commentReplyPlaceholder(String name) {
    return '$name に返信…';
  }

  @override
  String get profileLocalUnsupported => 'ローカル音楽にはプロフィールページがありません。';

  @override
  String profileSourceUnsupported(String name) {
    return '「$name」にはプロフィールページがありません。';
  }

  @override
  String profileSignInHint(String name) {
    return '「$name」にログインするとプロフィールを表示できます。';
  }

  @override
  String get profileTopArtists => 'よく聴くアーティスト';

  @override
  String get profileMostPlayed => 'よく聴く曲';

  @override
  String get profileMyPlaylists => '作成したプレイリスト';

  @override
  String signOutConfirmTitle(String name) {
    return '「$name」からログアウトしますか？';
  }

  @override
  String get signOutConfirmMessage =>
      'ログアウトするとこのソースのライブラリやプレイリストが表示されなくなります。\n再度ログインすると元に戻ります。';

  @override
  String signInDialogTitle(String name) {
    return '$name にログイン';
  }

  @override
  String get signInQrFailed => 'QR コードの生成に失敗しました';

  @override
  String get remoteNeedSignIn => 'ログインが必要です';

  @override
  String remoteErrorKind(String kind) {
    return 'エラー（$kind）';
  }

  @override
  String remotePluginMissing(String id) {
    return 'プラグイン $id が読み込まれていません。設定から再読み込みできます。';
  }

  @override
  String get remoteSwitchToLocalHint => '設定からローカル音楽に切り替えられます';

  @override
  String get remoteNoDiscover => 'このプラグインには見つけるページがありません。検索をお試しください。';

  @override
  String get remoteNoHome => 'このプラグインにはホームページがありません。検索をお試しください。';

  @override
  String get remoteNoContent => 'ここにはまだコンテンツがありません。';

  @override
  String get remotePlayAlbumFailed => 'このアルバムを再生できませんでした。後でお試しください';

  @override
  String get greetingLateNight => '夜更けですね';

  @override
  String get greetingMorning => 'おはようございます';

  @override
  String get greetingNoon => 'こんにちは';

  @override
  String get greetingAfternoon => 'こんにちは';

  @override
  String get greetingEvening => 'こんばんは';

  @override
  String get localRecentlyAdded => '最近追加した曲';

  @override
  String get localArtistNotFound => 'アーティストが見つかりません';

  @override
  String get localFileMovedOrDeleted => 'ファイルが移動または削除されました';

  @override
  String get timeJustNow => 'たった今';

  @override
  String timeMinutesAgo(int count) {
    return '$count 分前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count 時間前';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count 日前';
  }

  @override
  String get timeToday => '今日';

  @override
  String get timeYesterday => '昨日';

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
    return 'ログインしました：$name';
  }

  @override
  String get toastNotSignedIn => 'ログインしていません';

  @override
  String get toastSignOutFailed => 'ログアウトに失敗しました';

  @override
  String get toastPlayAlbumFailed => 'このアルバムを再生できません';

  @override
  String get toastPlayPlaylistFailed => 'このプレイリストを再生できません';

  @override
  String toastPlaybackError(String error) {
    return '再生エラー：$error';
  }

  @override
  String toastCannotPlayTrack(String title) {
    return '「$title」を再生できません';
  }

  @override
  String toastStationEmpty(String name) {
    return '$name に曲がありません';
  }

  @override
  String toastStationOpenFailed(String name) {
    return '$name を開けません';
  }

  @override
  String toastAddedToPlaylist(String name) {
    return '「$name」に追加しました';
  }

  @override
  String toastAddToPlaylistFailed(String name) {
    return '「$name」に追加できませんでした';
  }

  @override
  String toastPlaylistCreated(String name) {
    return 'プレイリスト「$name」を作成しました';
  }

  @override
  String get toastCreatePlaylistFailed => 'プレイリストを作成できませんでした';

  @override
  String get toastRemovedFromPlaylist => 'プレイリストから削除しました';

  @override
  String get toastRemoveFromPlaylistFailed => 'プレイリストから削除できませんでした';

  @override
  String toastPlaylistRenamed(String name) {
    return '「$name」に名前を変更しました';
  }

  @override
  String get toastRenamePlaylistFailed => 'プレイリスト名を変更できませんでした';

  @override
  String toastPlaylistDeleted(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get toastDeletePlaylistFailed => 'プレイリストを削除できませんでした';

  @override
  String get toastMovePlaylistTrackFailed => '曲の順序を変更できませんでした';

  @override
  String get toastNoSimilarFound => '似た曲が見つかりませんでした';

  @override
  String toastSimilarQueueName(String title) {
    return '「$title」に似た曲';
  }

  @override
  String get toastFindSimilarFailed => '似た曲を探せませんでした';

  @override
  String toastActionFailed(String title) {
    return '「$title」が失敗しました';
  }

  @override
  String get toastDisliked => '今後このような曲のおすすめを減らします';

  @override
  String toastDislikeFailed(String name) {
    return '$name に送信できませんでした';
  }

  @override
  String get toastLikeFailed => 'いいねできませんでした';

  @override
  String get toastUnlikeFailed => 'いいねを解除できませんでした';

  @override
  String get toastSaveAlbumFailed => 'アルバムを保存できませんでした';

  @override
  String get toastUnsaveAlbumFailed => '保存を解除できませんでした';

  @override
  String toastAlbumSaved(String title) {
    return '「$title」を保存しました';
  }

  @override
  String get toastAlbumUnsaved => '保存を解除しました';

  @override
  String get toastSavePlaylistFailed => 'プレイリストを保存できませんでした';

  @override
  String get toastUnsavePlaylistFailed => '保存を解除できませんでした';

  @override
  String toastPlaylistSaved(String title) {
    return '「$title」を保存しました';
  }

  @override
  String get toastPlaylistUnsaved => '保存を解除しました';

  @override
  String sourceErrUnsupported(String name, String op) {
    return '$name は $op に対応していません';
  }

  @override
  String sourceErrNotFound(String source) {
    return 'ソースが見つかりません：$source';
  }

  @override
  String get settingsReplayGain => '音量の均一化';

  @override
  String get settingsReplayGainHint => '曲ごとの音量差をなくします';

  @override
  String get gainModeOff => 'オフ';

  @override
  String get gainModeTrack => '曲ごと';

  @override
  String get gainModeAlbum => 'アルバムごと';

  @override
  String get gainModeSmart => 'スマート';

  @override
  String get gainModeOffInfo => '曲本来の音量のまま再生します。';

  @override
  String get gainModeTrackInfo =>
      '曲ごとに同じくらいの音量にそろえます。シャッフル再生や、いろいろなアルバムの曲が入ったプレイリストに向いています。';

  @override
  String get gainModeAlbumInfo =>
      'アルバム全体をまとめて調整するので、曲同士の音量の強弱はそのまま保たれます。アルバムを通して聴くときに向いています。';

  @override
  String get gainModeSmartInfo =>
      'アルバムを順番に再生するときは「アルバムごと」、それ以外（シャッフル、プレイリスト、ラジオ）は「曲ごと」を使います。';

  @override
  String get gainModeNote =>
      'ファイルに ReplayGain タグがあるか、プラグインが音量情報を提供している必要があります。どちらもない曲は調整されません。';

  @override
  String get settingsEqualizer => 'イコライザ';

  @override
  String get eqPresetFlat => 'フラット';

  @override
  String get eqPresetPop => 'ポップ';

  @override
  String get eqPresetRock => 'ロック';

  @override
  String get eqPresetVocal => 'ボーカル';

  @override
  String get eqPresetBassBoost => '低音ブースト';

  @override
  String get eqPresetTrebleBoost => '高音ブースト';

  @override
  String get eqPresetClassical => 'クラシック';

  @override
  String get eqPresetJazz => 'ジャズ';

  @override
  String get eqPresetElectronic => 'エレクトロニック';

  @override
  String get eqPresetCustom => 'カスタム';

  @override
  String get sleepTimer => 'スリープタイマー';

  @override
  String sleepMinutes(int n) {
    return '$n 分';
  }

  @override
  String get sleepCustom => 'カスタム…';

  @override
  String get sleepAfterTrack => 'この曲の終わりまで';

  @override
  String get sleepOff => 'タイマーをオフ';

  @override
  String sleepLeft(String time) {
    return '残り $time';
  }

  @override
  String get sleepCustomTitle => '再生を停止するまで';

  @override
  String get sleepCustomPlaceholder => '分';

  @override
  String get sleepCustomAction => '開始';

  @override
  String toastSleepIn(int n) {
    return '$n 分後に再生を停止します';
  }

  @override
  String get toastSleepAfterTrack => 'この曲の終わりで再生を停止します';

  @override
  String get toastSleepOff => 'スリープタイマーをオフにしました';

  @override
  String get shortcutEnableGlobal => 'グローバルショートカットを有効にする';

  @override
  String get shortcutResetDefaults => 'デフォルトに戻す';

  @override
  String get shortcutColumnAction => '操作';

  @override
  String get shortcutScopeApp => 'アプリ内';

  @override
  String get shortcutScopeGlobal => 'グローバル';

  @override
  String get shortcutUnset => '未設定';

  @override
  String get shortcutOpenSearch => '検索を開く';

  @override
  String get shortcutModifiers => '修飾キー';

  @override
  String get shortcutMainKey => 'メインキー';

  @override
  String get shortcutMoreKeys => 'その他のキー';

  @override
  String get shortcutCommonKeys => 'よく使うキー';

  @override
  String get shortcutClear => 'クリア';

  @override
  String get shortcutReplace => '置き換える';

  @override
  String shortcutConflictUsedBy(String action) {
    return '「$action」で使用中';
  }
}
