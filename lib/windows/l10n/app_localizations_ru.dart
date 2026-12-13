// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get navHome => 'Главная';

  @override
  String get navDiscover => 'Обзор';

  @override
  String get navLibrary => 'Медиатека';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navSearchPage => 'Поиск';

  @override
  String get navSettings => 'Настройки';

  @override
  String get actionPlay => 'Воспроизвести';

  @override
  String get actionPause => 'Пауза';

  @override
  String get actionPlayAll => 'Воспроизвести всё';

  @override
  String get actionShuffle => 'Перемешать';

  @override
  String get actionNext => 'Следующий';

  @override
  String get actionPrev => 'Предыдущий';

  @override
  String get actionLike => 'Нравится';

  @override
  String get actionUnlike => 'Убрать из любимых';

  @override
  String get actionSaveAlbum => 'Сохранить альбом';

  @override
  String get actionSavePlaylist => 'Сохранить плейлист';

  @override
  String get actionUnsave => 'Удалить из медиатеки';

  @override
  String get actionFollow => 'Подписаться';

  @override
  String get actionFollowing => 'Вы подписаны';

  @override
  String get actionUnfollow => 'Отписаться';

  @override
  String get actionMore => 'Ещё';

  @override
  String get actionBack => 'Назад';

  @override
  String get actionClose => 'Закрыть';

  @override
  String get windowMinimize => 'Свернуть';

  @override
  String get windowMaximize => 'Развернуть';

  @override
  String get windowRestore => 'Свернуть в окно';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionConfirm => 'ОК';

  @override
  String get actionClear => 'Очистить';

  @override
  String get actionClearShort => 'Очистить';

  @override
  String get actionRetry => 'Повторить';

  @override
  String get actionOpen => 'Открыть';

  @override
  String get actionReset => 'Сбросить';

  @override
  String get actionAdd => 'Добавить';

  @override
  String get actionSelect => 'Выбрать';

  @override
  String get actionAll => 'Все';

  @override
  String get actionCollapse => 'Свернуть';

  @override
  String get actionExpandAllCategories => 'Все категории';

  @override
  String get actionPrevPage => 'Назад';

  @override
  String get actionNextPage => 'Вперёд';

  @override
  String get actionViewFullText => 'Читать полностью';

  @override
  String get actionSignIn => 'Войти';

  @override
  String get actionSignOut => 'Выйти';

  @override
  String get actionManageSources => 'Управление источниками';

  @override
  String get actionGoSearch => 'Перейти к поиску';

  @override
  String get actionLoadMore => 'Загрузить ещё';

  @override
  String get stateLoading => 'Загрузка…';

  @override
  String get stateLoadingShort => 'Загрузка…';

  @override
  String get stateLoadFailed => 'Ошибка загрузки';

  @override
  String get stateCouldNotLoad => 'Не удалось загрузить';

  @override
  String get stateSigningIn => 'Вход…';

  @override
  String get stateSignedIn => 'Выполнен вход';

  @override
  String get stateNotSignedIn => 'Вход не выполнен';

  @override
  String get stateCopied => 'Скопировано';

  @override
  String get miniShuffleOn => 'Перемешивание: вкл.';

  @override
  String get miniRepeatOn => 'Повторять всё';

  @override
  String get miniRepeatOne => 'Повторять трек';

  @override
  String get miniRepeatOff => 'Без повтора';

  @override
  String get miniQueue => 'Очередь';

  @override
  String get miniOpenNowPlaying => 'Открыть текущий трек';

  @override
  String get miniMute => 'Без звука';

  @override
  String get npTitle => 'Сейчас играет';

  @override
  String get npComments => 'Комментарии';

  @override
  String get npSimilar => 'Похожие';

  @override
  String npSimilarTo(String title) {
    return 'Похожие на $title';
  }

  @override
  String get npNoSimilar => 'Похожие треки не найдены';

  @override
  String get npUpNext => 'Далее';

  @override
  String get npQueueEmpty => 'В очереди больше нет треков';

  @override
  String get npFromPrefix => 'Из ';

  @override
  String get npViewAlbum => 'К альбому';

  @override
  String get npViewArtist => 'К исполнителю';

  @override
  String get menuPlayNext => 'Воспроизвести следующим';

  @override
  String get menuAddedNext => 'Будет воспроизведён следующим';

  @override
  String get menuAddToQueue => 'Добавить в очередь';

  @override
  String get menuAddedToQueue => 'Добавлено в очередь';

  @override
  String get menuAddToPlaylist => 'Добавить в плейлист';

  @override
  String get menuCreatePlaylist => 'Новый плейлист';

  @override
  String get menuPlaylistNamePlaceholder => 'Название плейлиста';

  @override
  String get menuCreateAndAdd => 'Создать и добавить';

  @override
  String get menuPlaySimilar => 'Воспроизвести похожие';

  @override
  String get menuDislike => 'Не нравится';

  @override
  String get menuRemoveFromPlaylist => 'Удалить из плейлиста';

  @override
  String get menuRenamePlaylist => 'Переименовать плейлист';

  @override
  String get menuDeletePlaylist => 'Удалить плейлист';

  @override
  String get shortcutGroupPlayback => 'Воспроизведение';

  @override
  String get shortcutGroupMediaKeys => 'Медиаклавиши';

  @override
  String get shortcutPlayPause => 'Воспроизведение / Пауза';

  @override
  String get shortcutSpaceKey => 'Пробел';

  @override
  String get shortcutSeekForward => 'Вперёд на 5 с';

  @override
  String get shortcutSeekBackward => 'Назад на 5 с';

  @override
  String get shortcutVolumeUp => 'Громче';

  @override
  String get shortcutVolumeDown => 'Тише';

  @override
  String get shortcutMute => 'Без звука';

  @override
  String get shortcutRepeat => 'Режим повтора';

  @override
  String get shortcutLikeCurrent => 'Лайкнуть текущий трек';

  @override
  String get shortcutDismissOverlay => 'Закрыть экран / окно';

  @override
  String get shortcutBack => 'Назад';

  @override
  String get shortcutForward => 'Вперёд';

  @override
  String get shortcutSwitchTab => 'Переключить вкладку';

  @override
  String get shortcutMediaKeysLabel => 'Медиаклавиши клавиатуры и наушников';

  @override
  String get menuBarSettings => 'Настройки…';

  @override
  String get menuBarView => 'Вид';

  @override
  String get menuBarWindow => 'Окно';

  @override
  String get swatchLilac => 'Сирень';

  @override
  String get swatchSky => 'Небо';

  @override
  String get swatchMint => 'Мята';

  @override
  String get swatchSun => 'Солнце';

  @override
  String get swatchRose => 'Роза';

  @override
  String get swatchFlame => 'Пламя';

  @override
  String get settingsGeneral => 'Основные';

  @override
  String get settingsShortcuts => 'Горячие клавиши';

  @override
  String get settingsAbout => 'О программе';

  @override
  String get settingsAppearance => 'Внешний вид';

  @override
  String get settingsLyrics => 'Тексты песен';

  @override
  String get settingsPlayback => 'Воспроизведение';

  @override
  String get settingsStorage => 'Хранилище';

  @override
  String get settingsAccentColor => 'Акцентный цвет';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLibraryDefaultPage => 'Страница медиатеки по умолчанию';

  @override
  String get langSystem => 'Как в системе';

  @override
  String get settingsMiniLyric => 'Всегда показывать текст в мини-плеере';

  @override
  String get settingsKeepRunning => 'Работать в фоне после закрытия окна';

  @override
  String get settingsTrackChangeNotification => 'Уведомлять о смене трека';

  @override
  String get trayShowWindow => 'Показать окно';

  @override
  String get trayQuit => 'Выйти';

  @override
  String get settingsDynamicIsland => 'Динамический остров';

  @override
  String get settingsDynamicIslandHint =>
      'Показывать текущий трек у выреза вверху экрана; наведите курсор, чтобы открыть управление';

  @override
  String get settingsDockArt =>
      'Показывать обложку альбома вместо значка в Dock во время воспроизведения';

  @override
  String aboutDownloadVersion(String version) {
    return 'Скачать $version';
  }

  @override
  String get aboutChecking => 'Проверка…';

  @override
  String get aboutCheckUpdate => 'Проверить обновления';

  @override
  String get aboutAutoCheck => 'Проверять обновления автоматически';

  @override
  String get aboutSourceAndFeedback => 'Исходный код и обратная связь';

  @override
  String aboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get aboutLogs => 'Журналы';

  @override
  String get aboutLogsHint => 'Приложите к сообщению о проблеме';

  @override
  String get aboutOpenFolder => 'Открыть папку';

  @override
  String get aboutOpen => 'Открыть';

  @override
  String updaterNewVersion(String version) {
    return 'Доступна новая версия $version';
  }

  @override
  String get updaterUpToDate => 'Установлена последняя версия';

  @override
  String get updaterCheckFailed => 'Не удалось проверить обновления';

  @override
  String storageCleared(String size) {
    return 'Очищено $size кэша';
  }

  @override
  String storageLimit(String size) {
    return '/ лимит $size';
  }

  @override
  String storageApi(String size) {
    return 'API $size';
  }

  @override
  String storageAudio(String size) {
    return 'Аудио $size';
  }

  @override
  String storageImage(String size) {
    return 'Изображения $size';
  }

  @override
  String get storageClearing => 'Очистка…';

  @override
  String get storageClearCache => 'Очистить кэш';

  @override
  String get storageCacheLimit => 'Лимит кэша';

  @override
  String get storageUnlimited => 'Без ограничений';

  @override
  String get storageCategoryImages => 'Кэш изображений';

  @override
  String get storageCategoryAudio => 'Аудиокэш';

  @override
  String get storageCategoryApi => 'Кэш API';

  @override
  String get storageCategoryCoverColors => 'Кэш цветов обложек';

  @override
  String get storageCacheFolder => 'Папка кэша';

  @override
  String get storageChangeFolder => 'Изменить';

  @override
  String get storageFolderChanged => 'Папка кэша изменена';

  @override
  String get sourceMusicSource => 'Источник музыки';

  @override
  String get sourceLocal => 'Локальная музыка';

  @override
  String get sourceLocalDesc => 'Воспроизведение аудиофайлов с компьютера';

  @override
  String get sourceBuiltIn => 'Встроенный';

  @override
  String get sourceInUse => 'Активен';

  @override
  String get sourceScanning => 'Сканирование…';

  @override
  String get sourceNoFolders => 'Папки не добавлены';

  @override
  String sourceFolderAlbums(int folders, int albums) {
    return 'Папок: $folders, альбомов: $albums';
  }

  @override
  String get sourceAddFolderEllipsis => 'Добавить папку с музыкой…';

  @override
  String get sourceAddFolder => 'Добавить папку';

  @override
  String get sourceAddMusicFolder => 'Добавить папку с музыкой';

  @override
  String get sourceRescan => 'Пересканировать';

  @override
  String get sourceMusicFolders => 'Папки с музыкой';

  @override
  String get sourceNoFoldersAdded => 'Папки с музыкой ещё не добавлены';

  @override
  String get sourceOpenInFileManager => 'Открыть в проводнике';

  @override
  String get sourceStopScanningFolder => 'Больше не сканировать эту папку';

  @override
  String sourceSwitchedTo(String name) {
    return 'Переключено на «$name»';
  }

  @override
  String get sourceFolderAlreadyScanned => 'Эта папка уже сканируется';

  @override
  String get sourceNoMusicFound => 'Музыка не найдена';

  @override
  String sourceScanningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString трека',
      many: '$countString треков',
      few: '$countString трека',
      one: '1 трек',
    );
    return 'Сканирование… $_temp0';
  }

  @override
  String sourceFoldersUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось прочитать $countString папки, они пропущены',
      many: 'Не удалось прочитать $countString папок, они пропущены',
      few: 'Не удалось прочитать $countString папки, они пропущены',
      one: 'Не удалось прочитать 1 папку, она пропущена',
    );
    return '$_temp0';
  }

  @override
  String get sourceFolderUnreadable => 'Не читается, пропущена';

  @override
  String get sourceCancelScan => 'Отменить сканирование';

  @override
  String get sourceNotFound => 'Источник музыки не найден';

  @override
  String pluginSignedInAs(String name) {
    return 'Вход выполнен: $name';
  }

  @override
  String get tabSongs => 'Треки';

  @override
  String get tabAlbums => 'Альбомы';

  @override
  String get tabPlaylists => 'Плейлисты';

  @override
  String get tabArtists => 'Исполнители';

  @override
  String get tabArtistSearch => 'Исполнители';

  @override
  String get sortTitleAZ => 'Название А-Я';

  @override
  String get sortTitleZA => 'Название Я-А';

  @override
  String get sortReleaseDate => 'Дата выхода';

  @override
  String get sortDefault => 'По умолчанию';

  @override
  String get sortAddedTime => 'Дата добавления';

  @override
  String get sortArtistAZ => 'Исполнитель А-Я';

  @override
  String get sortArtistZA => 'Исполнитель Я-А';

  @override
  String get sortAlbumAZ => 'Альбом А-Я';

  @override
  String get sortAlbumZA => 'Альбом Я-А';

  @override
  String get libraryEmptyTitle => 'Медиатека пуста';

  @override
  String get libraryAddSource => 'Добавить источник';

  @override
  String get libraryNoAlbums => 'Альбомов пока нет';

  @override
  String get libraryNoSongs => 'Треков пока нет';

  @override
  String get libraryNoPlaylists => 'Плейлистов пока нет';

  @override
  String get libraryNoArtists => 'Исполнителей пока нет';

  @override
  String get libraryEarlier => 'Ранее';

  @override
  String get libraryCreatedByMe => 'Мои';

  @override
  String get libraryCollected => 'Сохранённые';

  @override
  String countTracks(int count) {
    return '$count треков';
  }

  @override
  String countSongs(int count) {
    return '$count треков';
  }

  @override
  String countAlbums(int count) {
    return '$count альбомов';
  }

  @override
  String countPlays(String count) {
    return '$count прослуш.';
  }

  @override
  String countComments(String count) {
    return '$count коммент.';
  }

  @override
  String durationHours(int count) {
    return '$count ч';
  }

  @override
  String durationMinutes(int count) {
    return '$count мин';
  }

  @override
  String albumTracksDuration(int tracks, int minutes) {
    return '$tracks треков · $minutes мин';
  }

  @override
  String get albumNotFound => 'Альбом не найден';

  @override
  String get albumKindAlbum => 'Альбом';

  @override
  String get albumKindSingle => 'Сингл';

  @override
  String get albumKindCompilation => 'Сборник';

  @override
  String get albumTracksTitle => 'Треки';

  @override
  String albumReleasedIn(int year) {
    return 'Выпущен в $year';
  }

  @override
  String albumReleasedOn(String date) {
    return 'Выпущен $date';
  }

  @override
  String artistFollowed(String name) {
    return 'Вы подписались на $name';
  }

  @override
  String get artistUnfollowed => 'Подписка отменена';

  @override
  String get artistFollowFailed => 'Не удалось подписаться, попробуйте позже';

  @override
  String get artistUnfollowFailed => 'Не удалось отписаться, попробуйте позже';

  @override
  String get artistSimilar => 'Похожие исполнители';

  @override
  String artistHotTracksOf(String name) {
    return 'Популярные треки $name';
  }

  @override
  String get artistLatestRelease => 'Последний релиз';

  @override
  String get artistHotTracks => 'Популярные треки';

  @override
  String get artistSinglesAndEps => 'Синглы и EP';

  @override
  String get playlistSearchPlaceholder => 'Поиск в плейлисте';

  @override
  String playlistDeleteConfirmTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get playlistDeleteConfirmMessage =>
      'Этот плейлист будет удалён без возможности восстановления.';

  @override
  String get playlistColTitle => 'Название';

  @override
  String get playlistColAlbum => 'Альбом';

  @override
  String get playlistColAdded => 'Добавлен';

  @override
  String get playlistEmpty => 'В плейлисте пока нет треков';

  @override
  String playlistNoMatch(String query) {
    return 'Ничего не найдено по запросу «$query»';
  }

  @override
  String playlistTagCount(String tag, int count) {
    return '«$tag»: $count треков';
  }

  @override
  String get searchPlaceholder =>
      'Поиск треков, альбомов, исполнителей и плейлистов';

  @override
  String get searchSuggestions => 'Поисковые подсказки';

  @override
  String get searchUnsupported => 'Этот плагин не поддерживает поиск.';

  @override
  String get searchRecent => 'Недавние запросы';

  @override
  String get searchRecentResults => 'Недавние результаты';

  @override
  String get searchHot => 'Популярное';

  @override
  String get searchRemoveHistory => 'Удалить из истории';

  @override
  String get searchNoSongs => 'Треки не найдены';

  @override
  String get searchNoAlbums => 'Альбомы не найдены';

  @override
  String get searchNoArtists => 'Исполнители не найдены';

  @override
  String get searchNoPlaylists => 'Плейлисты не найдены';

  @override
  String searchNoResults(String query) {
    return 'Ничего не найдено по запросу «$query»';
  }

  @override
  String searchViewAllSongs(int count) {
    return 'Показать все $count треков';
  }

  @override
  String searchViewAllAlbums(int count) {
    return 'Показать все $count альбомов';
  }

  @override
  String searchAllCount(int count) {
    return 'Все ($count)';
  }

  @override
  String searchQueueName(String query) {
    return 'Поиск «$query»';
  }

  @override
  String get commentSortHot => 'Популярные';

  @override
  String get commentSortLatest => 'Новые';

  @override
  String get commentWrite => 'Написать комментарий';

  @override
  String get commentEmpty => 'Комментариев пока нет';

  @override
  String get commentLoadFailed => 'Не удалось загрузить комментарии';

  @override
  String get commentLikeFailed => 'Не удалось поставить лайк';

  @override
  String get commentAnonymous => 'Аноним';

  @override
  String get commentReply => 'Ответить';

  @override
  String get commentPosted => 'Комментарий опубликован';

  @override
  String get commentReplyPosted => 'Ответ опубликован';

  @override
  String get commentPostFailed => 'Не удалось опубликовать';

  @override
  String get commentWriteTo => 'Комментарий к';

  @override
  String get commentPosting => 'Публикация…';

  @override
  String get commentPost => 'Отправить';

  @override
  String get commentPlaceholder => 'Напишите комментарий…';

  @override
  String commentReplyPlaceholder(String name) {
    return 'Ответить $name…';
  }

  @override
  String get profileLocalUnsupported =>
      'У локальной музыки нет страницы профиля.';

  @override
  String profileSourceUnsupported(String name) {
    return 'У «$name» нет страницы профиля.';
  }

  @override
  String profileSignInHint(String name) {
    return 'Войдите в «$name», чтобы открыть профиль.';
  }

  @override
  String get profileTopArtists => 'Любимые исполнители';

  @override
  String get profileMostPlayed => 'Чаще всего слушаете';

  @override
  String get profileMyPlaylists => 'Мои плейлисты';

  @override
  String signOutConfirmTitle(String name) {
    return 'Выйти из «$name»?';
  }

  @override
  String get signOutConfirmMessage =>
      'Медиатека, плейлисты и рекомендации этого источника будут скрыты\nдо повторного входа.';

  @override
  String signInDialogTitle(String name) {
    return 'Вход в $name';
  }

  @override
  String get signInQrFailed => 'Не удалось создать QR-код';

  @override
  String get remoteNeedSignIn => 'Требуется вход';

  @override
  String remoteErrorKind(String kind) {
    return 'Ошибка ($kind)';
  }

  @override
  String remotePluginMissing(String id) {
    return 'Плагин $id не загружен. Перезагрузите его в настройках.';
  }

  @override
  String get remoteSwitchToLocalHint =>
      'В настройках можно переключиться на локальную музыку';

  @override
  String get remoteNoDiscover =>
      'У плагина нет раздела «Обзор». Воспользуйтесь поиском.';

  @override
  String get remoteNoHome =>
      'У плагина нет главной страницы. Воспользуйтесь поиском.';

  @override
  String get remoteNoContent => 'Здесь пока ничего нет.';

  @override
  String get remotePlayAlbumFailed =>
      'Не удалось воспроизвести альбом, попробуйте позже';

  @override
  String get greetingLateNight => 'Доброй ночи';

  @override
  String get greetingMorning => 'Доброе утро';

  @override
  String get greetingNoon => 'Добрый день';

  @override
  String get greetingAfternoon => 'Добрый день';

  @override
  String get greetingEvening => 'Добрый вечер';

  @override
  String get localRecentlyAdded => 'Недавно добавленные';

  @override
  String get localArtistNotFound => 'Исполнитель не найден';

  @override
  String get localFileMovedOrDeleted => 'Файл перемещён или удалён';

  @override
  String get timeJustNow => 'Только что';

  @override
  String timeMinutesAgo(int count) {
    return '$count мин. назад';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count ч. назад';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count дн. назад';
  }

  @override
  String get timeToday => 'Сегодня';

  @override
  String get timeYesterday => 'Вчера';

  @override
  String dateYear(int year) {
    return '$year г.';
  }

  @override
  String dateYearMonth(int year, int month) {
    return '$month.$year';
  }

  @override
  String dateMonthDay(int month, int day) {
    return '$day.$month';
  }

  @override
  String dateYearMonthDay(int year, int month, int day) {
    return '$day.$month.$year';
  }

  @override
  String toastSignedInAs(String name) {
    return 'Выполнен вход: $name';
  }

  @override
  String get toastNotSignedIn => 'Вход не выполнен';

  @override
  String get toastSignOutFailed => 'Не удалось выйти';

  @override
  String get toastPlayAlbumFailed => 'Не удалось воспроизвести альбом';

  @override
  String get toastPlayPlaylistFailed => 'Не удалось воспроизвести плейлист';

  @override
  String toastPlaybackError(String error) {
    return 'Ошибка воспроизведения: $error';
  }

  @override
  String toastCannotPlayTrack(String title) {
    return 'Невозможно воспроизвести «$title»';
  }

  @override
  String toastStationEmpty(String name) {
    return 'В «$name» нет треков';
  }

  @override
  String toastStationOpenFailed(String name) {
    return 'Не удалось открыть «$name»';
  }

  @override
  String toastAddedToPlaylist(String name) {
    return 'Добавлено в «$name»';
  }

  @override
  String toastAddToPlaylistFailed(String name) {
    return 'Не удалось добавить в «$name»';
  }

  @override
  String toastPlaylistCreated(String name) {
    return 'Плейлист «$name» создан';
  }

  @override
  String get toastCreatePlaylistFailed => 'Не удалось создать плейлист';

  @override
  String get toastRemovedFromPlaylist => 'Удалено из плейлиста';

  @override
  String get toastRemoveFromPlaylistFailed => 'Не удалось удалить из плейлиста';

  @override
  String toastPlaylistRenamed(String name) {
    return 'Переименовано в «$name»';
  }

  @override
  String get toastRenamePlaylistFailed => 'Не удалось переименовать плейлист';

  @override
  String toastPlaylistDeleted(String name) {
    return '«$name» удалён';
  }

  @override
  String get toastDeletePlaylistFailed => 'Не удалось удалить плейлист';

  @override
  String get toastMovePlaylistTrackFailed =>
      'Не удалось изменить порядок треков';

  @override
  String get toastNoSimilarFound => 'Похожие треки не найдены';

  @override
  String toastSimilarQueueName(String title) {
    return 'Похожие на «$title»';
  }

  @override
  String get toastFindSimilarFailed => 'Не удалось найти похожие треки';

  @override
  String toastActionFailed(String title) {
    return '«$title» не удалось';
  }

  @override
  String get toastDisliked => 'Мы будем реже рекомендовать такие треки';

  @override
  String toastDislikeFailed(String name) {
    return 'Не удалось уведомить $name';
  }

  @override
  String get toastLikeFailed => 'Не удалось добавить в любимые';

  @override
  String get toastUnlikeFailed => 'Не удалось убрать из любимых';

  @override
  String get toastSaveAlbumFailed => 'Не удалось сохранить альбом';

  @override
  String get toastUnsaveAlbumFailed => 'Не удалось удалить альбом';

  @override
  String toastAlbumSaved(String title) {
    return '«$title» сохранён';
  }

  @override
  String get toastAlbumUnsaved => 'Удалено из медиатеки';

  @override
  String get toastSavePlaylistFailed => 'Не удалось сохранить плейлист';

  @override
  String get toastUnsavePlaylistFailed => 'Не удалось удалить плейлист';

  @override
  String toastPlaylistSaved(String title) {
    return '«$title» сохранён';
  }

  @override
  String get toastPlaylistUnsaved => 'Удалено из медиатеки';

  @override
  String sourceErrUnsupported(String name, String op) {
    return '$name не поддерживает $op';
  }

  @override
  String sourceErrNotFound(String source) {
    return 'Источник не найден: $source';
  }

  @override
  String get settingsReplayGain => 'Выравнивание громкости';

  @override
  String get settingsReplayGainHint => 'Все треки звучат одинаково громко';

  @override
  String get gainModeOff => 'Выкл.';

  @override
  String get gainModeTrack => 'По треку';

  @override
  String get gainModeAlbum => 'По альбому';

  @override
  String get gainModeSmart => 'Умное';

  @override
  String get gainModeOffInfo => 'Треки звучат с исходной громкостью.';

  @override
  String get gainModeTrackInfo =>
      'Каждый трек приводится к похожей громкости. Подходит для случайного порядка и плейлистов с песнями из разных альбомов.';

  @override
  String get gainModeAlbumInfo =>
      'Весь альбом выравнивается целиком, разница громкости между его песнями сохраняется. Подходит для прослушивания альбомов целиком.';

  @override
  String get gainModeSmartInfo =>
      'При воспроизведении альбома по порядку — «По альбому», в остальных случаях (случайный порядок, плейлисты, радио) — «По треку».';

  @override
  String get gainModeNote =>
      'Нужны теги ReplayGain в файле или данные о громкости от плагина. Треки без них не выравниваются.';

  @override
  String get settingsEqualizer => 'Эквалайзер';

  @override
  String get eqPresetFlat => 'Ровный';

  @override
  String get eqPresetPop => 'Поп';

  @override
  String get eqPresetRock => 'Рок';

  @override
  String get eqPresetVocal => 'Вокал';

  @override
  String get eqPresetBassBoost => 'Басы+';

  @override
  String get eqPresetTrebleBoost => 'Высокие+';

  @override
  String get eqPresetClassical => 'Классика';

  @override
  String get eqPresetJazz => 'Джаз';

  @override
  String get eqPresetElectronic => 'Электроника';

  @override
  String get eqPresetCustom => 'Свой';

  @override
  String get sleepTimer => 'Таймер сна';

  @override
  String sleepMinutes(int n) {
    return '$n мин';
  }

  @override
  String get sleepCustom => 'Своё…';

  @override
  String get sleepAfterTrack => 'После этого трека';

  @override
  String get sleepOff => 'Выключить таймер';

  @override
  String sleepLeft(String time) {
    return 'Осталось $time';
  }

  @override
  String get sleepCustomTitle => 'Остановить через';

  @override
  String get sleepCustomPlaceholder => 'Минуты';

  @override
  String get sleepCustomAction => 'Запустить';

  @override
  String toastSleepIn(int n) {
    return 'Остановка через $n мин';
  }

  @override
  String get toastSleepAfterTrack => 'Остановка после этого трека';

  @override
  String get toastSleepOff => 'Таймер сна выключен';

  @override
  String get shortcutEnableGlobal => 'Включить глобальные горячие клавиши';

  @override
  String get shortcutResetDefaults => 'Сбросить';

  @override
  String get shortcutColumnAction => 'Действие';

  @override
  String get shortcutScopeApp => 'В приложении';

  @override
  String get shortcutScopeGlobal => 'Глобальные';

  @override
  String get shortcutUnset => 'Не задано';

  @override
  String get shortcutOpenSearch => 'Открыть поиск';

  @override
  String get shortcutModifiers => 'Модификаторы';

  @override
  String get shortcutMainKey => 'Клавиша';

  @override
  String get shortcutMoreKeys => 'Другие клавиши';

  @override
  String get shortcutCommonKeys => 'Основные клавиши';

  @override
  String get shortcutClear => 'Очистить';

  @override
  String get shortcutReplace => 'Заменить';

  @override
  String shortcutConflictUsedBy(String action) {
    return 'Занято: «$action»';
  }
}
