// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get navHome => 'หน้าหลัก';

  @override
  String get navDiscover => 'สำรวจ';

  @override
  String get navLibrary => 'คลังเพลง';

  @override
  String get navSearch => 'ค้นหา';

  @override
  String get navSearchPage => 'ค้นหา';

  @override
  String get navSettings => 'การตั้งค่า';

  @override
  String get actionPlay => 'เล่น';

  @override
  String get actionPause => 'หยุดชั่วคราว';

  @override
  String get actionPlayAll => 'เล่นทั้งหมด';

  @override
  String get actionShuffle => 'สุ่มเล่น';

  @override
  String get actionNext => 'ถัดไป';

  @override
  String get actionPrev => 'ก่อนหน้า';

  @override
  String get actionLike => 'ถูกใจ';

  @override
  String get actionUnlike => 'เลิกถูกใจ';

  @override
  String get actionSaveAlbum => 'บันทึกอัลบั้ม';

  @override
  String get actionSavePlaylist => 'บันทึกเพลย์ลิสต์';

  @override
  String get actionUnsave => 'ลบออกจากคลังเพลง';

  @override
  String get actionFollow => 'ติดตาม';

  @override
  String get actionFollowing => 'กำลังติดตาม';

  @override
  String get actionUnfollow => 'เลิกติดตาม';

  @override
  String get actionMore => 'เพิ่มเติม';

  @override
  String get actionBack => 'ย้อนกลับ';

  @override
  String get actionClose => 'ปิด';

  @override
  String get windowMinimize => 'ย่อหน้าต่าง';

  @override
  String get windowMaximize => 'ขยายเต็มจอ';

  @override
  String get windowRestore => 'คืนขนาดหน้าต่าง';

  @override
  String get actionCancel => 'ยกเลิก';

  @override
  String get actionConfirm => 'ตกลง';

  @override
  String get actionClear => 'ล้าง';

  @override
  String get actionClearShort => 'ล้าง';

  @override
  String get actionRetry => 'ลองใหม่';

  @override
  String get actionOpen => 'เปิด';

  @override
  String get actionReset => 'รีเซ็ต';

  @override
  String get actionAdd => 'เพิ่ม';

  @override
  String get actionSelect => 'เลือก';

  @override
  String get actionAll => 'ทั้งหมด';

  @override
  String get actionCollapse => 'ยุบ';

  @override
  String get actionExpandAllCategories => 'หมวดหมู่ทั้งหมด';

  @override
  String get actionPrevPage => 'หน้าก่อนหน้า';

  @override
  String get actionNextPage => 'หน้าถัดไป';

  @override
  String get actionViewFullText => 'อ่านเพิ่มเติม';

  @override
  String get actionSignIn => 'เข้าสู่ระบบ';

  @override
  String get actionSignOut => 'ออกจากระบบ';

  @override
  String get actionManageSources => 'จัดการแหล่งเพลง';

  @override
  String get actionGoSearch => 'ไปที่ค้นหา';

  @override
  String get actionLoadMore => 'โหลดเพิ่มเติม';

  @override
  String get stateLoading => 'กำลังโหลด…';

  @override
  String get stateLoadingShort => 'กำลังโหลด…';

  @override
  String get stateLoadFailed => 'โหลดไม่สำเร็จ';

  @override
  String get stateCouldNotLoad => 'ไม่สามารถโหลดได้';

  @override
  String get stateSigningIn => 'กำลังเข้าสู่ระบบ…';

  @override
  String get stateSignedIn => 'เข้าสู่ระบบแล้ว';

  @override
  String get stateNotSignedIn => 'ยังไม่ได้เข้าสู่ระบบ';

  @override
  String get stateCopied => 'คัดลอกแล้ว';

  @override
  String get miniShuffleOn => 'สุ่มเล่น: เปิด';

  @override
  String get miniRepeatOn => 'เล่นซ้ำทั้งหมด';

  @override
  String get miniRepeatOne => 'เล่นซ้ำเพลงเดียว';

  @override
  String get miniRepeatOff => 'ไม่เล่นซ้ำ';

  @override
  String get miniQueue => 'คิวเพลง';

  @override
  String get miniOpenNowPlaying => 'เปิดกำลังเล่น';

  @override
  String get miniMute => 'ปิดเสียง';

  @override
  String get npTitle => 'กำลังเล่น';

  @override
  String get npComments => 'ความคิดเห็น';

  @override
  String get npSimilar => 'เพลงที่คล้ายกัน';

  @override
  String npSimilarTo(String title) {
    return 'คล้ายกับ $title';
  }

  @override
  String get npNoSimilar => 'ไม่พบเพลงที่คล้ายกัน';

  @override
  String get npUpNext => 'ถัดไป';

  @override
  String get npQueueEmpty => 'ไม่มีเพลงในคิวแล้ว';

  @override
  String get npFromPrefix => 'จาก ';

  @override
  String get npViewAlbum => 'ดูอัลบั้ม';

  @override
  String get npViewArtist => 'ดูศิลปิน';

  @override
  String get menuPlayNext => 'เล่นเป็นเพลงถัดไป';

  @override
  String get menuAddedNext => 'จะเล่นเป็นเพลงถัดไป';

  @override
  String get menuAddToQueue => 'เพิ่มเข้าคิวเพลง';

  @override
  String get menuAddedToQueue => 'เพิ่มเข้าคิวแล้ว';

  @override
  String get menuAddToPlaylist => 'เพิ่มลงเพลย์ลิสต์';

  @override
  String get menuCreatePlaylist => 'สร้างเพลย์ลิสต์ใหม่';

  @override
  String get menuPlaylistNamePlaceholder => 'ชื่อเพลย์ลิสต์';

  @override
  String get menuCreateAndAdd => 'สร้างและเพิ่ม';

  @override
  String get menuPlaySimilar => 'เล่นเพลงที่คล้ายกัน';

  @override
  String get menuDislike => 'ไม่ชอบ';

  @override
  String get menuRemoveFromPlaylist => 'ลบออกจากเพลย์ลิสต์';

  @override
  String get menuRenamePlaylist => 'เปลี่ยนชื่อเพลย์ลิสต์';

  @override
  String get menuDeletePlaylist => 'ลบเพลย์ลิสต์';

  @override
  String get shortcutGroupPlayback => 'การเล่น';

  @override
  String get shortcutGroupMediaKeys => 'ปุ่มควบคุมสื่อ';

  @override
  String get shortcutPlayPause => 'เล่น / หยุดชั่วคราว';

  @override
  String get shortcutSpaceKey => 'Space';

  @override
  String get shortcutSeekForward => 'กรอไปข้างหน้า 5 วิ';

  @override
  String get shortcutSeekBackward => 'กรอย้อนกลับ 5 วิ';

  @override
  String get shortcutVolumeUp => 'เพิ่มเสียง';

  @override
  String get shortcutVolumeDown => 'ลดเสียง';

  @override
  String get shortcutMute => 'ปิดเสียง';

  @override
  String get shortcutRepeat => 'โหมดเล่นซ้ำ';

  @override
  String get shortcutLikeCurrent => 'ถูกใจ / เลิกถูกใจเพลงนี้';

  @override
  String get shortcutDismissOverlay => 'ปิดหน้ากำลังเล่น / หน้าต่างย่อย';

  @override
  String get shortcutBack => 'ย้อนกลับ';

  @override
  String get shortcutForward => 'ไปข้างหน้า';

  @override
  String get shortcutSwitchTab => 'สลับแท็บแถบด้านข้าง';

  @override
  String get shortcutMediaKeysLabel => 'ปุ่มสื่อบนแป้นพิมพ์และปุ่มหูฟัง';

  @override
  String get menuBarSettings => 'การตั้งค่า…';

  @override
  String get menuBarView => 'มุมมอง';

  @override
  String get menuBarWindow => 'หน้าต่าง';

  @override
  String get swatchLilac => 'ม่วงไลแลค';

  @override
  String get swatchSky => 'ฟ้าสกาย';

  @override
  String get swatchMint => 'เขียวมินต์';

  @override
  String get swatchSun => 'เหลืองตะวัน';

  @override
  String get swatchRose => 'ชมพูกุหลาบ';

  @override
  String get swatchFlame => 'ส้มเปลวไฟ';

  @override
  String get settingsGeneral => 'ทั่วไป';

  @override
  String get settingsShortcuts => 'คีย์ลัด';

  @override
  String get settingsAbout => 'เกี่ยวกับ';

  @override
  String get settingsAppearance => 'หน้าตาแอป';

  @override
  String get settingsLyrics => 'เนื้อเพลง';

  @override
  String get settingsPlayback => 'การเล่น';

  @override
  String get settingsStorage => 'พื้นที่เก็บข้อมูล';

  @override
  String get settingsAccentColor => 'สีหลัก';

  @override
  String get settingsLanguage => 'ภาษา';

  @override
  String get settingsLibraryDefaultPage => 'หน้าเริ่มต้นของคลังเพลง';

  @override
  String get langSystem => 'ตามระบบ';

  @override
  String get settingsMiniLyric => 'แสดงเนื้อเพลงบนมินิเพลเยอร์ตลอดเวลา';

  @override
  String get settingsKeepRunning => 'ทำงานต่อในพื้นหลังเมื่อปิดหน้าต่าง';

  @override
  String get settingsTrackChangeNotification => 'แจ้งเตือนเมื่อเปลี่ยนเพลง';

  @override
  String get trayShowWindow => 'แสดงหน้าต่าง';

  @override
  String get trayQuit => 'ออก';

  @override
  String get settingsDynamicIsland => 'Dynamic Island';

  @override
  String get settingsDynamicIslandHint =>
      'แสดงเพลงที่กำลังเล่นรอบรอยบากด้านบนหน้าจอ ชี้เมาส์เพื่อขยายปุ่มควบคุม';

  @override
  String get settingsDockArt => 'ใช้ปกอัลบั้มเป็นไอคอน Dock ขณะเล่นเพลง';

  @override
  String aboutDownloadVersion(String version) {
    return 'ดาวน์โหลด $version';
  }

  @override
  String get aboutChecking => 'กำลังตรวจสอบ…';

  @override
  String get aboutCheckUpdate => 'ตรวจหาอัปเดต';

  @override
  String get aboutAutoCheck => 'ตรวจหาอัปเดตอัตโนมัติ';

  @override
  String get aboutSourceAndFeedback => 'ซอร์สโค้ดและแจ้งปัญหา';

  @override
  String aboutVersion(String version) {
    return 'เวอร์ชัน $version';
  }

  @override
  String get aboutLogs => 'ไฟล์บันทึก (Log)';

  @override
  String get aboutLogsHint => 'แนบไฟล์นี้เมื่อแจ้งปัญหา';

  @override
  String get aboutOpenFolder => 'เปิดโฟลเดอร์';

  @override
  String get aboutOpen => 'เปิด';

  @override
  String updaterNewVersion(String version) {
    return 'พบเวอร์ชันใหม่ $version';
  }

  @override
  String get updaterUpToDate => 'คุณใช้เวอร์ชันล่าสุดแล้ว';

  @override
  String get updaterCheckFailed => 'ตรวจหาอัปเดตไม่สำเร็จ';

  @override
  String storageCleared(String size) {
    return 'ล้างแคชแล้ว $size';
  }

  @override
  String storageLimit(String size) {
    return '/ ขีดจำกัด $size';
  }

  @override
  String storageApi(String size) {
    return 'API $size';
  }

  @override
  String storageAudio(String size) {
    return 'เสียง $size';
  }

  @override
  String storageImage(String size) {
    return 'รูปภาพ $size';
  }

  @override
  String get storageClearing => 'กำลังล้าง…';

  @override
  String get storageClearCache => 'ล้างแคช';

  @override
  String get storageCacheLimit => 'ขีดจำกัดแคช';

  @override
  String get storageUnlimited => 'ไม่จำกัด';

  @override
  String get storageCategoryImages => 'แคชรูปภาพ';

  @override
  String get storageCategoryAudio => 'แคชเสียง';

  @override
  String get storageCategoryApi => 'แคช API';

  @override
  String get storageCategoryCoverColors => 'แคชสีปกอัลบั้ม';

  @override
  String get storageCacheFolder => 'โฟลเดอร์แคช';

  @override
  String get storageChangeFolder => 'เปลี่ยน';

  @override
  String get storageFolderChanged => 'อัปเดตโฟลเดอร์แคชแล้ว';

  @override
  String get sourceMusicSource => 'แหล่งเพลง';

  @override
  String get sourceLocal => 'เพลงในเครื่อง';

  @override
  String get sourceLocalDesc => 'เล่นไฟล์เสียงที่เก็บอยู่ในคอมพิวเตอร์ของคุณ';

  @override
  String get sourceBuiltIn => 'ในตัว';

  @override
  String get sourceInUse => 'กำลังใช้งาน';

  @override
  String get sourceScanning => 'กำลังสแกน…';

  @override
  String get sourceNoFolders => 'ยังไม่ได้เพิ่มโฟลเดอร์';

  @override
  String sourceFolderAlbums(int folders, int albums) {
    return '$folders โฟลเดอร์, $albums อัลบั้ม';
  }

  @override
  String get sourceAddFolderEllipsis => 'เพิ่มโฟลเดอร์เพลง…';

  @override
  String get sourceAddFolder => 'เพิ่มโฟลเดอร์';

  @override
  String get sourceAddMusicFolder => 'เพิ่มโฟลเดอร์เพลง';

  @override
  String get sourceRescan => 'สแกนใหม่';

  @override
  String get sourceMusicFolders => 'โฟลเดอร์เพลง';

  @override
  String get sourceNoFoldersAdded => 'ยังไม่ได้เพิ่มโฟลเดอร์เพลง';

  @override
  String get sourceOpenInFileManager => 'เปิดในตัวจัดการไฟล์';

  @override
  String get sourceStopScanningFolder => 'หยุดสแกนโฟลเดอร์นี้';

  @override
  String sourceSwitchedTo(String name) {
    return 'สลับไปยัง \"$name\" แล้ว';
  }

  @override
  String get sourceFolderAlreadyScanned => 'โฟลเดอร์นี้อยู่ในรายการสแกนแล้ว';

  @override
  String get sourceNoMusicFound => 'ไม่พบไฟล์เพลง';

  @override
  String sourceScanningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'กำลังสแกน… อ่านแล้ว $countString เพลง';
  }

  @override
  String sourceFoldersUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'ไม่สามารถอ่านได้ $countString โฟลเดอร์ ข้ามไปแล้ว';
  }

  @override
  String get sourceFolderUnreadable => 'ไม่สามารถอ่านได้ ข้ามไปแล้ว';

  @override
  String get sourceCancelScan => 'ยกเลิกการสแกน';

  @override
  String get sourceNotFound => 'ไม่พบแหล่งเพลงนี้';

  @override
  String pluginSignedInAs(String name) {
    return 'เข้าสู่ระบบในชื่อ $name';
  }

  @override
  String get tabSongs => 'เพลง';

  @override
  String get tabAlbums => 'อัลบั้ม';

  @override
  String get tabPlaylists => 'เพลย์ลิสต์';

  @override
  String get tabArtists => 'ศิลปิน';

  @override
  String get tabArtistSearch => 'ศิลปิน';

  @override
  String get sortTitleAZ => 'ชื่อเพลง ก-ฮ / A-Z';

  @override
  String get sortTitleZA => 'ชื่อเพลง Z-A';

  @override
  String get sortReleaseDate => 'วันที่วางจำหน่าย';

  @override
  String get sortDefault => 'ค่าเริ่มต้น';

  @override
  String get sortAddedTime => 'วันที่เพิ่ม';

  @override
  String get sortArtistAZ => 'ศิลปิน A-Z';

  @override
  String get sortArtistZA => 'ศิลปิน Z-A';

  @override
  String get sortAlbumAZ => 'อัลบั้ม A-Z';

  @override
  String get sortAlbumZA => 'อัลบั้ม Z-A';

  @override
  String get libraryEmptyTitle => 'คลังเพลงของคุณยังว่างอยู่';

  @override
  String get libraryAddSource => 'เพิ่มแหล่งเพลง';

  @override
  String get libraryNoAlbums => 'ยังไม่มีอัลบั้ม';

  @override
  String get libraryNoSongs => 'ยังไม่มีเพลง';

  @override
  String get libraryNoPlaylists => 'ยังไม่มีเพลย์ลิสต์';

  @override
  String get libraryNoArtists => 'ยังไม่มีศิลปิน';

  @override
  String get libraryEarlier => 'ก่อนหน้านี้';

  @override
  String get libraryCreatedByMe => 'สร้างโดยฉัน';

  @override
  String get libraryCollected => 'ที่บันทึกไว้';

  @override
  String countTracks(int count) {
    return '$count เพลง';
  }

  @override
  String countSongs(int count) {
    return '$count เพลง';
  }

  @override
  String countAlbums(int count) {
    return '$count อัลบั้ม';
  }

  @override
  String countPlays(String count) {
    return '$count ครั้ง';
  }

  @override
  String countComments(String count) {
    return '$count ความคิดเห็น';
  }

  @override
  String durationHours(int count) {
    return '$count ชม.';
  }

  @override
  String durationMinutes(int count) {
    return '$count นาที';
  }

  @override
  String albumTracksDuration(int tracks, int minutes) {
    return '$tracks เพลง · $minutes นาที';
  }

  @override
  String get albumNotFound => 'ไม่พบอัลบั้มนี้';

  @override
  String get albumKindAlbum => 'อัลบั้ม';

  @override
  String get albumKindSingle => 'ซิงเกิล';

  @override
  String get albumKindCompilation => 'อัลบั้มรวมเพลง';

  @override
  String get albumTracksTitle => 'รายชื่อเพลง';

  @override
  String albumReleasedIn(int year) {
    return 'วางจำหน่ายปี $year';
  }

  @override
  String albumReleasedOn(String date) {
    return 'วางจำหน่าย $date';
  }

  @override
  String artistFollowed(String name) {
    return 'ติดตาม $name แล้ว';
  }

  @override
  String get artistUnfollowed => 'เลิกติดตามแล้ว';

  @override
  String get artistFollowFailed => 'ติดตามไม่สำเร็จ โปรดลองใหม่ภายหลัง';

  @override
  String get artistUnfollowFailed => 'เลิกติดตามไม่สำเร็จ โปรดลองใหม่ภายหลัง';

  @override
  String get artistSimilar => 'ศิลปินที่คล้ายกัน';

  @override
  String artistHotTracksOf(String name) {
    return 'เพลงยอดนิยมของ $name';
  }

  @override
  String get artistLatestRelease => 'ผลงานล่าสุด';

  @override
  String get artistHotTracks => 'เพลงยอดนิยม';

  @override
  String get artistSinglesAndEps => 'ซิงเกิลและ EP';

  @override
  String get playlistSearchPlaceholder => 'ค้นหาในเพลย์ลิสต์';

  @override
  String playlistDeleteConfirmTitle(String name) {
    return 'ลบ \"$name\" หรือไม่?';
  }

  @override
  String get playlistDeleteConfirmMessage => 'เพลย์ลิสต์นี้จะถูกลบอย่างถาวร';

  @override
  String get playlistColTitle => 'ชื่อเพลง';

  @override
  String get playlistColAlbum => 'อัลบั้ม';

  @override
  String get playlistColAdded => 'วันที่เพิ่ม';

  @override
  String get playlistEmpty => 'ยังไม่มีเพลงในเพลย์ลิสต์นี้';

  @override
  String playlistNoMatch(String query) {
    return 'ไม่พบ \"$query\"';
  }

  @override
  String playlistTagCount(String tag, int count) {
    return '\"$tag\" มี $count เพลง';
  }

  @override
  String get searchPlaceholder => 'ค้นหาเพลง อัลบั้ม ศิลปิน และเพลย์ลิสต์';

  @override
  String get searchSuggestions => 'คำแนะนำการค้นหา';

  @override
  String get searchUnsupported => 'ปลั๊กอินนี้ไม่รองรับการค้นหา';

  @override
  String get searchRecent => 'ค้นหาล่าสุด';

  @override
  String get searchRecentResults => 'ผลลัพธ์ล่าสุด';

  @override
  String get searchHot => 'ยอดนิยม';

  @override
  String get searchRemoveHistory => 'ลบออกจากประวัติ';

  @override
  String get searchNoSongs => 'ไม่พบเพลง';

  @override
  String get searchNoAlbums => 'ไม่พบอัลบั้ม';

  @override
  String get searchNoArtists => 'ไม่พบศิลปิน';

  @override
  String get searchNoPlaylists => 'ไม่พบเพลย์ลิสต์';

  @override
  String searchNoResults(String query) {
    return 'ไม่พบผลลัพธ์สำหรับ \"$query\"';
  }

  @override
  String searchViewAllSongs(int count) {
    return 'ดูเพลงทั้งหมด $count เพลง';
  }

  @override
  String searchViewAllAlbums(int count) {
    return 'ดูอัลบั้มทั้งหมด $count อัลบั้ม';
  }

  @override
  String searchAllCount(int count) {
    return 'ทั้งหมด $count';
  }

  @override
  String searchQueueName(String query) {
    return 'ค้นหา \"$query\"';
  }

  @override
  String get commentSortHot => 'ยอดนิยม';

  @override
  String get commentSortLatest => 'ล่าสุด';

  @override
  String get commentWrite => 'เขียนความคิดเห็น';

  @override
  String get commentEmpty => 'ยังไม่มีความคิดเห็น';

  @override
  String get commentLoadFailed => 'โหลดความคิดเห็นไม่สำเร็จ';

  @override
  String get commentLikeFailed => 'กดถูกใจไม่สำเร็จ';

  @override
  String get commentAnonymous => 'ไม่ระบุชื่อ';

  @override
  String get commentReply => 'ตอบกลับ';

  @override
  String get commentPosted => 'โพสต์ความคิดเห็นแล้ว';

  @override
  String get commentReplyPosted => 'โพสต์การตอบกลับแล้ว';

  @override
  String get commentPostFailed => 'โพสต์ไม่สำเร็จ';

  @override
  String get commentWriteTo => 'แสดงความคิดเห็นถึง';

  @override
  String get commentPosting => 'กำลังโพสต์…';

  @override
  String get commentPost => 'โพสต์';

  @override
  String get commentPlaceholder => 'เขียนความคิดเห็น…';

  @override
  String commentReplyPlaceholder(String name) {
    return 'ตอบกลับ $name…';
  }

  @override
  String get profileLocalUnsupported => 'เพลงในเครื่องไม่มีหน้าโปรไฟล์';

  @override
  String profileSourceUnsupported(String name) {
    return '\"$name\" ไม่มีหน้าโปรไฟล์';
  }

  @override
  String profileSignInHint(String name) {
    return 'เข้าสู่ระบบ \"$name\" เพื่อดูโปรไฟล์ของคุณ';
  }

  @override
  String get profileTopArtists => 'ศิลปินที่ฟังบ่อยที่สุด';

  @override
  String get profileMostPlayed => 'ฟังบ่อยที่สุด';

  @override
  String get profileMyPlaylists => 'เพลย์ลิสต์ของฉัน';

  @override
  String signOutConfirmTitle(String name) {
    return 'ออกจากระบบ \"$name\" หรือไม่?';
  }

  @override
  String get signOutConfirmMessage =>
      'คลังเพลง เพลย์ลิสต์ และคำแนะนำจากแหล่งนี้จะถูกซ่อนไว้\nจนกว่าคุณจะเข้าสู่ระบบอีกครั้ง';

  @override
  String signInDialogTitle(String name) {
    return 'เข้าสู่ระบบ $name';
  }

  @override
  String get signInQrFailed => 'สร้างคิวอาร์โค้ดไม่สำเร็จ';

  @override
  String get remoteNeedSignIn => 'ต้องเข้าสู่ระบบก่อน';

  @override
  String remoteErrorKind(String kind) {
    return 'เกิดข้อผิดพลาด ($kind)';
  }

  @override
  String remotePluginMissing(String id) {
    return 'ไม่ได้โหลดปลั๊กอิน $id คุณสามารถโหลดปลั๊กอินใหม่ได้ในการตั้งค่า';
  }

  @override
  String get remoteSwitchToLocalHint =>
      'คุณสามารถสลับกลับไปใช้เพลงในเครื่องได้ในการตั้งค่า';

  @override
  String get remoteNoDiscover => 'ปลั๊กอินนี้ไม่มีหน้าสำรวจ ลองใช้การค้นหาแทน';

  @override
  String get remoteNoHome => 'ปลั๊กอินนี้ไม่มีหน้าหลัก ลองใช้การค้นหาแทน';

  @override
  String get remoteNoContent => 'ยังไม่มีเนื้อหาที่นี่';

  @override
  String get remotePlayAlbumFailed =>
      'ไม่สามารถเล่นอัลบั้มนี้ได้ โปรดลองใหม่ภายหลัง';

  @override
  String get greetingLateNight => 'ดึกแล้ว';

  @override
  String get greetingMorning => 'สวัสดีตอนเช้า';

  @override
  String get greetingNoon => 'สวัสดีตอนเที่ยง';

  @override
  String get greetingAfternoon => 'สวัสดีตอนบ่าย';

  @override
  String get greetingEvening => 'สวัสดีตอนเย็น';

  @override
  String get localRecentlyAdded => 'เพิ่มล่าสุด';

  @override
  String get localArtistNotFound => 'ไม่พบศิลปินนี้';

  @override
  String get localFileMovedOrDeleted => 'ไฟล์ถูกย้ายหรือลบไปแล้ว';

  @override
  String get timeJustNow => 'เมื่อสักครู่';

  @override
  String timeMinutesAgo(int count) {
    return '$count นาทีที่แล้ว';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count ชม. ที่แล้ว';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count วันที่แล้ว';
  }

  @override
  String get timeToday => 'วันนี้';

  @override
  String get timeYesterday => 'เมื่อวาน';

  @override
  String dateYear(int year) {
    return '$year';
  }

  @override
  String dateYearMonth(int year, int month) {
    return '$month/$year';
  }

  @override
  String dateMonthDay(int month, int day) {
    return '$day/$month';
  }

  @override
  String dateYearMonthDay(int year, int month, int day) {
    return '$day/$month/$year';
  }

  @override
  String toastSignedInAs(String name) {
    return 'เข้าสู่ระบบแล้ว: $name';
  }

  @override
  String get toastNotSignedIn => 'ยังไม่ได้เข้าสู่ระบบ';

  @override
  String get toastSignOutFailed => 'ออกจากระบบไม่สำเร็จ';

  @override
  String get toastPlayAlbumFailed => 'ไม่สามารถเล่นอัลบั้มนี้ได้';

  @override
  String get toastPlayPlaylistFailed => 'ไม่สามารถเล่นเพลย์ลิสต์นี้ได้';

  @override
  String toastPlaybackError(String error) {
    return 'ข้อผิดพลาดในการเล่น: $error';
  }

  @override
  String toastCannotPlayTrack(String title) {
    return 'ไม่สามารถเล่น \"$title\" ได้';
  }

  @override
  String toastStationEmpty(String name) {
    return 'ยังไม่มีเพลงใน $name';
  }

  @override
  String toastStationOpenFailed(String name) {
    return 'ไม่สามารถเปิด $name ได้';
  }

  @override
  String toastAddedToPlaylist(String name) {
    return 'เพิ่มไปยัง \"$name\" แล้ว';
  }

  @override
  String toastAddToPlaylistFailed(String name) {
    return 'เพิ่มไปยัง \"$name\" ไม่สำเร็จ';
  }

  @override
  String toastPlaylistCreated(String name) {
    return 'สร้างเพลย์ลิสต์ \"$name\" แล้ว';
  }

  @override
  String get toastCreatePlaylistFailed => 'สร้างเพลย์ลิสต์ไม่สำเร็จ';

  @override
  String get toastRemovedFromPlaylist => 'ลบออกจากเพลย์ลิสต์แล้ว';

  @override
  String get toastRemoveFromPlaylistFailed => 'ลบออกจากเพลย์ลิสต์ไม่สำเร็จ';

  @override
  String toastPlaylistRenamed(String name) {
    return 'เปลี่ยนชื่อเป็น \"$name\" แล้ว';
  }

  @override
  String get toastRenamePlaylistFailed => 'เปลี่ยนชื่อเพลย์ลิสต์ไม่สำเร็จ';

  @override
  String toastPlaylistDeleted(String name) {
    return 'ลบ \"$name\" แล้ว';
  }

  @override
  String get toastDeletePlaylistFailed => 'ลบเพลย์ลิสต์ไม่สำเร็จ';

  @override
  String get toastMovePlaylistTrackFailed => 'จัดเรียงลำดับเพลงไม่สำเร็จ';

  @override
  String get toastNoSimilarFound => 'ไม่พบเพลงที่คล้ายกัน';

  @override
  String toastSimilarQueueName(String title) {
    return 'เพลงคล้ายกับ \"$title\"';
  }

  @override
  String get toastFindSimilarFailed => 'ค้นหาเพลงที่คล้ายกันไม่สำเร็จ';

  @override
  String toastActionFailed(String title) {
    return '\"$title\" ไม่สำเร็จ';
  }

  @override
  String get toastDisliked => 'เราจะแนะนำเพลงแนวนี้น้อยลง';

  @override
  String toastDislikeFailed(String name) {
    return 'ไม่สามารถแจ้งไปยัง $name ได้';
  }

  @override
  String get toastLikeFailed => 'กดถูกใจเพลงนี้ไม่สำเร็จ';

  @override
  String get toastUnlikeFailed => 'เลิกถูกใจไม่สำเร็จ';

  @override
  String get toastSaveAlbumFailed => 'บันทึกอัลบั้มนี้ไม่สำเร็จ';

  @override
  String get toastUnsaveAlbumFailed => 'ลบอัลบั้มนี้ไม่สำเร็จ';

  @override
  String toastAlbumSaved(String title) {
    return 'บันทึก \"$title\" แล้ว';
  }

  @override
  String get toastAlbumUnsaved => 'ลบออกจากคลังเพลงแล้ว';

  @override
  String get toastSavePlaylistFailed => 'บันทึกเพลย์ลิสต์นี้ไม่สำเร็จ';

  @override
  String get toastUnsavePlaylistFailed => 'ลบเพลย์ลิสต์นี้ไม่สำเร็จ';

  @override
  String toastPlaylistSaved(String title) {
    return 'บันทึก \"$title\" แล้ว';
  }

  @override
  String get toastPlaylistUnsaved => 'ลบออกจากคลังเพลงแล้ว';

  @override
  String sourceErrUnsupported(String name, String op) {
    return '$name ไม่รองรับ $op';
  }

  @override
  String sourceErrNotFound(String source) {
    return 'ไม่พบแหล่งเพลง: $source';
  }

  @override
  String get settingsReplayGain => 'ปรับระดับเสียงให้เท่ากัน';

  @override
  String get settingsReplayGainHint => 'ทำให้ทุกเพลงมีระดับความดังใกล้เคียงกัน';

  @override
  String get gainModeOff => 'ปิด';

  @override
  String get gainModeTrack => 'ตามเพลง';

  @override
  String get gainModeAlbum => 'ตามอัลบั้ม';

  @override
  String get gainModeSmart => 'อัจฉริยะ';

  @override
  String get gainModeOffInfo => 'เล่นเพลงตามระดับเสียงเดิมโดยไม่ปรับแต่ง';

  @override
  String get gainModeTrackInfo =>
      'ปรับความดังแต่ละเพลงให้ใกล้เคียงกัน เหมาะกับการสุ่มเล่นหรือเพลย์ลิสต์ที่รวมหลายอัลบั้ม';

  @override
  String get gainModeAlbumInfo =>
      'ปรับทั้งอัลบั้มพร้อมกันเพื่อคงความต่างของเสียงดัง-เบาระหว่างเพลง เหมาะกับการฟังเต็มอัลบั้ม';

  @override
  String get gainModeSmartInfo =>
      'ใช้โหมดตามอัลบั้มเมื่อเล่นอัลบั้มตามลำดับ และใช้ตามเพลงในกรณีอื่น (สุ่มเล่น เพลย์ลิสต์ วิทยุ)';

  @override
  String get gainModeNote =>
      'ต้องมีแท็ก ReplayGain ในไฟล์เพลงหรือข้อมูลความดังจากปลั๊กอิน เพลงที่ไม่มีจะไม่ถูกปรับ';

  @override
  String get settingsEqualizer => 'อีควอไลเซอร์';

  @override
  String get eqPresetFlat => 'ปกติ';

  @override
  String get eqPresetPop => 'ป็อป';

  @override
  String get eqPresetRock => 'ร็อก';

  @override
  String get eqPresetVocal => 'เสียงร้อง';

  @override
  String get eqPresetBassBoost => 'เพิ่มเบส';

  @override
  String get eqPresetTrebleBoost => 'เพิ่มเสียงแหลม';

  @override
  String get eqPresetClassical => 'คลาสสิก';

  @override
  String get eqPresetJazz => 'แจ๊ส';

  @override
  String get eqPresetElectronic => 'อิเล็กทรอนิกส์';

  @override
  String get eqPresetCustom => 'กำหนดเอง';

  @override
  String get sleepTimer => 'ตั้งเวลาปิดเพลง';

  @override
  String sleepMinutes(int n) {
    return '$n นาที';
  }

  @override
  String get sleepCustom => 'กำหนดเอง…';

  @override
  String get sleepAfterTrack => 'จบเพลงนี้';

  @override
  String get sleepOff => 'ปิดตัวตั้งเวลา';

  @override
  String sleepLeft(String time) {
    return 'เหลือ $time';
  }

  @override
  String get sleepCustomTitle => 'หยุดเล่นเพลงหลังจาก';

  @override
  String get sleepCustomPlaceholder => 'จำนวนนาที';

  @override
  String get sleepCustomAction => 'เริ่ม';

  @override
  String toastSleepIn(int n) {
    return 'จะหยุดเล่นเพลงในอีก $n นาที';
  }

  @override
  String get toastSleepAfterTrack => 'จะหยุดเล่นเพลงหลังจบเพลงนี้';

  @override
  String get toastSleepOff => 'ปิดตัวตั้งเวลาปิดเพลงแล้ว';

  @override
  String get shortcutEnableGlobal => 'เปิดใช้คีย์ลัดส่วนกลาง';

  @override
  String get shortcutResetDefaults => 'คืนค่าเริ่มต้น';

  @override
  String get shortcutColumnAction => 'การทำงาน';

  @override
  String get shortcutScopeApp => 'ในแอป';

  @override
  String get shortcutScopeGlobal => 'ส่วนกลาง';

  @override
  String get shortcutUnset => 'ยังไม่ตั้งค่า';

  @override
  String get shortcutOpenSearch => 'เปิดการค้นหา';

  @override
  String get shortcutModifiers => 'ปุ่มร่วม';

  @override
  String get shortcutMainKey => 'ปุ่มหลัก';

  @override
  String get shortcutMoreKeys => 'ปุ่มเพิ่มเติม';

  @override
  String get shortcutCommonKeys => 'ปุ่มทั่วไป';

  @override
  String get shortcutClear => 'ล้าง';

  @override
  String get shortcutReplace => 'แทนที่';

  @override
  String shortcutConflictUsedBy(String action) {
    return 'ถูกใช้โดย \"$action\"';
  }
}
