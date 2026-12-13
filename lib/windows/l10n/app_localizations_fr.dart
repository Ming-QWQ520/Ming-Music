// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navHome => 'Accueil';

  @override
  String get navDiscover => 'Explorer';

  @override
  String get navLibrary => 'Bibliothèque';

  @override
  String get navSearch => 'Rechercher';

  @override
  String get navSearchPage => 'Recherche';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get actionPlay => 'Lire';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionPlayAll => 'Tout lire';

  @override
  String get actionShuffle => 'Aléatoire';

  @override
  String get actionNext => 'Suivant';

  @override
  String get actionPrev => 'Précédent';

  @override
  String get actionLike => 'J\'aime';

  @override
  String get actionUnlike => 'Ne plus aimer';

  @override
  String get actionSaveAlbum => 'Enregistrer l\'album';

  @override
  String get actionSavePlaylist => 'Enregistrer la playlist';

  @override
  String get actionUnsave => 'Retirer de la bibliothèque';

  @override
  String get actionFollow => 'Suivre';

  @override
  String get actionFollowing => 'Suivi';

  @override
  String get actionUnfollow => 'Ne plus suivre';

  @override
  String get actionMore => 'Plus';

  @override
  String get actionBack => 'Retour';

  @override
  String get actionClose => 'Fermer';

  @override
  String get windowMinimize => 'Réduire';

  @override
  String get windowMaximize => 'Agrandir';

  @override
  String get windowRestore => 'Niveau inférieur';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionConfirm => 'OK';

  @override
  String get actionClear => 'Effacer';

  @override
  String get actionClearShort => 'Effacer';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionOpen => 'Ouvrir';

  @override
  String get actionReset => 'Réinitialiser';

  @override
  String get actionAdd => 'Ajouter';

  @override
  String get actionSelect => 'Sélectionner';

  @override
  String get actionAll => 'Tout';

  @override
  String get actionCollapse => 'Réduire';

  @override
  String get actionExpandAllCategories => 'Toutes les catégories';

  @override
  String get actionPrevPage => 'Page précédente';

  @override
  String get actionNextPage => 'Page suivante';

  @override
  String get actionViewFullText => 'Lire la suite';

  @override
  String get actionSignIn => 'Se connecter';

  @override
  String get actionSignOut => 'Se déconnecter';

  @override
  String get actionManageSources => 'Gérer les sources';

  @override
  String get actionGoSearch => 'Aller à la recherche';

  @override
  String get actionLoadMore => 'Charger plus';

  @override
  String get stateLoading => 'Chargement…';

  @override
  String get stateLoadingShort => 'Chargement…';

  @override
  String get stateLoadFailed => 'Échec du chargement';

  @override
  String get stateCouldNotLoad => 'Impossible de charger';

  @override
  String get stateSigningIn => 'Connexion…';

  @override
  String get stateSignedIn => 'Connecté';

  @override
  String get stateNotSignedIn => 'Non connecté';

  @override
  String get stateCopied => 'Copié';

  @override
  String get miniShuffleOn => 'Aléatoire : activé';

  @override
  String get miniRepeatOn => 'Tout répéter';

  @override
  String get miniRepeatOne => 'Répéter le titre';

  @override
  String get miniRepeatOff => 'Ne pas répéter';

  @override
  String get miniQueue => 'File d\'attente';

  @override
  String get miniOpenNowPlaying => 'Ouvrir la lecture en cours';

  @override
  String get miniMute => 'Muet';

  @override
  String get npTitle => 'Lecture en cours';

  @override
  String get npComments => 'Commentaires';

  @override
  String get npSimilar => 'Similaires';

  @override
  String npSimilarTo(String title) {
    return 'Similaires à $title';
  }

  @override
  String get npNoSimilar => 'Aucun titre similaire trouvé';

  @override
  String get npUpNext => 'À suivre';

  @override
  String get npQueueEmpty => 'Plus aucun titre dans la file d\'attente';

  @override
  String get npFromPrefix => 'Depuis ';

  @override
  String get npViewAlbum => 'Voir l\'album';

  @override
  String get npViewArtist => 'Voir l\'artiste';

  @override
  String get menuPlayNext => 'Lire ensuite';

  @override
  String get menuAddedNext => 'Sera lu ensuite';

  @override
  String get menuAddToQueue => 'Ajouter à la file';

  @override
  String get menuAddedToQueue => 'Ajouté à la file d\'attente';

  @override
  String get menuAddToPlaylist => 'Ajouter à une playlist';

  @override
  String get menuCreatePlaylist => 'Nouvelle playlist';

  @override
  String get menuPlaylistNamePlaceholder => 'Nom de la playlist';

  @override
  String get menuCreateAndAdd => 'Créer et ajouter';

  @override
  String get menuPlaySimilar => 'Lire des titres similaires';

  @override
  String get menuDislike => 'Je n\'aime pas';

  @override
  String get menuRemoveFromPlaylist => 'Retirer de la playlist';

  @override
  String get menuRenamePlaylist => 'Renommer la playlist';

  @override
  String get menuDeletePlaylist => 'Supprimer la playlist';

  @override
  String get shortcutGroupPlayback => 'Lecture';

  @override
  String get shortcutGroupMediaKeys => 'Touches multimédias';

  @override
  String get shortcutPlayPause => 'Lecture / Pause';

  @override
  String get shortcutSpaceKey => 'Espace';

  @override
  String get shortcutSeekForward => 'Avancer de 5 s';

  @override
  String get shortcutSeekBackward => 'Reculer de 5 s';

  @override
  String get shortcutVolumeUp => 'Augmenter le volume';

  @override
  String get shortcutVolumeDown => 'Baisser le volume';

  @override
  String get shortcutMute => 'Muet';

  @override
  String get shortcutRepeat => 'Mode de répétition';

  @override
  String get shortcutLikeCurrent => 'Aimer le titre en cours';

  @override
  String get shortcutDismissOverlay => 'Fermer la lecture / boîte de dialogue';

  @override
  String get shortcutBack => 'Précédent';

  @override
  String get shortcutForward => 'Suivant';

  @override
  String get shortcutSwitchTab => 'Changer d\'onglet latéral';

  @override
  String get shortcutMediaKeysLabel =>
      'Touches multimédias du clavier et écouteurs';

  @override
  String get menuBarSettings => 'Paramètres…';

  @override
  String get menuBarView => 'Présentation';

  @override
  String get menuBarWindow => 'Fenêtre';

  @override
  String get swatchLilac => 'Lilas';

  @override
  String get swatchSky => 'Ciel';

  @override
  String get swatchMint => 'Menthe';

  @override
  String get swatchSun => 'Soleil';

  @override
  String get swatchRose => 'Rose';

  @override
  String get swatchFlame => 'Flamme';

  @override
  String get settingsGeneral => 'Général';

  @override
  String get settingsShortcuts => 'Raccourcis';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsLyrics => 'Paroles';

  @override
  String get settingsPlayback => 'Lecture';

  @override
  String get settingsStorage => 'Stockage';

  @override
  String get settingsAccentColor => 'Couleur d\'accentuation';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLibraryDefaultPage => 'Page par défaut de la bibliothèque';

  @override
  String get langSystem => 'Suivre le système';

  @override
  String get settingsMiniLyric =>
      'Toujours afficher les paroles dans le mini-lecteur';

  @override
  String get settingsKeepRunning =>
      'Continuer en arrière-plan après la fermeture';

  @override
  String get settingsTrackChangeNotification =>
      'Notifier au changement de titre';

  @override
  String get trayShowWindow => 'Afficher la fenêtre';

  @override
  String get trayQuit => 'Quitter';

  @override
  String get settingsDynamicIsland => 'Île dynamique';

  @override
  String get settingsDynamicIslandHint =>
      'Affiche la lecture en cours autour de l\'encoche en haut de l\'écran ; survolez pour afficher les commandes';

  @override
  String get settingsDockArt =>
      'Afficher la pochette d\'album comme icône du Dock pendant la lecture';

  @override
  String aboutDownloadVersion(String version) {
    return 'Télécharger $version';
  }

  @override
  String get aboutChecking => 'Vérification…';

  @override
  String get aboutCheckUpdate => 'Vérifier les mises à jour';

  @override
  String get aboutAutoCheck => 'Vérifier automatiquement les mises à jour';

  @override
  String get aboutSourceAndFeedback => 'Code source et retours';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutLogs => 'Journaux';

  @override
  String get aboutLogsHint => 'À joindre pour signaler un problème';

  @override
  String get aboutOpenFolder => 'Ouvrir le dossier';

  @override
  String get aboutOpen => 'Ouvrir';

  @override
  String updaterNewVersion(String version) {
    return 'Nouvelle version $version disponible';
  }

  @override
  String get updaterUpToDate => 'Vous êtes à jour';

  @override
  String get updaterCheckFailed => 'Échec de la vérification des mises à jour';

  @override
  String storageCleared(String size) {
    return '$size de cache effacés';
  }

  @override
  String storageLimit(String size) {
    return '/ limite $size';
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
    return 'Images $size';
  }

  @override
  String get storageClearing => 'Suppression…';

  @override
  String get storageClearCache => 'Vider le cache';

  @override
  String get storageCacheLimit => 'Limite du cache';

  @override
  String get storageUnlimited => 'Illimité';

  @override
  String get storageCategoryImages => 'Cache d’images';

  @override
  String get storageCategoryAudio => 'Cache audio';

  @override
  String get storageCategoryApi => 'Cache API';

  @override
  String get storageCategoryCoverColors => 'Cache des couleurs de pochette';

  @override
  String get storageCacheFolder => 'Dossier du cache';

  @override
  String get storageChangeFolder => 'Modifier';

  @override
  String get storageFolderChanged => 'Dossier du cache mis à jour';

  @override
  String get sourceMusicSource => 'Source musicale';

  @override
  String get sourceLocal => 'Musique locale';

  @override
  String get sourceLocalDesc =>
      'Lire les fichiers audio stockés sur votre ordinateur';

  @override
  String get sourceBuiltIn => 'Intégré';

  @override
  String get sourceInUse => 'Actif';

  @override
  String get sourceScanning => 'Analyse…';

  @override
  String get sourceNoFolders => 'Aucun dossier ajouté';

  @override
  String sourceFolderAlbums(int folders, int albums) {
    return '$folders dossiers, $albums albums';
  }

  @override
  String get sourceAddFolderEllipsis => 'Ajouter un dossier musical…';

  @override
  String get sourceAddFolder => 'Ajouter un dossier';

  @override
  String get sourceAddMusicFolder => 'Ajouter un dossier musical';

  @override
  String get sourceRescan => 'Réanalyser';

  @override
  String get sourceMusicFolders => 'Dossiers musicaux';

  @override
  String get sourceNoFoldersAdded => 'Aucun dossier musical ajouté';

  @override
  String get sourceOpenInFileManager =>
      'Ouvrir dans le gestionnaire de fichiers';

  @override
  String get sourceStopScanningFolder => 'Ne plus analyser ce dossier';

  @override
  String sourceSwitchedTo(String name) {
    return 'Basculé sur « $name »';
  }

  @override
  String get sourceFolderAlreadyScanned =>
      'Ce dossier est déjà inclus dans l\'analyse';

  @override
  String get sourceNoMusicFound => 'Aucune musique trouvée';

  @override
  String sourceScanningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString titres',
      one: '1 titre',
    );
    return 'Analyse… $_temp0';
  }

  @override
  String sourceFoldersUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dossiers illisibles ont été ignorés',
      one: '1 dossier illisible a été ignoré',
    );
    return '$_temp0';
  }

  @override
  String get sourceFolderUnreadable => 'Illisible, ignoré';

  @override
  String get sourceCancelScan => 'Annuler l\'analyse';

  @override
  String get sourceNotFound => 'Source musicale introuvable';

  @override
  String pluginSignedInAs(String name) {
    return 'Connecté en tant que $name';
  }

  @override
  String get tabSongs => 'Titres';

  @override
  String get tabAlbums => 'Albums';

  @override
  String get tabPlaylists => 'Playlists';

  @override
  String get tabArtists => 'Artistes';

  @override
  String get tabArtistSearch => 'Artistes';

  @override
  String get sortTitleAZ => 'Titre A-Z';

  @override
  String get sortTitleZA => 'Titre Z-A';

  @override
  String get sortReleaseDate => 'Date de sortie';

  @override
  String get sortDefault => 'Par défaut';

  @override
  String get sortAddedTime => 'Date d\'ajout';

  @override
  String get sortArtistAZ => 'Artiste A-Z';

  @override
  String get sortArtistZA => 'Artiste Z-A';

  @override
  String get sortAlbumAZ => 'Album A-Z';

  @override
  String get sortAlbumZA => 'Album Z-A';

  @override
  String get libraryEmptyTitle => 'Votre bibliothèque est vide';

  @override
  String get libraryAddSource => 'Ajouter une source';

  @override
  String get libraryNoAlbums => 'Aucun album';

  @override
  String get libraryNoSongs => 'Aucun titre';

  @override
  String get libraryNoPlaylists => 'Aucune playlist';

  @override
  String get libraryNoArtists => 'Aucun artiste';

  @override
  String get libraryEarlier => 'Plus ancien';

  @override
  String get libraryCreatedByMe => 'Créées par moi';

  @override
  String get libraryCollected => 'Enregistrées';

  @override
  String countTracks(int count) {
    return '$count titres';
  }

  @override
  String countSongs(int count) {
    return '$count titres';
  }

  @override
  String countAlbums(int count) {
    return '$count albums';
  }

  @override
  String countPlays(String count) {
    return '$count écoutes';
  }

  @override
  String countComments(String count) {
    return '$count commentaires';
  }

  @override
  String durationHours(int count) {
    return '$count h';
  }

  @override
  String durationMinutes(int count) {
    return '$count min';
  }

  @override
  String albumTracksDuration(int tracks, int minutes) {
    return '$tracks titres · $minutes min';
  }

  @override
  String get albumNotFound => 'Album introuvable';

  @override
  String get albumKindAlbum => 'Album';

  @override
  String get albumKindSingle => 'Single';

  @override
  String get albumKindCompilation => 'Compilation';

  @override
  String get albumTracksTitle => 'Titres';

  @override
  String albumReleasedIn(int year) {
    return 'Sorti en $year';
  }

  @override
  String albumReleasedOn(String date) {
    return 'Sorti le $date';
  }

  @override
  String artistFollowed(String name) {
    return 'Vous suivez $name';
  }

  @override
  String get artistUnfollowed => 'Vous ne suivez plus cet artiste';

  @override
  String get artistFollowFailed => 'Impossible de suivre, réessayez plus tard';

  @override
  String get artistUnfollowFailed =>
      'Impossible de ne plus suivre, réessayez plus tard';

  @override
  String get artistSimilar => 'Artistes similaires';

  @override
  String artistHotTracksOf(String name) {
    return 'Titres populaires de $name';
  }

  @override
  String get artistLatestRelease => 'Dernière sortie';

  @override
  String get artistHotTracks => 'Titres populaires';

  @override
  String get artistSinglesAndEps => 'Singles & EP';

  @override
  String get playlistSearchPlaceholder => 'Rechercher dans la playlist';

  @override
  String playlistDeleteConfirmTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get playlistDeleteConfirmMessage =>
      'Cette playlist sera définitivement supprimée.';

  @override
  String get playlistColTitle => 'Titre';

  @override
  String get playlistColAlbum => 'Album';

  @override
  String get playlistColAdded => 'Date d\'ajout';

  @override
  String get playlistEmpty => 'Aucun titre dans cette playlist';

  @override
  String playlistNoMatch(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String playlistTagCount(String tag, int count) {
    return '« $tag » contient $count titres';
  }

  @override
  String get searchPlaceholder =>
      'Rechercher titres, albums, artistes et playlists';

  @override
  String get searchSuggestions => 'Suggestions de recherche';

  @override
  String get searchUnsupported =>
      'Ce plugin ne prend pas en charge la recherche.';

  @override
  String get searchRecent => 'Recherches récentes';

  @override
  String get searchRecentResults => 'Résultats récents';

  @override
  String get searchHot => 'Tendances';

  @override
  String get searchRemoveHistory => 'Supprimer de l\'historique';

  @override
  String get searchNoSongs => 'Aucun titre trouvé';

  @override
  String get searchNoAlbums => 'Aucun album trouvé';

  @override
  String get searchNoArtists => 'Aucun artiste trouvé';

  @override
  String get searchNoPlaylists => 'Aucune playlist trouvée';

  @override
  String searchNoResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String searchViewAllSongs(int count) {
    return 'Voir les $count titres';
  }

  @override
  String searchViewAllAlbums(int count) {
    return 'Voir les $count albums';
  }

  @override
  String searchAllCount(int count) {
    return 'Tout ($count)';
  }

  @override
  String searchQueueName(String query) {
    return 'Recherche « $query »';
  }

  @override
  String get commentSortHot => 'Populaires';

  @override
  String get commentSortLatest => 'Récents';

  @override
  String get commentWrite => 'Écrire un commentaire';

  @override
  String get commentEmpty => 'Aucun commentaire';

  @override
  String get commentLoadFailed => 'Échec du chargement des commentaires';

  @override
  String get commentLikeFailed => 'Impossible d\'aimer';

  @override
  String get commentAnonymous => 'Anonyme';

  @override
  String get commentReply => 'Répondre';

  @override
  String get commentPosted => 'Commentaire publié';

  @override
  String get commentReplyPosted => 'Réponse publiée';

  @override
  String get commentPostFailed => 'Échec de la publication';

  @override
  String get commentWriteTo => 'Commenter';

  @override
  String get commentPosting => 'Publication…';

  @override
  String get commentPost => 'Publier';

  @override
  String get commentPlaceholder => 'Écrire un commentaire…';

  @override
  String commentReplyPlaceholder(String name) {
    return 'Répondre à $name…';
  }

  @override
  String get profileLocalUnsupported =>
      'La musique locale n\'a pas de page de profil.';

  @override
  String profileSourceUnsupported(String name) {
    return '« $name » n\'a pas de page de profil.';
  }

  @override
  String profileSignInHint(String name) {
    return 'Connectez-vous à « $name » pour voir votre profil.';
  }

  @override
  String get profileTopArtists => 'Artistes les plus écoutés';

  @override
  String get profileMostPlayed => 'Les plus écoutés';

  @override
  String get profileMyPlaylists => 'Mes playlists';

  @override
  String signOutConfirmTitle(String name) {
    return 'Se déconnecter de « $name » ?';
  }

  @override
  String get signOutConfirmMessage =>
      'Votre bibliothèque, vos playlists et recommandations de cette source seront masquées\njusqu\'à votre prochaine connexion.';

  @override
  String signInDialogTitle(String name) {
    return 'Connexion à $name';
  }

  @override
  String get signInQrFailed => 'Échec de la génération du QR code';

  @override
  String get remoteNeedSignIn => 'Connexion requise';

  @override
  String remoteErrorKind(String kind) {
    return 'Erreur ($kind)';
  }

  @override
  String remotePluginMissing(String id) {
    return 'Le plugin $id n\'est pas chargé. Vous pouvez le recharger dans les paramètres.';
  }

  @override
  String get remoteSwitchToLocalHint =>
      'Vous pouvez revenir à la musique locale dans les paramètres';

  @override
  String get remoteNoDiscover =>
      'Ce plugin n\'a pas de page Explorer. Essayez la recherche.';

  @override
  String get remoteNoHome =>
      'Ce plugin n\'a pas de page d\'accueil. Essayez la recherche.';

  @override
  String get remoteNoContent => 'Rien ici pour le moment.';

  @override
  String get remotePlayAlbumFailed =>
      'Impossible de lire cet album, réessayez plus tard';

  @override
  String get greetingLateNight => 'Bonne nuit';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingNoon => 'Bon appétit';

  @override
  String get greetingAfternoon => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get localRecentlyAdded => 'Récemment ajoutés';

  @override
  String get localArtistNotFound => 'Artiste introuvable';

  @override
  String get localFileMovedOrDeleted => 'Le fichier a été déplacé ou supprimé';

  @override
  String get timeJustNow => 'À l\'instant';

  @override
  String timeMinutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String timeDaysAgo(int count) {
    return 'il y a $count j';
  }

  @override
  String get timeToday => 'Aujourd\'hui';

  @override
  String get timeYesterday => 'Hier';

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
    return 'Connecté : $name';
  }

  @override
  String get toastNotSignedIn => 'Non connecté';

  @override
  String get toastSignOutFailed => 'Échec de la déconnexion';

  @override
  String get toastPlayAlbumFailed => 'Impossible de lire cet album';

  @override
  String get toastPlayPlaylistFailed => 'Impossible de lire cette playlist';

  @override
  String toastPlaybackError(String error) {
    return 'Erreur de lecture : $error';
  }

  @override
  String toastCannotPlayTrack(String title) {
    return 'Impossible de lire « $title »';
  }

  @override
  String toastStationEmpty(String name) {
    return 'Aucun titre dans $name';
  }

  @override
  String toastStationOpenFailed(String name) {
    return 'Impossible d\'ouvrir $name';
  }

  @override
  String toastAddedToPlaylist(String name) {
    return 'Ajouté à « $name »';
  }

  @override
  String toastAddToPlaylistFailed(String name) {
    return 'Impossible d\'ajouter à « $name »';
  }

  @override
  String toastPlaylistCreated(String name) {
    return 'Playlist « $name » créée';
  }

  @override
  String get toastCreatePlaylistFailed => 'Impossible de créer la playlist';

  @override
  String get toastRemovedFromPlaylist => 'Retiré de la playlist';

  @override
  String get toastRemoveFromPlaylistFailed =>
      'Impossible de retirer de la playlist';

  @override
  String toastPlaylistRenamed(String name) {
    return 'Renommée en « $name »';
  }

  @override
  String get toastRenamePlaylistFailed => 'Impossible de renommer la playlist';

  @override
  String toastPlaylistDeleted(String name) {
    return '« $name » supprimée';
  }

  @override
  String get toastDeletePlaylistFailed => 'Impossible de supprimer la playlist';

  @override
  String get toastMovePlaylistTrackFailed =>
      'Impossible de réorganiser les titres';

  @override
  String get toastNoSimilarFound => 'Aucun titre similaire trouvé';

  @override
  String toastSimilarQueueName(String title) {
    return 'Similaires à « $title »';
  }

  @override
  String get toastFindSimilarFailed =>
      'Impossible de trouver des titres similaires';

  @override
  String toastActionFailed(String title) {
    return 'Échec de « $title »';
  }

  @override
  String get toastDisliked => 'Nous recommanderons moins de titres similaires';

  @override
  String toastDislikeFailed(String name) {
    return 'Impossible d\'informer $name';
  }

  @override
  String get toastLikeFailed => 'Impossible d\'aimer ce titre';

  @override
  String get toastUnlikeFailed => 'Impossible de retirer le j\'aime';

  @override
  String get toastSaveAlbumFailed => 'Impossible d\'enregistrer cet album';

  @override
  String get toastUnsaveAlbumFailed => 'Impossible de retirer cet album';

  @override
  String toastAlbumSaved(String title) {
    return '« $title » enregistré';
  }

  @override
  String get toastAlbumUnsaved => 'Retiré de la bibliothèque';

  @override
  String get toastSavePlaylistFailed =>
      'Impossible d\'enregistrer cette playlist';

  @override
  String get toastUnsavePlaylistFailed =>
      'Impossible de retirer cette playlist';

  @override
  String toastPlaylistSaved(String title) {
    return '« $title » enregistrée';
  }

  @override
  String get toastPlaylistUnsaved => 'Retirée de la bibliothèque';

  @override
  String sourceErrUnsupported(String name, String op) {
    return '$name ne prend pas en charge $op';
  }

  @override
  String sourceErrNotFound(String source) {
    return 'Source introuvable : $source';
  }

  @override
  String get settingsReplayGain => 'Égalisation du volume';

  @override
  String get settingsReplayGainHint => 'Lire tous les titres au même niveau';

  @override
  String get gainModeOff => 'Désactivée';

  @override
  String get gainModeTrack => 'Par titre';

  @override
  String get gainModeAlbum => 'Par album';

  @override
  String get gainModeSmart => 'Intelligente';

  @override
  String get gainModeOffInfo => 'Les titres sont lus à leur volume d’origine.';

  @override
  String get gainModeTrackInfo =>
      'Chaque titre est ajusté à un niveau similaire. Idéal en lecture aléatoire ou pour les playlists mêlant plusieurs albums.';

  @override
  String get gainModeAlbumInfo =>
      'Tout l’album est ajusté d’un bloc, les écarts de volume entre ses titres sont conservés. Idéal pour écouter un album en entier.';

  @override
  String get gainModeSmartInfo =>
      'Utilise « Par album » quand un album est lu dans l’ordre, sinon « Par titre » (aléatoire, playlists, radio).';

  @override
  String get gainModeNote =>
      'Nécessite des balises ReplayGain dans le fichier ou des données de volume fournies par le plugin. Sinon, le titre n’est pas ajusté.';

  @override
  String get settingsEqualizer => 'Égaliseur';

  @override
  String get eqPresetFlat => 'Neutre';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetVocal => 'Voix';

  @override
  String get eqPresetBassBoost => 'Basses+';

  @override
  String get eqPresetTrebleBoost => 'Aigus+';

  @override
  String get eqPresetClassical => 'Classique';

  @override
  String get eqPresetJazz => 'Jazz';

  @override
  String get eqPresetElectronic => 'Électro';

  @override
  String get eqPresetCustom => 'Perso';

  @override
  String get sleepTimer => 'Minuteur de veille';

  @override
  String sleepMinutes(int n) {
    return '$n min';
  }

  @override
  String get sleepCustom => 'Personnalisé…';

  @override
  String get sleepAfterTrack => 'Fin de ce titre';

  @override
  String get sleepOff => 'Désactiver le minuteur';

  @override
  String sleepLeft(String time) {
    return 'Reste $time';
  }

  @override
  String get sleepCustomTitle => 'Arrêter la lecture dans';

  @override
  String get sleepCustomPlaceholder => 'Minutes';

  @override
  String get sleepCustomAction => 'Démarrer';

  @override
  String toastSleepIn(int n) {
    return 'La lecture s’arrêtera dans $n min';
  }

  @override
  String get toastSleepAfterTrack => 'La lecture s’arrêtera après ce titre';

  @override
  String get toastSleepOff => 'Minuteur de veille désactivé';

  @override
  String get shortcutEnableGlobal => 'Activer les raccourcis globaux';

  @override
  String get shortcutResetDefaults => 'Réinitialiser';

  @override
  String get shortcutColumnAction => 'Action';

  @override
  String get shortcutScopeApp => 'Dans l’app';

  @override
  String get shortcutScopeGlobal => 'Global';

  @override
  String get shortcutUnset => 'Non défini';

  @override
  String get shortcutOpenSearch => 'Ouvrir la recherche';

  @override
  String get shortcutModifiers => 'Modificateurs';

  @override
  String get shortcutMainKey => 'Touche';

  @override
  String get shortcutMoreKeys => 'Plus de touches';

  @override
  String get shortcutCommonKeys => 'Touches courantes';

  @override
  String get shortcutClear => 'Effacer';

  @override
  String get shortcutReplace => 'Remplacer';

  @override
  String shortcutConflictUsedBy(String action) {
    return 'Utilisé par « $action »';
  }
}
