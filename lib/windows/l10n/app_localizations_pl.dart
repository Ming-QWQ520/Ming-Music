// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get navHome => 'Główna';

  @override
  String get navDiscover => 'Odkrywaj';

  @override
  String get navLibrary => 'Biblioteka';

  @override
  String get navSearch => 'Szukaj';

  @override
  String get navSearchPage => 'Szukaj';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get actionPlay => 'Odtwórz';

  @override
  String get actionPause => 'Wstrzymaj';

  @override
  String get actionPlayAll => 'Odtwórz wszystko';

  @override
  String get actionShuffle => 'Losowo';

  @override
  String get actionNext => 'Następny';

  @override
  String get actionPrev => 'Poprzedni';

  @override
  String get actionLike => 'Polub';

  @override
  String get actionUnlike => 'Usuń z polubionych';

  @override
  String get actionSaveAlbum => 'Zapisz album';

  @override
  String get actionSavePlaylist => 'Zapisz playlistę';

  @override
  String get actionUnsave => 'Usuń z biblioteki';

  @override
  String get actionFollow => 'Obserwuj';

  @override
  String get actionFollowing => 'Obserwujesz';

  @override
  String get actionUnfollow => 'Przestań obserwować';

  @override
  String get actionMore => 'Więcej';

  @override
  String get actionBack => 'Wstecz';

  @override
  String get actionClose => 'Zamknij';

  @override
  String get windowMinimize => 'Minimalizuj';

  @override
  String get windowMaximize => 'Maksymalizuj';

  @override
  String get windowRestore => 'Przywróć rozmiar';

  @override
  String get actionCancel => 'Anuluj';

  @override
  String get actionConfirm => 'OK';

  @override
  String get actionClear => 'Wyczyść';

  @override
  String get actionClearShort => 'Wyczyść';

  @override
  String get actionRetry => 'Ponów';

  @override
  String get actionOpen => 'Otwórz';

  @override
  String get actionReset => 'Resetuj';

  @override
  String get actionAdd => 'Dodaj';

  @override
  String get actionSelect => 'Wybierz';

  @override
  String get actionAll => 'Wszystko';

  @override
  String get actionCollapse => 'Zwiń';

  @override
  String get actionExpandAllCategories => 'Wszystkie kategorie';

  @override
  String get actionPrevPage => 'Poprzednia strona';

  @override
  String get actionNextPage => 'Następna strona';

  @override
  String get actionViewFullText => 'Czytaj więcej';

  @override
  String get actionSignIn => 'Zaloguj się';

  @override
  String get actionSignOut => 'Wyloguj się';

  @override
  String get actionManageSources => 'Zarządzaj źródłami';

  @override
  String get actionGoSearch => 'Przejdź do szukania';

  @override
  String get actionLoadMore => 'Wczytaj więcej';

  @override
  String get stateLoading => 'Ładowanie…';

  @override
  String get stateLoadingShort => 'Ładowanie…';

  @override
  String get stateLoadFailed => 'Nie udało się wczytać';

  @override
  String get stateCouldNotLoad => 'Nie udało się wczytać';

  @override
  String get stateSigningIn => 'Logowanie…';

  @override
  String get stateSignedIn => 'Zalogowano';

  @override
  String get stateNotSignedIn => 'Nie zalogowano';

  @override
  String get stateCopied => 'Skopiowano';

  @override
  String get miniShuffleOn => 'Odtwarzanie losowe: wł.';

  @override
  String get miniRepeatOn => 'Powtarzaj wszystko';

  @override
  String get miniRepeatOne => 'Powtarzaj utwór';

  @override
  String get miniRepeatOff => 'Nie powtarzaj';

  @override
  String get miniQueue => 'Kolejka';

  @override
  String get miniOpenNowPlaying => 'Otwórz Teraz odtwarzane';

  @override
  String get miniMute => 'Wycisz';

  @override
  String get npTitle => 'Teraz odtwarzane';

  @override
  String get npComments => 'Komentarze';

  @override
  String get npSimilar => 'Podobne';

  @override
  String npSimilarTo(String title) {
    return 'Podobne do $title';
  }

  @override
  String get npNoSimilar => 'Nie znaleziono podobnych utworów';

  @override
  String get npUpNext => 'Następne';

  @override
  String get npQueueEmpty => 'Brak kolejnych utworów w kolejce';

  @override
  String get npFromPrefix => 'Z ';

  @override
  String get npViewAlbum => 'Przejdź do albumu';

  @override
  String get npViewArtist => 'Przejdź do wykonawcy';

  @override
  String get menuPlayNext => 'Odtwórz jako następny';

  @override
  String get menuAddedNext => 'Odtworzy się jako następny';

  @override
  String get menuAddToQueue => 'Dodaj do kolejki';

  @override
  String get menuAddedToQueue => 'Dodano do kolejki';

  @override
  String get menuAddToPlaylist => 'Dodaj do playlisty';

  @override
  String get menuCreatePlaylist => 'Nowa playlista';

  @override
  String get menuPlaylistNamePlaceholder => 'Nazwa playlisty';

  @override
  String get menuCreateAndAdd => 'Utwórz i dodaj';

  @override
  String get menuPlaySimilar => 'Odtwórz podobne';

  @override
  String get menuDislike => 'Nie lubię';

  @override
  String get menuRemoveFromPlaylist => 'Usuń z playlisty';

  @override
  String get menuRenamePlaylist => 'Zmień nazwę playlisty';

  @override
  String get menuDeletePlaylist => 'Usuń playlistę';

  @override
  String get shortcutGroupPlayback => 'Odtwarzanie';

  @override
  String get shortcutGroupMediaKeys => 'Klawisze multimedialne';

  @override
  String get shortcutPlayPause => 'Odtwórz / Wstrzymaj';

  @override
  String get shortcutSpaceKey => 'Spacja';

  @override
  String get shortcutSeekForward => 'Przewiń do przodu o 5 s';

  @override
  String get shortcutSeekBackward => 'Przewiń do tyłu o 5 s';

  @override
  String get shortcutVolumeUp => 'Głośniej';

  @override
  String get shortcutVolumeDown => 'Ciszej';

  @override
  String get shortcutMute => 'Wycisz';

  @override
  String get shortcutRepeat => 'Tryb powtarzania';

  @override
  String get shortcutLikeCurrent => 'Polub bieżący utwór';

  @override
  String get shortcutDismissOverlay => 'Zamknij Teraz odtwarzane / okno';

  @override
  String get shortcutBack => 'Wstecz';

  @override
  String get shortcutForward => 'Dalej';

  @override
  String get shortcutSwitchTab => 'Przełącz kartę paska bocznego';

  @override
  String get shortcutMediaKeysLabel =>
      'Klawisze multimedialne i przyciski słuchawek';

  @override
  String get menuBarSettings => 'Ustawienia…';

  @override
  String get menuBarView => 'Widok';

  @override
  String get menuBarWindow => 'Okno';

  @override
  String get swatchLilac => 'Liliowy';

  @override
  String get swatchSky => 'Błękitny';

  @override
  String get swatchMint => 'Miętowy';

  @override
  String get swatchSun => 'Słoneczny';

  @override
  String get swatchRose => 'Różany';

  @override
  String get swatchFlame => 'Płomień';

  @override
  String get settingsGeneral => 'Ogólne';

  @override
  String get settingsShortcuts => 'Skróty';

  @override
  String get settingsAbout => 'O aplikacji';

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get settingsLyrics => 'Teksty';

  @override
  String get settingsPlayback => 'Odtwarzanie';

  @override
  String get settingsStorage => 'Pamięć';

  @override
  String get settingsAccentColor => 'Kolor wiodący';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsLibraryDefaultPage => 'Domyślna karta Biblioteki';

  @override
  String get langSystem => 'Język systemu';

  @override
  String get settingsMiniLyric => 'Zawsze pokazuj tekst w miniodtwarzaczu';

  @override
  String get settingsKeepRunning => 'Działaj w tle po zamknięciu okna';

  @override
  String get settingsTrackChangeNotification => 'Powiadamiaj o zmianie utworu';

  @override
  String get trayShowWindow => 'Pokaż okno';

  @override
  String get trayQuit => 'Zakończ';

  @override
  String get settingsDynamicIsland => 'Dynamic Island';

  @override
  String get settingsDynamicIslandHint =>
      'Wyświetla bieżący utwór przy górnym wycięciu; najedź kursorem, aby rozwinąć sterowanie';

  @override
  String get settingsDockArt => 'Używaj okładki albumu jako ikony w Docku';

  @override
  String aboutDownloadVersion(String version) {
    return 'Pobierz $version';
  }

  @override
  String get aboutChecking => 'Sprawdzanie…';

  @override
  String get aboutCheckUpdate => 'Sprawdź aktualizacje';

  @override
  String get aboutAutoCheck => 'Automatycznie sprawdzaj aktualizacje';

  @override
  String get aboutSourceAndFeedback => 'Kod źródłowy i opinie';

  @override
  String aboutVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String get aboutLogs => 'Pliki dziennika';

  @override
  String get aboutLogsHint => 'Dołącz przy zgłaszaniu problemu';

  @override
  String get aboutOpenFolder => 'Otwórz folder';

  @override
  String get aboutOpen => 'Otwórz';

  @override
  String updaterNewVersion(String version) {
    return 'Dostępna nowa wersja $version';
  }

  @override
  String get updaterUpToDate => 'Masz najnowszą wersję';

  @override
  String get updaterCheckFailed => 'Nie udało się sprawdzić aktualizacji';

  @override
  String storageCleared(String size) {
    return 'Wyczyszczono $size pamięci podręcznej';
  }

  @override
  String storageLimit(String size) {
    return '/ limit $size';
  }

  @override
  String storageApi(String size) {
    return 'API $size';
  }

  @override
  String storageAudio(String size) {
    return 'Audio $size';
  }

  @override
  String storageImage(String size) {
    return 'Obrazy $size';
  }

  @override
  String get storageClearing => 'Czyszczenie…';

  @override
  String get storageClearCache => 'Wyczyść pamięć podręczną';

  @override
  String get storageCacheLimit => 'Limit pamięci podręcznej';

  @override
  String get storageUnlimited => 'Bez limitu';

  @override
  String get storageCategoryImages => 'Pamięć podręczna obrazów';

  @override
  String get storageCategoryAudio => 'Pamięć podręczna audio';

  @override
  String get storageCategoryApi => 'Pamięć podręczna API';

  @override
  String get storageCategoryCoverColors => 'Pamięć podręczna kolorów okładek';

  @override
  String get storageCacheFolder => 'Folder pamięci podręcznej';

  @override
  String get storageChangeFolder => 'Zmień';

  @override
  String get storageFolderChanged => 'Zaktualizowano folder pamięci podręcznej';

  @override
  String get sourceMusicSource => 'Źródło muzyki';

  @override
  String get sourceLocal => 'Muzyka lokalna';

  @override
  String get sourceLocalDesc => 'Odtwarzaj pliki audio zapisane na komputerze';

  @override
  String get sourceBuiltIn => 'Wbudowane';

  @override
  String get sourceInUse => 'Aktywne';

  @override
  String get sourceScanning => 'Skanowanie…';

  @override
  String get sourceNoFolders => 'Nie dodano folderów';

  @override
  String sourceFolderAlbums(int folders, int albums) {
    return 'Folderów: $folders, albumów: $albums';
  }

  @override
  String get sourceAddFolderEllipsis => 'Dodaj folder z muzyką…';

  @override
  String get sourceAddFolder => 'Dodaj folder';

  @override
  String get sourceAddMusicFolder => 'Dodaj folder z muzyką';

  @override
  String get sourceRescan => 'Skanuj ponownie';

  @override
  String get sourceMusicFolders => 'Foldery z muzyką';

  @override
  String get sourceNoFoldersAdded => 'Nie dodano jeszcze folderów z muzyką';

  @override
  String get sourceOpenInFileManager => 'Otwórz w menedżerze plików';

  @override
  String get sourceStopScanningFolder => 'Przestań skanować ten folder';

  @override
  String sourceSwitchedTo(String name) {
    return 'Przełączono na \"$name\"';
  }

  @override
  String get sourceFolderAlreadyScanned => 'Ten folder jest już skanowany';

  @override
  String get sourceNoMusicFound => 'Nie znaleziono muzyki';

  @override
  String sourceScanningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString utworu',
      many: '$countString utworów',
      few: '$countString utwory',
      one: '1 utwór',
    );
    return 'Skanowanie… $_temp0';
  }

  @override
  String sourceFoldersUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się odczytać $countString folderu, pominięto',
      many: 'Nie udało się odczytać $countString folderów, pominięto',
      few: 'Nie udało się odczytać $countString folderów, pominięto',
      one: 'Nie udało się odczytać 1 folderu, pominięto',
    );
    return '$_temp0';
  }

  @override
  String get sourceFolderUnreadable => 'Nie udało się odczytać, pominięto';

  @override
  String get sourceCancelScan => 'Anuluj skanowanie';

  @override
  String get sourceNotFound => 'Nie znaleziono źródła muzyki';

  @override
  String pluginSignedInAs(String name) {
    return 'Zalogowano jako $name';
  }

  @override
  String get tabSongs => 'Utwory';

  @override
  String get tabAlbums => 'Albumy';

  @override
  String get tabPlaylists => 'Playlisty';

  @override
  String get tabArtists => 'Wykonawcy';

  @override
  String get tabArtistSearch => 'Wykonawcy';

  @override
  String get sortTitleAZ => 'Tytuł A-Z';

  @override
  String get sortTitleZA => 'Tytuł Z-A';

  @override
  String get sortReleaseDate => 'Data wydania';

  @override
  String get sortDefault => 'Domyślne';

  @override
  String get sortAddedTime => 'Data dodania';

  @override
  String get sortArtistAZ => 'Wykonawca A-Z';

  @override
  String get sortArtistZA => 'Wykonawca Z-A';

  @override
  String get sortAlbumAZ => 'Album A-Z';

  @override
  String get sortAlbumZA => 'Album Z-A';

  @override
  String get libraryEmptyTitle => 'Twoja biblioteka jest pusta';

  @override
  String get libraryAddSource => 'Dodaj źródło muzyki';

  @override
  String get libraryNoAlbums => 'Brak albumów';

  @override
  String get libraryNoSongs => 'Brak utworów';

  @override
  String get libraryNoPlaylists => 'Brak playlist';

  @override
  String get libraryNoArtists => 'Brak wykonawców';

  @override
  String get libraryEarlier => 'Wcześniej';

  @override
  String get libraryCreatedByMe => 'Utworzone przeze mnie';

  @override
  String get libraryCollected => 'Zapisane';

  @override
  String countTracks(int count) {
    return 'Utworów: $count';
  }

  @override
  String countSongs(int count) {
    return 'Utworów: $count';
  }

  @override
  String countAlbums(int count) {
    return 'Albumów: $count';
  }

  @override
  String countPlays(String count) {
    return 'Odtworzeń: $count';
  }

  @override
  String countComments(String count) {
    return 'Komentarzy: $count';
  }

  @override
  String durationHours(int count) {
    return '$count godz.';
  }

  @override
  String durationMinutes(int count) {
    return '$count min';
  }

  @override
  String albumTracksDuration(int tracks, int minutes) {
    return '$tracks utw. · $minutes min';
  }

  @override
  String get albumNotFound => 'Nie znaleziono albumu';

  @override
  String get albumKindAlbum => 'Album';

  @override
  String get albumKindSingle => 'Singiel';

  @override
  String get albumKindCompilation => 'Kompilacja';

  @override
  String get albumTracksTitle => 'Utwory';

  @override
  String albumReleasedIn(int year) {
    return 'Wydano w $year';
  }

  @override
  String albumReleasedOn(String date) {
    return 'Wydano $date';
  }

  @override
  String artistFollowed(String name) {
    return 'Obserwujesz $name';
  }

  @override
  String get artistUnfollowed => 'Przestano obserwować';

  @override
  String get artistFollowFailed =>
      'Nie udało się zaobserwować, spróbuj ponownie później';

  @override
  String get artistUnfollowFailed =>
      'Nie udało się przestać obserwować, spróbuj ponownie później';

  @override
  String get artistSimilar => 'Podobni wykonawcy';

  @override
  String artistHotTracksOf(String name) {
    return 'Popularne utwory: $name';
  }

  @override
  String get artistLatestRelease => 'Najnowsze wydanie';

  @override
  String get artistHotTracks => 'Popularne utwory';

  @override
  String get artistSinglesAndEps => 'Single i EP-ki';

  @override
  String get playlistSearchPlaceholder => 'Szukaj na playliście';

  @override
  String playlistDeleteConfirmTitle(String name) {
    return 'Usunąć \"$name\"?';
  }

  @override
  String get playlistDeleteConfirmMessage =>
      'Ta playlista zostanie trwale usunięta.';

  @override
  String get playlistColTitle => 'Tytuł';

  @override
  String get playlistColAlbum => 'Album';

  @override
  String get playlistColAdded => 'Dodano';

  @override
  String get playlistEmpty => 'Brak utworów na tej playliście';

  @override
  String playlistNoMatch(String query) {
    return 'Brak wyników dla \"$query\"';
  }

  @override
  String playlistTagCount(String tag, int count) {
    return '\"$tag\": $count utw.';
  }

  @override
  String get searchPlaceholder =>
      'Szukaj utworów, albumów, wykonawców i playlist';

  @override
  String get searchSuggestions => 'Podpowiedzi wyszukiwania';

  @override
  String get searchUnsupported => 'Ta wtyczka nie obsługuje wyszukiwania.';

  @override
  String get searchRecent => 'Ostatnie wyszukiwania';

  @override
  String get searchRecentResults => 'Ostatnie wyniki';

  @override
  String get searchHot => 'Popularne';

  @override
  String get searchRemoveHistory => 'Usuń z historii';

  @override
  String get searchNoSongs => 'Nie znaleziono utworów';

  @override
  String get searchNoAlbums => 'Nie znaleziono albumów';

  @override
  String get searchNoArtists => 'Nie znaleziono wykonawców';

  @override
  String get searchNoPlaylists => 'Nie znaleziono playlist';

  @override
  String searchNoResults(String query) {
    return 'Brak wyników dla \"$query\"';
  }

  @override
  String searchViewAllSongs(int count) {
    return 'Zobacz wszystkie utwory ($count)';
  }

  @override
  String searchViewAllAlbums(int count) {
    return 'Zobacz wszystkie albumy ($count)';
  }

  @override
  String searchAllCount(int count) {
    return 'Wszystkie ($count)';
  }

  @override
  String searchQueueName(String query) {
    return 'Szukaj \"$query\"';
  }

  @override
  String get commentSortHot => 'Popularne';

  @override
  String get commentSortLatest => 'Najnowsze';

  @override
  String get commentWrite => 'Napisz komentarz';

  @override
  String get commentEmpty => 'Brak komentarzy';

  @override
  String get commentLoadFailed => 'Nie udało się wczytać komentarzy';

  @override
  String get commentLikeFailed => 'Nie udało się polubić';

  @override
  String get commentAnonymous => 'Anonimowy';

  @override
  String get commentReply => 'Odpowiedz';

  @override
  String get commentPosted => 'Opublikowano komentarz';

  @override
  String get commentReplyPosted => 'Opublikowano odpowiedź';

  @override
  String get commentPostFailed => 'Nie udało się opublikować';

  @override
  String get commentWriteTo => 'Skomentuj';

  @override
  String get commentPosting => 'Publikowanie…';

  @override
  String get commentPost => 'Opublikuj';

  @override
  String get commentPlaceholder => 'Napisz komentarz…';

  @override
  String commentReplyPlaceholder(String name) {
    return 'Odpowiedz użytkownikowi $name…';
  }

  @override
  String get profileLocalUnsupported => 'Muzyka lokalna nie ma strony profilu.';

  @override
  String profileSourceUnsupported(String name) {
    return '\"$name\" nie ma strony profilu.';
  }

  @override
  String profileSignInHint(String name) {
    return 'Zaloguj się do \"$name\", aby zobaczyć swój profil.';
  }

  @override
  String get profileTopArtists => 'Najczęściej słuchani wykonawcy';

  @override
  String get profileMostPlayed => 'Najczęściej odtwarzane';

  @override
  String get profileMyPlaylists => 'Moje playlisty';

  @override
  String signOutConfirmTitle(String name) {
    return 'Wylogować się z \"$name\"?';
  }

  @override
  String get signOutConfirmMessage =>
      'Twoja biblioteka, playlisty i rekomendacje z tego źródła zostaną ukryte,\ndopóki nie zalogujesz się ponownie.';

  @override
  String signInDialogTitle(String name) {
    return 'Zaloguj się do $name';
  }

  @override
  String get signInQrFailed => 'Nie udało się wygenerować kodu QR';

  @override
  String get remoteNeedSignIn => 'Wymagane logowanie';

  @override
  String remoteErrorKind(String kind) {
    return 'Błąd ($kind)';
  }

  @override
  String remotePluginMissing(String id) {
    return 'Wtyczka $id nie jest wczytana. Możesz przeładować wtyczki w Ustawieniach.';
  }

  @override
  String get remoteSwitchToLocalHint =>
      'Możesz wrócić do Muzyki lokalnej w Ustawieniach';

  @override
  String get remoteNoDiscover =>
      'Ta wtyczka nie ma strony Odkrywaj. Spróbuj wyszukiwania.';

  @override
  String get remoteNoHome =>
      'Ta wtyczka nie ma strony głównej. Spróbuj wyszukiwania.';

  @override
  String get remoteNoContent => 'Brak zawartości.';

  @override
  String get remotePlayAlbumFailed =>
      'Nie udało się odtworzyć tego albumu, spróbuj ponownie później';

  @override
  String get greetingLateNight => 'Późna noc';

  @override
  String get greetingMorning => 'Dzień dobry';

  @override
  String get greetingNoon => 'Dzień dobry';

  @override
  String get greetingAfternoon => 'Miłego popołudnia';

  @override
  String get greetingEvening => 'Dobry wieczór';

  @override
  String get localRecentlyAdded => 'Ostatnio dodane';

  @override
  String get localArtistNotFound => 'Nie znaleziono wykonawcy';

  @override
  String get localFileMovedOrDeleted => 'Plik został przeniesiony lub usunięty';

  @override
  String get timeJustNow => 'Przed chwilą';

  @override
  String timeMinutesAgo(int count) {
    return '$count min temu';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count godz. temu';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count dn. temu';
  }

  @override
  String get timeToday => 'Dzisiaj';

  @override
  String get timeYesterday => 'Wczoraj';

  @override
  String dateYear(int year) {
    return '$year';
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
    return 'Zalogowano: $name';
  }

  @override
  String get toastNotSignedIn => 'Nie zalogowano';

  @override
  String get toastSignOutFailed => 'Nie udało się wylogować';

  @override
  String get toastPlayAlbumFailed => 'Nie udało się odtworzyć tego albumu';

  @override
  String get toastPlayPlaylistFailed => 'Nie udało się odtworzyć tej playlisty';

  @override
  String toastPlaybackError(String error) {
    return 'Błąd odtwarzania: $error';
  }

  @override
  String toastCannotPlayTrack(String title) {
    return 'Nie można odtworzyć \"$title\"';
  }

  @override
  String toastStationEmpty(String name) {
    return 'Brak utworów w $name';
  }

  @override
  String toastStationOpenFailed(String name) {
    return 'Nie udało się otworzyć $name';
  }

  @override
  String toastAddedToPlaylist(String name) {
    return 'Dodano do \"$name\"';
  }

  @override
  String toastAddToPlaylistFailed(String name) {
    return 'Nie udało się dodać do \"$name\"';
  }

  @override
  String toastPlaylistCreated(String name) {
    return 'Utworzono playlistę \"$name\"';
  }

  @override
  String get toastCreatePlaylistFailed => 'Nie udało się utworzyć playlisty';

  @override
  String get toastRemovedFromPlaylist => 'Usunięto z playlisty';

  @override
  String get toastRemoveFromPlaylistFailed =>
      'Nie udało się usunąć z playlisty';

  @override
  String toastPlaylistRenamed(String name) {
    return 'Zmieniono nazwę na \"$name\"';
  }

  @override
  String get toastRenamePlaylistFailed =>
      'Nie udało się zmienić nazwy playlisty';

  @override
  String toastPlaylistDeleted(String name) {
    return 'Usunięto \"$name\"';
  }

  @override
  String get toastDeletePlaylistFailed => 'Nie udało się usunąć playlisty';

  @override
  String get toastMovePlaylistTrackFailed =>
      'Nie udało się zmienić kolejności utworów';

  @override
  String get toastNoSimilarFound => 'Nie znaleziono podobnych utworów';

  @override
  String toastSimilarQueueName(String title) {
    return 'Podobne do \"$title\"';
  }

  @override
  String get toastFindSimilarFailed =>
      'Nie udało się znaleźć podobnych utworów';

  @override
  String toastActionFailed(String title) {
    return 'Działanie \"$title\" nie powiodło się';
  }

  @override
  String get toastDisliked => 'Będziemy polecać mniej takich utworów';

  @override
  String toastDislikeFailed(String name) {
    return 'Nie udało się powiadomić $name';
  }

  @override
  String get toastLikeFailed => 'Nie udało się polubić tego utworu';

  @override
  String get toastUnlikeFailed => 'Nie udało się usunąć z polubionych';

  @override
  String get toastSaveAlbumFailed => 'Nie udało się zapisać tego albumu';

  @override
  String get toastUnsaveAlbumFailed => 'Nie udało się usunąć tego albumu';

  @override
  String toastAlbumSaved(String title) {
    return 'Zapisano \"$title\"';
  }

  @override
  String get toastAlbumUnsaved => 'Usunięto z biblioteki';

  @override
  String get toastSavePlaylistFailed => 'Nie udało się zapisać tej playlisty';

  @override
  String get toastUnsavePlaylistFailed => 'Nie udało się usunąć tej playlisty';

  @override
  String toastPlaylistSaved(String title) {
    return 'Zapisano \"$title\"';
  }

  @override
  String get toastPlaylistUnsaved => 'Usunięto z biblioteki';

  @override
  String sourceErrUnsupported(String name, String op) {
    return '$name nie obsługuje operacji $op';
  }

  @override
  String sourceErrNotFound(String source) {
    return 'Nie znaleziono źródła: $source';
  }

  @override
  String get settingsReplayGain => 'Normalizacja głośności';

  @override
  String get settingsReplayGainHint =>
      'Odtwarza wszystkie utwory z podobną głośnością';

  @override
  String get gainModeOff => 'Wyłączona';

  @override
  String get gainModeTrack => 'Na utwór';

  @override
  String get gainModeAlbum => 'Na album';

  @override
  String get gainModeSmart => 'Inteligentna';

  @override
  String get gainModeOffInfo => 'Utwory odtwarzane są z oryginalną głośnością.';

  @override
  String get gainModeTrackInfo =>
      'Każdy utwór jest wyrównywany do podobnej głośności. Najlepsze do odtwarzania losowego lub playlist z różnych albumów.';

  @override
  String get gainModeAlbumInfo =>
      'Cały album jest regulowany wspólnie, zachowując naturalną dynamikę między utworami. Najlepsze do słuchania całych albumów.';

  @override
  String get gainModeSmartInfo =>
      'Używa trybu Na album przy odtwarzaniu albumu po kolei, a Na utwór w pozostałych przypadkach (losowo, playlisty, radio).';

  @override
  String get gainModeNote =>
      'Wymaga tagów ReplayGain w pliku lub danych o głośności z wtyczki. Utwory bez tych informacji nie są korygowane.';

  @override
  String get settingsEqualizer => 'Korektor';

  @override
  String get eqPresetFlat => 'Płaski';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetVocal => 'Wokal';

  @override
  String get eqPresetBassBoost => 'Podbicie basu';

  @override
  String get eqPresetTrebleBoost => 'Podbicie wysokich tonów';

  @override
  String get eqPresetClassical => 'Klasyczna';

  @override
  String get eqPresetJazz => 'Jazz';

  @override
  String get eqPresetElectronic => 'Elektroniczna';

  @override
  String get eqPresetCustom => 'Własny';

  @override
  String get sleepTimer => 'Wyłącznik czasowy';

  @override
  String sleepMinutes(int n) {
    return '$n min';
  }

  @override
  String get sleepCustom => 'Własny…';

  @override
  String get sleepAfterTrack => 'Po tym utworze';

  @override
  String get sleepOff => 'Wyłącz timer';

  @override
  String sleepLeft(String time) {
    return 'Pozostało $time';
  }

  @override
  String get sleepCustomTitle => 'Zatrzymaj odtwarzanie po';

  @override
  String get sleepCustomPlaceholder => 'Minuty';

  @override
  String get sleepCustomAction => 'Start';

  @override
  String toastSleepIn(int n) {
    return 'Odtwarzanie zatrzyma się za $n min';
  }

  @override
  String get toastSleepAfterTrack => 'Odtwarzanie zatrzyma się po tym utworze';

  @override
  String get toastSleepOff => 'Wyłącznik czasowy wyłączony';

  @override
  String get shortcutEnableGlobal => 'Włącz skróty globalne';

  @override
  String get shortcutResetDefaults => 'Przywróć domyślne';

  @override
  String get shortcutColumnAction => 'Akcja';

  @override
  String get shortcutScopeApp => 'W aplikacji';

  @override
  String get shortcutScopeGlobal => 'Globalne';

  @override
  String get shortcutUnset => 'Nie ustawiono';

  @override
  String get shortcutOpenSearch => 'Otwórz szukanie';

  @override
  String get shortcutModifiers => 'Modyfikatory';

  @override
  String get shortcutMainKey => 'Klawisz';

  @override
  String get shortcutMoreKeys => 'Więcej klawiszy';

  @override
  String get shortcutCommonKeys => 'Popularne klawisze';

  @override
  String get shortcutClear => 'Wyczyść';

  @override
  String get shortcutReplace => 'Zastąp';

  @override
  String shortcutConflictUsedBy(String action) {
    return 'Używane przez \"$action\"';
  }
}
