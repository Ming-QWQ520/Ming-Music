// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navHome => 'Inicio';

  @override
  String get navDiscover => 'Explorar';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navSearchPage => 'Búsqueda';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get actionPlay => 'Reproducir';

  @override
  String get actionPause => 'Pausar';

  @override
  String get actionPlayAll => 'Reproducir todo';

  @override
  String get actionShuffle => 'Aleatorio';

  @override
  String get actionNext => 'Siguiente';

  @override
  String get actionPrev => 'Anterior';

  @override
  String get actionLike => 'Me gusta';

  @override
  String get actionUnlike => 'Quitar me gusta';

  @override
  String get actionSaveAlbum => 'Guardar álbum';

  @override
  String get actionSavePlaylist => 'Guardar playlist';

  @override
  String get actionUnsave => 'Quitar de la biblioteca';

  @override
  String get actionFollow => 'Seguir';

  @override
  String get actionFollowing => 'Siguiendo';

  @override
  String get actionUnfollow => 'Dejar de seguir';

  @override
  String get actionMore => 'Más';

  @override
  String get actionBack => 'Atrás';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get windowMinimize => 'Minimizar';

  @override
  String get windowMaximize => 'Maximizar';

  @override
  String get windowRestore => 'Restaurar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionConfirm => 'Aceptar';

  @override
  String get actionClear => 'Limpiar';

  @override
  String get actionClearShort => 'Limpiar';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get actionOpen => 'Abrir';

  @override
  String get actionReset => 'Restablecer';

  @override
  String get actionAdd => 'Añadir';

  @override
  String get actionSelect => 'Seleccionar';

  @override
  String get actionAll => 'Todo';

  @override
  String get actionCollapse => 'Contraer';

  @override
  String get actionExpandAllCategories => 'Todas las categorías';

  @override
  String get actionPrevPage => 'Página anterior';

  @override
  String get actionNextPage => 'Página siguiente';

  @override
  String get actionViewFullText => 'Leer más';

  @override
  String get actionSignIn => 'Iniciar sesión';

  @override
  String get actionSignOut => 'Cerrar sesión';

  @override
  String get actionManageSources => 'Gestionar fuentes';

  @override
  String get actionGoSearch => 'Ir a buscar';

  @override
  String get actionLoadMore => 'Cargar más';

  @override
  String get stateLoading => 'Cargando…';

  @override
  String get stateLoadingShort => 'Cargando…';

  @override
  String get stateLoadFailed => 'Error al cargar';

  @override
  String get stateCouldNotLoad => 'No se pudo cargar';

  @override
  String get stateSigningIn => 'Iniciando sesión…';

  @override
  String get stateSignedIn => 'Sesión iniciada';

  @override
  String get stateNotSignedIn => 'Sin iniciar sesión';

  @override
  String get stateCopied => 'Copiado';

  @override
  String get miniShuffleOn => 'Aleatorio: activado';

  @override
  String get miniRepeatOn => 'Repetir todo';

  @override
  String get miniRepeatOne => 'Repetir una';

  @override
  String get miniRepeatOff => 'No repetir';

  @override
  String get miniQueue => 'Cola de reproducción';

  @override
  String get miniOpenNowPlaying => 'Abrir reproducción actual';

  @override
  String get miniMute => 'Silenciar';

  @override
  String get npTitle => 'Reproduciendo';

  @override
  String get npComments => 'Comentarios';

  @override
  String get npSimilar => 'Similares';

  @override
  String npSimilarTo(String title) {
    return 'Similares a $title';
  }

  @override
  String get npNoSimilar => 'No se encontraron canciones similares';

  @override
  String get npUpNext => 'A continuación';

  @override
  String get npQueueEmpty => 'No hay más canciones en la cola';

  @override
  String get npFromPrefix => 'De ';

  @override
  String get npViewAlbum => 'Ver álbum';

  @override
  String get npViewArtist => 'Ver artista';

  @override
  String get menuPlayNext => 'Reproducir a continuación';

  @override
  String get menuAddedNext => 'Se reproducirá a continuación';

  @override
  String get menuAddToQueue => 'Añadir a la cola';

  @override
  String get menuAddedToQueue => 'Añadido a la cola';

  @override
  String get menuAddToPlaylist => 'Añadir a playlist';

  @override
  String get menuCreatePlaylist => 'Nueva playlist';

  @override
  String get menuPlaylistNamePlaceholder => 'Nombre de la playlist';

  @override
  String get menuCreateAndAdd => 'Crear y añadir';

  @override
  String get menuPlaySimilar => 'Reproducir canciones similares';

  @override
  String get menuDislike => 'No me gusta';

  @override
  String get menuRemoveFromPlaylist => 'Quitar de la playlist';

  @override
  String get menuRenamePlaylist => 'Renombrar playlist';

  @override
  String get menuDeletePlaylist => 'Eliminar playlist';

  @override
  String get shortcutGroupPlayback => 'Reproducción';

  @override
  String get shortcutGroupMediaKeys => 'Teclas multimedia';

  @override
  String get shortcutPlayPause => 'Reproducir / Pausar';

  @override
  String get shortcutSpaceKey => 'Espacio';

  @override
  String get shortcutSeekForward => 'Avanzar 5 s';

  @override
  String get shortcutSeekBackward => 'Retroceder 5 s';

  @override
  String get shortcutVolumeUp => 'Subir volumen';

  @override
  String get shortcutVolumeDown => 'Bajar volumen';

  @override
  String get shortcutMute => 'Silenciar';

  @override
  String get shortcutRepeat => 'Modo de repetición';

  @override
  String get shortcutLikeCurrent => 'Me gusta a la canción actual';

  @override
  String get shortcutDismissOverlay => 'Cerrar reproducción / diálogo';

  @override
  String get shortcutBack => 'Atrás';

  @override
  String get shortcutForward => 'Adelante';

  @override
  String get shortcutSwitchTab => 'Cambiar pestaña lateral';

  @override
  String get shortcutMediaKeysLabel =>
      'Teclas multimedia del teclado y auriculares';

  @override
  String get menuBarSettings => 'Ajustes…';

  @override
  String get menuBarView => 'Visualización';

  @override
  String get menuBarWindow => 'Ventana';

  @override
  String get swatchLilac => 'Lila';

  @override
  String get swatchSky => 'Cielo';

  @override
  String get swatchMint => 'Menta';

  @override
  String get swatchSun => 'Sol';

  @override
  String get swatchRose => 'Rosa';

  @override
  String get swatchFlame => 'Llama';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsShortcuts => 'Atajos';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsLyrics => 'Letras';

  @override
  String get settingsPlayback => 'Reproducción';

  @override
  String get settingsStorage => 'Almacenamiento';

  @override
  String get settingsAccentColor => 'Color de acento';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLibraryDefaultPage => 'Página inicial de biblioteca';

  @override
  String get langSystem => 'Seguir al sistema';

  @override
  String get settingsMiniLyric =>
      'Mostrar siempre la letra en el minirreproductor';

  @override
  String get settingsKeepRunning =>
      'Seguir en segundo plano al cerrar la ventana';

  @override
  String get settingsTrackChangeNotification =>
      'Notificar al cambiar de canción';

  @override
  String get trayShowWindow => 'Mostrar ventana';

  @override
  String get trayQuit => 'Salir';

  @override
  String get settingsDynamicIsland => 'Isla dinámica';

  @override
  String get settingsDynamicIslandHint =>
      'Muestra lo que suena junto al notch en la parte superior de la pantalla; pasa el ratón para ver los controles';

  @override
  String get settingsDockArt =>
      'Usar la carátula del álbum como icono del Dock durante la reproducción';

  @override
  String aboutDownloadVersion(String version) {
    return 'Descargar $version';
  }

  @override
  String get aboutChecking => 'Comprobando…';

  @override
  String get aboutCheckUpdate => 'Buscar actualizaciones';

  @override
  String get aboutAutoCheck => 'Buscar actualizaciones automáticamente';

  @override
  String get aboutSourceAndFeedback => 'Código fuente y comentarios';

  @override
  String aboutVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get aboutLogs => 'Registros';

  @override
  String get aboutLogsHint => 'Adjúntalos al informar un problema';

  @override
  String get aboutOpenFolder => 'Abrir carpeta';

  @override
  String get aboutOpen => 'Abrir';

  @override
  String updaterNewVersion(String version) {
    return 'Nueva versión $version disponible';
  }

  @override
  String get updaterUpToDate => 'Tienes la última versión';

  @override
  String get updaterCheckFailed => 'Error al buscar actualizaciones';

  @override
  String storageCleared(String size) {
    return 'Se borraron $size de caché';
  }

  @override
  String storageLimit(String size) {
    return '/ límite $size';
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
    return 'Imágenes $size';
  }

  @override
  String get storageClearing => 'Borrando…';

  @override
  String get storageClearCache => 'Borrar caché';

  @override
  String get storageCacheLimit => 'Límite de caché';

  @override
  String get storageUnlimited => 'Sin límite';

  @override
  String get storageCategoryImages => 'Caché de imágenes';

  @override
  String get storageCategoryAudio => 'Caché de audio';

  @override
  String get storageCategoryApi => 'Caché de API';

  @override
  String get storageCategoryCoverColors => 'Caché de colores de portada';

  @override
  String get storageCacheFolder => 'Carpeta de caché';

  @override
  String get storageChangeFolder => 'Cambiar';

  @override
  String get storageFolderChanged => 'Carpeta de caché actualizada';

  @override
  String get sourceMusicSource => 'Fuente de música';

  @override
  String get sourceLocal => 'Música local';

  @override
  String get sourceLocalDesc => 'Reproduce archivos de audio de tu ordenador';

  @override
  String get sourceBuiltIn => 'Integrado';

  @override
  String get sourceInUse => 'En uso';

  @override
  String get sourceScanning => 'Escaneando…';

  @override
  String get sourceNoFolders => 'Sin carpetas añadidas';

  @override
  String sourceFolderAlbums(int folders, int albums) {
    return '$folders carpetas, $albums álbumes';
  }

  @override
  String get sourceAddFolderEllipsis => 'Añadir carpeta de música…';

  @override
  String get sourceAddFolder => 'Añadir carpeta';

  @override
  String get sourceAddMusicFolder => 'Añadir carpeta de música';

  @override
  String get sourceRescan => 'Reescanear';

  @override
  String get sourceMusicFolders => 'Carpetas de música';

  @override
  String get sourceNoFoldersAdded => 'Aún no se han añadido carpetas de música';

  @override
  String get sourceOpenInFileManager => 'Abrir en el gestor de archivos';

  @override
  String get sourceStopScanningFolder => 'Dejar de escanear esta carpeta';

  @override
  String sourceSwitchedTo(String name) {
    return 'Cambiado a «$name»';
  }

  @override
  String get sourceFolderAlreadyScanned =>
      'Esta carpeta ya está incluida en el escaneo';

  @override
  String get sourceNoMusicFound => 'No se encontró música';

  @override
  String sourceScanningCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString canciones',
      one: '1 canción',
    );
    return 'Escaneando… $_temp0';
  }

  @override
  String sourceFoldersUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer $countString carpetas y se omitieron',
      one: 'No se pudo leer 1 carpeta y se omitió',
    );
    return '$_temp0';
  }

  @override
  String get sourceFolderUnreadable => 'No se pudo leer, omitida';

  @override
  String get sourceCancelScan => 'Cancelar escaneo';

  @override
  String get sourceNotFound => 'Fuente de música no encontrada';

  @override
  String pluginSignedInAs(String name) {
    return 'Conectado como $name';
  }

  @override
  String get tabSongs => 'Canciones';

  @override
  String get tabAlbums => 'Álbumes';

  @override
  String get tabPlaylists => 'Playlists';

  @override
  String get tabArtists => 'Artistas';

  @override
  String get tabArtistSearch => 'Artistas';

  @override
  String get sortTitleAZ => 'Título A-Z';

  @override
  String get sortTitleZA => 'Título Z-A';

  @override
  String get sortReleaseDate => 'Fecha de lanzamiento';

  @override
  String get sortDefault => 'Predeterminado';

  @override
  String get sortAddedTime => 'Fecha añadida';

  @override
  String get sortArtistAZ => 'Artista A-Z';

  @override
  String get sortArtistZA => 'Artista Z-A';

  @override
  String get sortAlbumAZ => 'Álbum A-Z';

  @override
  String get sortAlbumZA => 'Álbum Z-A';

  @override
  String get libraryEmptyTitle => 'Tu biblioteca está vacía';

  @override
  String get libraryAddSource => 'Añadir fuente';

  @override
  String get libraryNoAlbums => 'Aún no hay álbumes';

  @override
  String get libraryNoSongs => 'Aún no hay canciones';

  @override
  String get libraryNoPlaylists => 'Aún no hay playlists';

  @override
  String get libraryNoArtists => 'Aún no hay artistas';

  @override
  String get libraryEarlier => 'Anteriores';

  @override
  String get libraryCreatedByMe => 'Creadas por mí';

  @override
  String get libraryCollected => 'Guardadas';

  @override
  String countTracks(int count) {
    return '$count canciones';
  }

  @override
  String countSongs(int count) {
    return '$count canciones';
  }

  @override
  String countAlbums(int count) {
    return '$count álbumes';
  }

  @override
  String countPlays(String count) {
    return '$count reproducciones';
  }

  @override
  String countComments(String count) {
    return '$count comentarios';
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
    return '$tracks canciones · $minutes min';
  }

  @override
  String get albumNotFound => 'Álbum no encontrado';

  @override
  String get albumKindAlbum => 'Álbum';

  @override
  String get albumKindSingle => 'Sencillo';

  @override
  String get albumKindCompilation => 'Recopilatorio';

  @override
  String get albumTracksTitle => 'Canciones';

  @override
  String albumReleasedIn(int year) {
    return 'Publicado en $year';
  }

  @override
  String albumReleasedOn(String date) {
    return 'Publicado el $date';
  }

  @override
  String artistFollowed(String name) {
    return 'Siguiendo a $name';
  }

  @override
  String get artistUnfollowed => 'Dejaste de seguir';

  @override
  String get artistFollowFailed => 'No se pudo seguir, inténtalo más tarde';

  @override
  String get artistUnfollowFailed =>
      'No se pudo dejar de seguir, inténtalo más tarde';

  @override
  String get artistSimilar => 'Artistas similares';

  @override
  String artistHotTracksOf(String name) {
    return 'Populares de $name';
  }

  @override
  String get artistLatestRelease => 'Último lanzamiento';

  @override
  String get artistHotTracks => 'Populares';

  @override
  String get artistSinglesAndEps => 'Sencillos y EP';

  @override
  String get playlistSearchPlaceholder => 'Buscar en la playlist';

  @override
  String playlistDeleteConfirmTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get playlistDeleteConfirmMessage =>
      'Esta playlist se eliminará permanentemente.';

  @override
  String get playlistColTitle => 'Título';

  @override
  String get playlistColAlbum => 'Álbum';

  @override
  String get playlistColAdded => 'Fecha añadida';

  @override
  String get playlistEmpty => 'No hay canciones en esta playlist';

  @override
  String playlistNoMatch(String query) {
    return 'Sin resultados para «$query»';
  }

  @override
  String playlistTagCount(String tag, int count) {
    return '«$tag» tiene $count canciones';
  }

  @override
  String get searchPlaceholder =>
      'Buscar canciones, álbumes, artistas y playlists';

  @override
  String get searchSuggestions => 'Sugerencias de búsqueda';

  @override
  String get searchUnsupported => 'Este plugin no admite búsqueda.';

  @override
  String get searchRecent => 'Búsquedas recientes';

  @override
  String get searchRecentResults => 'Resultados recientes';

  @override
  String get searchHot => 'Tendencias';

  @override
  String get searchRemoveHistory => 'Eliminar del historial';

  @override
  String get searchNoSongs => 'No se encontraron canciones';

  @override
  String get searchNoAlbums => 'No se encontraron álbumes';

  @override
  String get searchNoArtists => 'No se encontraron artistas';

  @override
  String get searchNoPlaylists => 'No se encontraron listas de reproducción';

  @override
  String searchNoResults(String query) {
    return 'Sin resultados para «$query»';
  }

  @override
  String searchViewAllSongs(int count) {
    return 'Ver las $count canciones';
  }

  @override
  String searchViewAllAlbums(int count) {
    return 'Ver los $count álbumes';
  }

  @override
  String searchAllCount(int count) {
    return 'Todo ($count)';
  }

  @override
  String searchQueueName(String query) {
    return 'Buscar «$query»';
  }

  @override
  String get commentSortHot => 'Destacados';

  @override
  String get commentSortLatest => 'Recientes';

  @override
  String get commentWrite => 'Escribir comentario';

  @override
  String get commentEmpty => 'Aún no hay comentarios';

  @override
  String get commentLoadFailed => 'Error al cargar comentarios';

  @override
  String get commentLikeFailed => 'Error al dar me gusta';

  @override
  String get commentAnonymous => 'Anónimo';

  @override
  String get commentReply => 'Responder';

  @override
  String get commentPosted => 'Comentario publicado';

  @override
  String get commentReplyPosted => 'Respuesta publicada';

  @override
  String get commentPostFailed => 'Error al publicar';

  @override
  String get commentWriteTo => 'Comentar en';

  @override
  String get commentPosting => 'Publicando…';

  @override
  String get commentPost => 'Publicar';

  @override
  String get commentPlaceholder => 'Escribe un comentario…';

  @override
  String commentReplyPlaceholder(String name) {
    return 'Responder a $name…';
  }

  @override
  String get profileLocalUnsupported =>
      'La música local no tiene página de perfil.';

  @override
  String profileSourceUnsupported(String name) {
    return '«$name» no tiene página de perfil.';
  }

  @override
  String profileSignInHint(String name) {
    return 'Inicia sesión en «$name» para ver tu perfil.';
  }

  @override
  String get profileTopArtists => 'Artistas más escuchados';

  @override
  String get profileMostPlayed => 'Más escuchadas';

  @override
  String get profileMyPlaylists => 'Mis playlists';

  @override
  String signOutConfirmTitle(String name) {
    return '¿Cerrar sesión en «$name»?';
  }

  @override
  String get signOutConfirmMessage =>
      'Tu biblioteca, playlists y recomendaciones de esta fuente se ocultarán\nhasta que vuelvas a iniciar sesión.';

  @override
  String signInDialogTitle(String name) {
    return 'Iniciar sesión en $name';
  }

  @override
  String get signInQrFailed => 'Error al generar el código QR';

  @override
  String get remoteNeedSignIn => 'Inicio de sesión requerido';

  @override
  String remoteErrorKind(String kind) {
    return 'Error ($kind)';
  }

  @override
  String remotePluginMissing(String id) {
    return 'El plugin $id no está cargado. Puedes recargarlo en Ajustes.';
  }

  @override
  String get remoteSwitchToLocalHint =>
      'Puedes volver a Música local en Ajustes';

  @override
  String get remoteNoDiscover =>
      'Este plugin no tiene página Explorar. Prueba la búsqueda.';

  @override
  String get remoteNoHome =>
      'Este plugin no tiene página de inicio. Prueba la búsqueda.';

  @override
  String get remoteNoContent => 'Nada por aquí todavía.';

  @override
  String get remotePlayAlbumFailed =>
      'No se pudo reproducir este álbum, inténtalo más tarde';

  @override
  String get greetingLateNight => 'Buenas noches';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingNoon => 'Buenas tardes';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get localRecentlyAdded => 'Añadidos recientemente';

  @override
  String get localArtistNotFound => 'Artista no encontrado';

  @override
  String get localFileMovedOrDeleted => 'El archivo se movió o eliminó';

  @override
  String get timeJustNow => 'Ahora mismo';

  @override
  String timeMinutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String timeHoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String timeDaysAgo(int count) {
    return 'hace $count d';
  }

  @override
  String get timeToday => 'Hoy';

  @override
  String get timeYesterday => 'Ayer';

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
    return 'Sesión iniciada: $name';
  }

  @override
  String get toastNotSignedIn => 'Sin iniciar sesión';

  @override
  String get toastSignOutFailed => 'Error al cerrar sesión';

  @override
  String get toastPlayAlbumFailed => 'No se pudo reproducir este álbum';

  @override
  String get toastPlayPlaylistFailed => 'No se pudo reproducir esta playlist';

  @override
  String toastPlaybackError(String error) {
    return 'Error de reproducción: $error';
  }

  @override
  String toastCannotPlayTrack(String title) {
    return 'No se puede reproducir «$title»';
  }

  @override
  String toastStationEmpty(String name) {
    return 'No hay canciones en $name';
  }

  @override
  String toastStationOpenFailed(String name) {
    return 'No se pudo abrir $name';
  }

  @override
  String toastAddedToPlaylist(String name) {
    return 'Añadido a «$name»';
  }

  @override
  String toastAddToPlaylistFailed(String name) {
    return 'No se pudo añadir a «$name»';
  }

  @override
  String toastPlaylistCreated(String name) {
    return 'Playlist «$name» creada';
  }

  @override
  String get toastCreatePlaylistFailed => 'No se pudo crear la playlist';

  @override
  String get toastRemovedFromPlaylist => 'Quitado de la playlist';

  @override
  String get toastRemoveFromPlaylistFailed =>
      'No se pudo quitar de la playlist';

  @override
  String toastPlaylistRenamed(String name) {
    return 'Renombrada como «$name»';
  }

  @override
  String get toastRenamePlaylistFailed => 'No se pudo renombrar la playlist';

  @override
  String toastPlaylistDeleted(String name) {
    return '«$name» eliminada';
  }

  @override
  String get toastDeletePlaylistFailed => 'No se pudo eliminar la playlist';

  @override
  String get toastMovePlaylistTrackFailed => 'No se pudo reordenar';

  @override
  String get toastNoSimilarFound => 'No se encontraron canciones similares';

  @override
  String toastSimilarQueueName(String title) {
    return 'Similares a «$title»';
  }

  @override
  String get toastFindSimilarFailed =>
      'No se pudieron buscar canciones similares';

  @override
  String toastActionFailed(String title) {
    return '«$title» falló';
  }

  @override
  String get toastDisliked => 'Recomendaremos menos canciones como esta';

  @override
  String toastDislikeFailed(String name) {
    return 'No se pudo avisar a $name';
  }

  @override
  String get toastLikeFailed => 'No se pudo dar me gusta';

  @override
  String get toastUnlikeFailed => 'No se pudo quitar me gusta';

  @override
  String get toastSaveAlbumFailed => 'No se pudo guardar este álbum';

  @override
  String get toastUnsaveAlbumFailed => 'No se pudo quitar este álbum';

  @override
  String toastAlbumSaved(String title) {
    return '«$title» guardado';
  }

  @override
  String get toastAlbumUnsaved => 'Quitado de la biblioteca';

  @override
  String get toastSavePlaylistFailed => 'No se pudo guardar esta playlist';

  @override
  String get toastUnsavePlaylistFailed => 'No se pudo quitar esta playlist';

  @override
  String toastPlaylistSaved(String title) {
    return '«$title» guardada';
  }

  @override
  String get toastPlaylistUnsaved => 'Quitada de la biblioteca';

  @override
  String sourceErrUnsupported(String name, String op) {
    return '$name no admite $op';
  }

  @override
  String sourceErrNotFound(String source) {
    return 'No se encontró la fuente $source';
  }

  @override
  String get settingsReplayGain => 'Normalización de volumen';

  @override
  String get settingsReplayGainHint =>
      'Reproduce todas las canciones al mismo volumen';

  @override
  String get gainModeOff => 'Desactivada';

  @override
  String get gainModeTrack => 'Por canción';

  @override
  String get gainModeAlbum => 'Por álbum';

  @override
  String get gainModeSmart => 'Inteligente';

  @override
  String get gainModeOffInfo => 'Las canciones suenan a su volumen original.';

  @override
  String get gainModeTrackInfo =>
      'Cada canción se ajusta a un volumen similar. Ideal para el modo aleatorio o listas con canciones de distintos álbumes.';

  @override
  String get gainModeAlbumInfo =>
      'Todo el álbum se ajusta a la vez, así se mantiene el contraste de volumen entre sus canciones. Ideal para escuchar álbumes completos.';

  @override
  String get gainModeSmartInfo =>
      'Usa «Por álbum» al reproducir un álbum en orden y «Por canción» en los demás casos (aleatorio, listas, radio).';

  @override
  String get gainModeNote =>
      'Requiere etiquetas ReplayGain en el archivo o datos de volumen del plugin. Las canciones sin ninguno no se ajustan.';

  @override
  String get settingsEqualizer => 'Ecualizador';

  @override
  String get eqPresetFlat => 'Plano';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetVocal => 'Voz';

  @override
  String get eqPresetBassBoost => 'Más graves';

  @override
  String get eqPresetTrebleBoost => 'Más agudos';

  @override
  String get eqPresetClassical => 'Clásica';

  @override
  String get eqPresetJazz => 'Jazz';

  @override
  String get eqPresetElectronic => 'Electrónica';

  @override
  String get eqPresetCustom => 'Personal';

  @override
  String get sleepTimer => 'Temporizador';

  @override
  String sleepMinutes(int n) {
    return '$n min';
  }

  @override
  String get sleepCustom => 'Personalizado…';

  @override
  String get sleepAfterTrack => 'Al terminar esta canción';

  @override
  String get sleepOff => 'Desactivar temporizador';

  @override
  String sleepLeft(String time) {
    return 'Quedan $time';
  }

  @override
  String get sleepCustomTitle => 'Detener la reproducción en';

  @override
  String get sleepCustomPlaceholder => 'Minutos';

  @override
  String get sleepCustomAction => 'Iniciar';

  @override
  String toastSleepIn(int n) {
    return 'La reproducción se detendrá en $n min';
  }

  @override
  String get toastSleepAfterTrack =>
      'La reproducción se detendrá tras esta canción';

  @override
  String get toastSleepOff => 'Temporizador desactivado';

  @override
  String get shortcutEnableGlobal => 'Activar atajos globales';

  @override
  String get shortcutResetDefaults => 'Restablecer';

  @override
  String get shortcutColumnAction => 'Acción';

  @override
  String get shortcutScopeApp => 'En la app';

  @override
  String get shortcutScopeGlobal => 'Global';

  @override
  String get shortcutUnset => 'Sin asignar';

  @override
  String get shortcutOpenSearch => 'Abrir búsqueda';

  @override
  String get shortcutModifiers => 'Modificadores';

  @override
  String get shortcutMainKey => 'Tecla';

  @override
  String get shortcutMoreKeys => 'Más teclas';

  @override
  String get shortcutCommonKeys => 'Teclas comunes';

  @override
  String get shortcutClear => 'Borrar';

  @override
  String get shortcutReplace => 'Reemplazar';

  @override
  String shortcutConflictUsedBy(String action) {
    return 'Usado por «$action»';
  }
}
