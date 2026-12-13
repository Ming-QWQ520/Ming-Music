// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get navHome => '홈';

  @override
  String get navDiscover => '탐색';

  @override
  String get navLibrary => '보관함';

  @override
  String get navSearch => '검색';

  @override
  String get navSearchPage => '검색';

  @override
  String get navSettings => '설정';

  @override
  String get actionPlay => '재생';

  @override
  String get actionPause => '일시정지';

  @override
  String get actionPlayAll => '모두 재생';

  @override
  String get actionShuffle => '셔플';

  @override
  String get actionNext => '다음 곡';

  @override
  String get actionPrev => '이전 곡';

  @override
  String get actionLike => '좋아요';

  @override
  String get actionUnlike => '좋아요 취소';

  @override
  String get actionSaveAlbum => '앨범 저장';

  @override
  String get actionSavePlaylist => '플레이리스트 저장';

  @override
  String get actionUnsave => '저장 취소';

  @override
  String get actionFollow => '팔로우';

  @override
  String get actionFollowing => '팔로잉';

  @override
  String get actionUnfollow => '팔로우 취소';

  @override
  String get actionMore => '더 보기';

  @override
  String get actionBack => '뒤로';

  @override
  String get actionClose => '닫기';

  @override
  String get windowMinimize => '최소화';

  @override
  String get windowMaximize => '최대화';

  @override
  String get windowRestore => '이전 크기로 복원';

  @override
  String get actionCancel => '취소';

  @override
  String get actionConfirm => '확인';

  @override
  String get actionClear => '지우기';

  @override
  String get actionClearShort => '비우기';

  @override
  String get actionRetry => '다시 시도';

  @override
  String get actionOpen => '열기';

  @override
  String get actionReset => '초기화';

  @override
  String get actionAdd => '추가';

  @override
  String get actionSelect => '선택';

  @override
  String get actionAll => '전체';

  @override
  String get actionCollapse => '접기';

  @override
  String get actionExpandAllCategories => '모든 카테고리';

  @override
  String get actionPrevPage => '이전 페이지';

  @override
  String get actionNextPage => '다음 페이지';

  @override
  String get actionViewFullText => '전체 보기';

  @override
  String get actionSignIn => '로그인';

  @override
  String get actionSignOut => '로그아웃';

  @override
  String get actionManageSources => '음악 소스 관리';

  @override
  String get actionGoSearch => '검색으로 이동';

  @override
  String get actionLoadMore => '더 불러오기';

  @override
  String get stateLoading => '불러오는 중…';

  @override
  String get stateLoadingShort => '로딩 중…';

  @override
  String get stateLoadFailed => '불러오기 실패';

  @override
  String get stateCouldNotLoad => '불러올 수 없습니다';

  @override
  String get stateSigningIn => '로그인 중…';

  @override
  String get stateSignedIn => '로그인됨';

  @override
  String get stateNotSignedIn => '로그인되지 않음';

  @override
  String get stateCopied => '복사됨';

  @override
  String get miniShuffleOn => '셔플: 켜짐';

  @override
  String get miniRepeatOn => '전체 반복';

  @override
  String get miniRepeatOne => '한 곡 반복';

  @override
  String get miniRepeatOff => '반복 끄기';

  @override
  String get miniQueue => '재생목록';

  @override
  String get miniOpenNowPlaying => '지금 재생 중 열기';

  @override
  String get miniMute => '음소거';

  @override
  String get npTitle => '지금 재생 중';

  @override
  String get npComments => '댓글';

  @override
  String get npSimilar => '비슷한 곡';

  @override
  String npSimilarTo(String title) {
    return '$title과(와) 비슷한 곡';
  }

  @override
  String get npNoSimilar => '비슷한 곡을 찾지 못했습니다';

  @override
  String get npUpNext => '다음 재생';

  @override
  String get npQueueEmpty => '재생목록에 더 이상 곡이 없습니다';

  @override
  String get npFromPrefix => '출처: ';

  @override
  String get npViewAlbum => '앨범 보기';

  @override
  String get npViewArtist => '아티스트 보기';

  @override
  String get menuPlayNext => '다음에 재생';

  @override
  String get menuAddedNext => '다음 곡으로 추가됨';

  @override
  String get menuAddToQueue => '재생목록에 추가';

  @override
  String get menuAddedToQueue => '재생목록에 추가됨';

  @override
  String get menuAddToPlaylist => '플레이리스트에 추가';

  @override
  String get menuCreatePlaylist => '새 플레이리스트';

  @override
  String get menuPlaylistNamePlaceholder => '플레이리스트 이름';

  @override
  String get menuCreateAndAdd => '만들고 추가';

  @override
  String get menuPlaySimilar => '비슷한 곡 재생';

  @override
  String get menuDislike => '관심 없음';

  @override
  String get menuRemoveFromPlaylist => '플레이리스트에서 삭제';

  @override
  String get menuRenamePlaylist => '플레이리스트 이름 변경';

  @override
  String get menuDeletePlaylist => '플레이리스트 삭제';

  @override
  String get shortcutGroupPlayback => '재생';

  @override
  String get shortcutGroupMediaKeys => '미디어 키';

  @override
  String get shortcutPlayPause => '재생 / 일시정지';

  @override
  String get shortcutSpaceKey => '스페이스';

  @override
  String get shortcutSeekForward => '5초 앞으로';

  @override
  String get shortcutSeekBackward => '5초 뒤로';

  @override
  String get shortcutVolumeUp => '볼륨 높이기';

  @override
  String get shortcutVolumeDown => '볼륨 낮추기';

  @override
  String get shortcutMute => '음소거';

  @override
  String get shortcutRepeat => '반복 모드';

  @override
  String get shortcutLikeCurrent => '현재 곡 좋아요';

  @override
  String get shortcutDismissOverlay => '재생 화면 / 팝업 닫기';

  @override
  String get shortcutBack => '뒤로';

  @override
  String get shortcutForward => '앞으로';

  @override
  String get shortcutSwitchTab => '사이드바 탭 전환';

  @override
  String get shortcutMediaKeysLabel => '키보드 미디어 키 및 이어폰 버튼';

  @override
  String get menuBarSettings => '설정…';

  @override
  String get menuBarView => '보기';

  @override
  String get menuBarWindow => '윈도우';

  @override
  String get swatchLilac => '라일락';

  @override
  String get swatchSky => '스카이';

  @override
  String get swatchMint => '민트';

  @override
  String get swatchSun => '선';

  @override
  String get swatchRose => '로즈';

  @override
  String get swatchFlame => '플레임';

  @override
  String get settingsGeneral => '일반';

  @override
  String get settingsShortcuts => '단축키';

  @override
  String get settingsAbout => '정보';

  @override
  String get settingsAppearance => '외관';

  @override
  String get settingsLyrics => '가사';

  @override
  String get settingsPlayback => '재생';

  @override
  String get settingsStorage => '저장 공간';

  @override
  String get settingsAccentColor => '강조 색상';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLibraryDefaultPage => '보관함 기본 페이지';

  @override
  String get langSystem => '시스템 설정 따르기';

  @override
  String get settingsMiniLyric => '미니 플레이어에 항상 가사 표시';

  @override
  String get settingsKeepRunning => '창을 닫아도 백그라운드에서 계속 실행';

  @override
  String get settingsTrackChangeNotification => '곡 변경 시 시스템 알림 표시';

  @override
  String get trayShowWindow => '창 표시';

  @override
  String get trayQuit => '종료';

  @override
  String get settingsDynamicIsland => '다이내믹 아일랜드';

  @override
  String get settingsDynamicIslandHint =>
      '화면 상단 노치 주변에 재생 중인 곡을 표시하고, 마우스를 올리면 컨트롤이 펼쳐집니다';

  @override
  String get settingsDockArt => '재생 중 Dock 아이콘을 앨범 아트로 표시';

  @override
  String aboutDownloadVersion(String version) {
    return '$version 다운로드';
  }

  @override
  String get aboutChecking => '확인 중…';

  @override
  String get aboutCheckUpdate => '업데이트 확인';

  @override
  String get aboutAutoCheck => '자동으로 업데이트 확인';

  @override
  String get aboutSourceAndFeedback => '소스 코드 및 피드백';

  @override
  String aboutVersion(String version) {
    return '버전 $version';
  }

  @override
  String get aboutLogs => '로그 파일';

  @override
  String get aboutLogsHint => '문제 신고 시 첨부';

  @override
  String get aboutOpenFolder => '폴더 열기';

  @override
  String get aboutOpen => '열기';

  @override
  String updaterNewVersion(String version) {
    return '새 버전 $version 사용 가능';
  }

  @override
  String get updaterUpToDate => '최신 버전입니다';

  @override
  String get updaterCheckFailed => '업데이트 확인 실패';

  @override
  String storageCleared(String size) {
    return '캐시 $size를 지웠습니다';
  }

  @override
  String storageLimit(String size) {
    return '/ $size 한도';
  }

  @override
  String storageApi(String size) {
    return 'API $size';
  }

  @override
  String storageAudio(String size) {
    return '오디오 $size';
  }

  @override
  String storageImage(String size) {
    return '이미지 $size';
  }

  @override
  String get storageClearing => '지우는 중…';

  @override
  String get storageClearCache => '캐시 지우기';

  @override
  String get storageCacheLimit => '캐시 한도';

  @override
  String get storageUnlimited => '제한 없음';

  @override
  String get storageCategoryImages => '이미지 캐시';

  @override
  String get storageCategoryAudio => '오디오 캐시';

  @override
  String get storageCategoryApi => 'API 캐시';

  @override
  String get storageCategoryCoverColors => '커버 색상 캐시';

  @override
  String get storageCacheFolder => '캐시 폴더';

  @override
  String get storageChangeFolder => '변경';

  @override
  String get storageFolderChanged => '캐시 폴더가 변경되었습니다';

  @override
  String get sourceMusicSource => '음악 소스';

  @override
  String get sourceLocal => '로컬 음악';

  @override
  String get sourceLocalDesc => '컴퓨터에 저장된 음악 파일 재생';

  @override
  String get sourceBuiltIn => '내장';

  @override
  String get sourceInUse => '사용 중';

  @override
  String get sourceScanning => '스캔 중…';

  @override
  String get sourceNoFolders => '추가된 폴더 없음';

  @override
  String sourceFolderAlbums(int folders, int albums) {
    return '폴더 $folders개, 앨범 $albums개';
  }

  @override
  String get sourceAddFolderEllipsis => '음악 폴더 추가…';

  @override
  String get sourceAddFolder => '폴더 추가';

  @override
  String get sourceAddMusicFolder => '음악 폴더 추가';

  @override
  String get sourceRescan => '다시 스캔';

  @override
  String get sourceMusicFolders => '음악 폴더';

  @override
  String get sourceNoFoldersAdded => '아직 추가된 음악 폴더가 없습니다';

  @override
  String get sourceOpenInFileManager => '파일 관리자에서 열기';

  @override
  String get sourceStopScanningFolder => '이 폴더 스캔 중지';

  @override
  String sourceSwitchedTo(String name) {
    return '\"$name\"(으)로 전환됨';
  }

  @override
  String get sourceFolderAlreadyScanned => '이 폴더는 이미 스캔 대상에 포함되어 있습니다';

  @override
  String get sourceNoMusicFound => '음악을 찾지 못했습니다';

  @override
  String sourceScanningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '스캔 중… $countString곡';
  }

  @override
  String sourceFoldersUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '폴더 $countString개를 읽을 수 없어 건너뛰었습니다';
  }

  @override
  String get sourceFolderUnreadable => '읽을 수 없어 건너뜀';

  @override
  String get sourceCancelScan => '스캔 취소';

  @override
  String get sourceNotFound => '음악 소스를 찾을 수 없습니다';

  @override
  String pluginSignedInAs(String name) {
    return '$name(으)로 로그인됨';
  }

  @override
  String get tabSongs => '노래';

  @override
  String get tabAlbums => '앨범';

  @override
  String get tabPlaylists => '플레이리스트';

  @override
  String get tabArtists => '아티스트';

  @override
  String get tabArtistSearch => '아티스트';

  @override
  String get sortTitleAZ => '제목 A-Z';

  @override
  String get sortTitleZA => '제목 Z-A';

  @override
  String get sortReleaseDate => '발매일';

  @override
  String get sortDefault => '기본';

  @override
  String get sortAddedTime => '추가된 날짜';

  @override
  String get sortArtistAZ => '아티스트 A-Z';

  @override
  String get sortArtistZA => '아티스트 Z-A';

  @override
  String get sortAlbumAZ => '앨범 A-Z';

  @override
  String get sortAlbumZA => '앨범 Z-A';

  @override
  String get libraryEmptyTitle => '보관함이 비어 있습니다';

  @override
  String get libraryAddSource => '음악 소스 추가';

  @override
  String get libraryNoAlbums => '아직 앨범이 없습니다';

  @override
  String get libraryNoSongs => '아직 노래가 없습니다';

  @override
  String get libraryNoPlaylists => '아직 플레이리스트가 없습니다';

  @override
  String get libraryNoArtists => '아직 아티스트가 없습니다';

  @override
  String get libraryEarlier => '이전';

  @override
  String get libraryCreatedByMe => '내가 만든 항목';

  @override
  String get libraryCollected => '저장한 항목';

  @override
  String countTracks(int count) {
    return '$count곡';
  }

  @override
  String countSongs(int count) {
    return '$count곡';
  }

  @override
  String countAlbums(int count) {
    return '앨범 $count개';
  }

  @override
  String countPlays(String count) {
    return '$count회';
  }

  @override
  String countComments(String count) {
    return '댓글 $count개';
  }

  @override
  String durationHours(int count) {
    return '$count시간';
  }

  @override
  String durationMinutes(int count) {
    return '$count분';
  }

  @override
  String albumTracksDuration(int tracks, int minutes) {
    return '$tracks곡 · $minutes분';
  }

  @override
  String get albumNotFound => '앨범을 찾을 수 없습니다';

  @override
  String get albumKindAlbum => '앨범';

  @override
  String get albumKindSingle => '싱글';

  @override
  String get albumKindCompilation => '컴필레이션';

  @override
  String get albumTracksTitle => '트랙';

  @override
  String albumReleasedIn(int year) {
    return '$year년 발매';
  }

  @override
  String albumReleasedOn(String date) {
    return '$date 발매';
  }

  @override
  String artistFollowed(String name) {
    return '$name을(를) 팔로우했습니다';
  }

  @override
  String get artistUnfollowed => '팔로우를 취소했습니다';

  @override
  String get artistFollowFailed => '팔로우할 수 없습니다. 나중에 다시 시도하세요';

  @override
  String get artistUnfollowFailed => '팔로우 취소할 수 없습니다. 나중에 다시 시도하세요';

  @override
  String get artistSimilar => '비슷한 아티스트';

  @override
  String artistHotTracksOf(String name) {
    return '$name의 인기곡';
  }

  @override
  String get artistLatestRelease => '최신 발매';

  @override
  String get artistHotTracks => '인기곡';

  @override
  String get artistSinglesAndEps => '싱글 및 EP';

  @override
  String get playlistSearchPlaceholder => '플레이리스트 내 검색';

  @override
  String playlistDeleteConfirmTitle(String name) {
    return '‘$name’을(를) 삭제할까요?';
  }

  @override
  String get playlistDeleteConfirmMessage => '이 플레이리스트는 영구적으로 삭제됩니다.';

  @override
  String get playlistColTitle => '제목';

  @override
  String get playlistColAlbum => '앨범';

  @override
  String get playlistColAdded => '추가된 날짜';

  @override
  String get playlistEmpty => '플레이리스트에 노래가 없습니다';

  @override
  String playlistNoMatch(String query) {
    return '\"$query\"에 대한 결과가 없습니다';
  }

  @override
  String playlistTagCount(String tag, int count) {
    return '\"$tag\"에 $count곡이 있습니다';
  }

  @override
  String get searchPlaceholder => '노래, 앨범, 아티스트, 플레이리스트 검색';

  @override
  String get searchSuggestions => '검색 제안';

  @override
  String get searchUnsupported => '이 플러그인은 검색을 지원하지 않습니다.';

  @override
  String get searchRecent => '최근 검색';

  @override
  String get searchRecentResults => '최근 검색 결과';

  @override
  String get searchHot => '인기 검색어';

  @override
  String get searchRemoveHistory => '기록에서 삭제';

  @override
  String get searchNoSongs => '곡을 찾을 수 없습니다';

  @override
  String get searchNoAlbums => '앨범을 찾을 수 없습니다';

  @override
  String get searchNoArtists => '아티스트를 찾을 수 없습니다';

  @override
  String get searchNoPlaylists => '플레이리스트를 찾을 수 없습니다';

  @override
  String searchNoResults(String query) {
    return '\"$query\"에 대한 검색 결과가 없습니다';
  }

  @override
  String searchViewAllSongs(int count) {
    return '노래 $count곡 모두 보기';
  }

  @override
  String searchViewAllAlbums(int count) {
    return '앨범 $count개 모두 보기';
  }

  @override
  String searchAllCount(int count) {
    return '전체 $count';
  }

  @override
  String searchQueueName(String query) {
    return '검색 \"$query\"';
  }

  @override
  String get commentSortHot => '인기순';

  @override
  String get commentSortLatest => '최신순';

  @override
  String get commentWrite => '댓글 작성';

  @override
  String get commentEmpty => '아직 댓글이 없습니다';

  @override
  String get commentLoadFailed => '댓글을 불러오지 못했습니다';

  @override
  String get commentLikeFailed => '좋아요 실패';

  @override
  String get commentAnonymous => '익명';

  @override
  String get commentReply => '답글';

  @override
  String get commentPosted => '댓글이 등록되었습니다';

  @override
  String get commentReplyPosted => '답글이 등록되었습니다';

  @override
  String get commentPostFailed => '등록 실패';

  @override
  String get commentWriteTo => '작성 대상:';

  @override
  String get commentPosting => '등록 중…';

  @override
  String get commentPost => '등록';

  @override
  String get commentPlaceholder => '댓글을 입력하세요…';

  @override
  String commentReplyPlaceholder(String name) {
    return '$name님에게 답글…';
  }

  @override
  String get profileLocalUnsupported => '로컬 음악에는 프로필 페이지가 없습니다.';

  @override
  String profileSourceUnsupported(String name) {
    return '\"$name\"에는 프로필 페이지가 없습니다.';
  }

  @override
  String profileSignInHint(String name) {
    return '\"$name\"에 로그인하면 프로필을 볼 수 있습니다.';
  }

  @override
  String get profileTopArtists => '자주 듣는 아티스트';

  @override
  String get profileMostPlayed => '자주 듣는 노래';

  @override
  String get profileMyPlaylists => '내가 만든 플레이리스트';

  @override
  String signOutConfirmTitle(String name) {
    return '\"$name\"에서 로그아웃할까요?';
  }

  @override
  String get signOutConfirmMessage =>
      '로그아웃하면 이 소스의 보관함, 플레이리스트 및 추천 항목이 숨겨집니다.\n다시 로그인하면 복원됩니다.';

  @override
  String signInDialogTitle(String name) {
    return '$name 로그인';
  }

  @override
  String get signInQrFailed => 'QR 코드 생성 실패';

  @override
  String get remoteNeedSignIn => '로그인이 필요합니다';

  @override
  String remoteErrorKind(String kind) {
    return '오류 ($kind)';
  }

  @override
  String remotePluginMissing(String id) {
    return '플러그인 $id이(가) 로드되지 않았습니다. 설정에서 다시 불러올 수 있습니다.';
  }

  @override
  String get remoteSwitchToLocalHint => '설정에서 로컬 음악으로 전환할 수 있습니다';

  @override
  String get remoteNoDiscover => '이 플러그인에는 탐색 페이지가 없습니다. 검색을 이용해 보세요.';

  @override
  String get remoteNoHome => '이 플러그인에는 홈 페이지가 없습니다. 검색을 이용해 보세요.';

  @override
  String get remoteNoContent => '표시할 콘텐츠가 없습니다.';

  @override
  String get remotePlayAlbumFailed => '이 앨범을 재생할 수 없습니다. 나중에 다시 시도하세요';

  @override
  String get greetingLateNight => '늦은 밤이에요';

  @override
  String get greetingMorning => '좋은 아침입니다';

  @override
  String get greetingNoon => '좋은 점심입니다';

  @override
  String get greetingAfternoon => '좋은 오후입니다';

  @override
  String get greetingEvening => '좋은 저녁입니다';

  @override
  String get localRecentlyAdded => '최근 추가됨';

  @override
  String get localArtistNotFound => '아티스트를 찾을 수 없습니다';

  @override
  String get localFileMovedOrDeleted => '파일이 이동되었거나 삭제되었습니다';

  @override
  String get timeJustNow => '방금 전';

  @override
  String timeMinutesAgo(int count) {
    return '$count분 전';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count시간 전';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count일 전';
  }

  @override
  String get timeToday => '오늘';

  @override
  String get timeYesterday => '어제';

  @override
  String dateYear(int year) {
    return '$year년';
  }

  @override
  String dateYearMonth(int year, int month) {
    return '$year년 $month월';
  }

  @override
  String dateMonthDay(int month, int day) {
    return '$month월 $day일';
  }

  @override
  String dateYearMonthDay(int year, int month, int day) {
    return '$year년 $month월 $day일';
  }

  @override
  String toastSignedInAs(String name) {
    return '로그인됨: $name';
  }

  @override
  String get toastNotSignedIn => '로그인되지 않음';

  @override
  String get toastSignOutFailed => '로그아웃 실패';

  @override
  String get toastPlayAlbumFailed => '이 앨범을 재생할 수 없습니다';

  @override
  String get toastPlayPlaylistFailed => '이 플레이리스트를 재생할 수 없습니다';

  @override
  String toastPlaybackError(String error) {
    return '재생 오류: $error';
  }

  @override
  String toastCannotPlayTrack(String title) {
    return '\"$title\"을(를) 재생할 수 없습니다';
  }

  @override
  String toastStationEmpty(String name) {
    return '$name에 노래가 없습니다';
  }

  @override
  String toastStationOpenFailed(String name) {
    return '$name을(를) 열 수 없습니다';
  }

  @override
  String toastAddedToPlaylist(String name) {
    return '\"$name\"에 추가됨';
  }

  @override
  String toastAddToPlaylistFailed(String name) {
    return '\"$name\"에 추가할 수 없습니다';
  }

  @override
  String toastPlaylistCreated(String name) {
    return '플레이리스트 \"$name\" 생성됨';
  }

  @override
  String get toastCreatePlaylistFailed => '플레이리스트를 만들 수 없습니다';

  @override
  String get toastRemovedFromPlaylist => '플레이리스트에서 삭제됨';

  @override
  String get toastRemoveFromPlaylistFailed => '플레이리스트에서 삭제할 수 없습니다';

  @override
  String toastPlaylistRenamed(String name) {
    return '‘$name’(으)로 이름을 변경했습니다';
  }

  @override
  String get toastRenamePlaylistFailed => '플레이리스트 이름을 변경하지 못했습니다';

  @override
  String toastPlaylistDeleted(String name) {
    return '‘$name’을(를) 삭제했습니다';
  }

  @override
  String get toastDeletePlaylistFailed => '플레이리스트를 삭제하지 못했습니다';

  @override
  String get toastMovePlaylistTrackFailed => '순서를 변경하지 못했습니다';

  @override
  String get toastNoSimilarFound => '비슷한 곡을 찾지 못했습니다';

  @override
  String toastSimilarQueueName(String title) {
    return '\"$title\"과(와) 비슷한 곡';
  }

  @override
  String get toastFindSimilarFailed => '비슷한 곡을 찾을 수 없습니다';

  @override
  String toastActionFailed(String title) {
    return '\"$title\" 실패';
  }

  @override
  String get toastDisliked => '앞으로 이런 곡을 덜 추천합니다';

  @override
  String toastDislikeFailed(String name) {
    return '$name에 알릴 수 없습니다';
  }

  @override
  String get toastLikeFailed => '좋아요할 수 없습니다';

  @override
  String get toastUnlikeFailed => '좋아요 취소할 수 없습니다';

  @override
  String get toastSaveAlbumFailed => '앨범을 저장할 수 없습니다';

  @override
  String get toastUnsaveAlbumFailed => '저장을 취소할 수 없습니다';

  @override
  String toastAlbumSaved(String title) {
    return '\"$title\" 저장됨';
  }

  @override
  String get toastAlbumUnsaved => '저장 취소됨';

  @override
  String get toastSavePlaylistFailed => '플레이리스트를 저장할 수 없습니다';

  @override
  String get toastUnsavePlaylistFailed => '저장을 취소할 수 없습니다';

  @override
  String toastPlaylistSaved(String title) {
    return '\"$title\" 저장됨';
  }

  @override
  String get toastPlaylistUnsaved => '저장 취소됨';

  @override
  String sourceErrUnsupported(String name, String op) {
    return '$name에서 $op을(를) 지원하지 않습니다';
  }

  @override
  String sourceErrNotFound(String source) {
    return '소스를 찾을 수 없습니다: $source';
  }

  @override
  String get settingsReplayGain => '음량 평준화';

  @override
  String get settingsReplayGainHint => '곡마다 비슷한 크기로 들리게 합니다';

  @override
  String get gainModeOff => '끔';

  @override
  String get gainModeTrack => '곡별';

  @override
  String get gainModeAlbum => '앨범별';

  @override
  String get gainModeSmart => '스마트';

  @override
  String get gainModeOffInfo => '곡을 원래 음량 그대로 재생합니다.';

  @override
  String get gainModeTrackInfo =>
      '곡마다 비슷한 크기로 맞춥니다. 셔플 재생이나 여러 앨범의 곡이 섞인 플레이리스트에 알맞습니다.';

  @override
  String get gainModeAlbumInfo =>
      '앨범 전체를 함께 조정해 곡 사이의 음량 차이가 그대로 유지됩니다. 앨범을 처음부터 끝까지 들을 때 알맞습니다.';

  @override
  String get gainModeSmartInfo =>
      '앨범을 순서대로 재생할 때는 \'앨범별\', 그 밖에는(셔플, 플레이리스트, 라디오) \'곡별\'을 사용합니다.';

  @override
  String get gainModeNote =>
      '파일에 ReplayGain 태그가 있거나 플러그인이 음량 정보를 제공해야 합니다. 둘 다 없는 곡은 조정하지 않습니다.';

  @override
  String get settingsEqualizer => '이퀄라이저';

  @override
  String get eqPresetFlat => '플랫';

  @override
  String get eqPresetPop => '팝';

  @override
  String get eqPresetRock => '록';

  @override
  String get eqPresetVocal => '보컬';

  @override
  String get eqPresetBassBoost => '저음 강화';

  @override
  String get eqPresetTrebleBoost => '고음 강화';

  @override
  String get eqPresetClassical => '클래식';

  @override
  String get eqPresetJazz => '재즈';

  @override
  String get eqPresetElectronic => '일렉트로닉';

  @override
  String get eqPresetCustom => '사용자 지정';

  @override
  String get sleepTimer => '취침 타이머';

  @override
  String sleepMinutes(int n) {
    return '$n분';
  }

  @override
  String get sleepCustom => '사용자 지정…';

  @override
  String get sleepAfterTrack => '이 곡이 끝나면';

  @override
  String get sleepOff => '타이머 끄기';

  @override
  String sleepLeft(String time) {
    return '$time 남음';
  }

  @override
  String get sleepCustomTitle => '재생 중지까지';

  @override
  String get sleepCustomPlaceholder => '분';

  @override
  String get sleepCustomAction => '시작';

  @override
  String toastSleepIn(int n) {
    return '$n분 후 재생을 멈춥니다';
  }

  @override
  String get toastSleepAfterTrack => '이 곡이 끝나면 재생을 멈춥니다';

  @override
  String get toastSleepOff => '취침 타이머를 껐습니다';

  @override
  String get shortcutEnableGlobal => '전역 단축키 사용';

  @override
  String get shortcutResetDefaults => '기본값 복원';

  @override
  String get shortcutColumnAction => '동작';

  @override
  String get shortcutScopeApp => '앱 내';

  @override
  String get shortcutScopeGlobal => '전역';

  @override
  String get shortcutUnset => '미설정';

  @override
  String get shortcutOpenSearch => '검색 열기';

  @override
  String get shortcutModifiers => '보조 키';

  @override
  String get shortcutMainKey => '기본 키';

  @override
  String get shortcutMoreKeys => '더 많은 키';

  @override
  String get shortcutCommonKeys => '자주 쓰는 키';

  @override
  String get shortcutClear => '지우기';

  @override
  String get shortcutReplace => '교체';

  @override
  String shortcutConflictUsedBy(String action) {
    return '「$action」에서 사용 중';
  }
}
