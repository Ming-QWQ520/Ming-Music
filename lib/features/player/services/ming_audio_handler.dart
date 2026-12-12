/// MingMusic 音频引擎：just_audio 播放内核 + audio_service 前台服务封装。
///
/// ⚠️ 避坑指南 5 —— 音频生命周期：
/// 本类**必须在 App 最顶层初始化**（main.dart 中 `AudioService.init` 完成后
/// 通过 `audioHandlerProvider.overrideWithValue` 注入 ProviderScope），
/// 绝不能在某个页面中创建，否则页面销毁时音频流会随之中断。
///
/// 职责：
///   1. 持有唯一的 [AudioPlayer] 实例，管理播放队列；
///   2. 将 just_audio 的播放事件广播为 MediaSession 状态
///      （通知栏播放/暂停/上一首/下一首、锁屏控制全部由此驱动）；
///   3. 向上层（Riverpod）暴露细粒度流：position/duration/playing/index…
library;

import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart' as session_lib;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:just_audio/just_audio.dart' as ja;
import 'package:path_provider/path_provider.dart';

import '../../../core/widgets/cover_image.dart';
import '../../library/domain/track.dart';

class MingAudioHandler extends BaseAudioHandler with SeekHandler {
  MingAudioHandler({ja.AudioPlayer? player})
    : _player =
          player ??
          // 需求（第三十六批）：关闭 just_audio 内置的音频焦点打断自动
          // 处理 —— 改由本类自行监听打断事件，按「允许与其他应用同时
          // 播放」开关决定是否暂停（开启后刷抖音/网易云同放不被暂停）
          ja.AudioPlayer(handleInterruptions: false) {
    _bindEventStreams();
    unawaited(_bindInterruptions());
    // 需求：通知栏始终显示控制栏 —— 服务启动即广播一次完整状态，
    // 避免首次播放事件到达前通知以空 controls 渲染（部分 ROM 会隐藏按钮）。
    _broadcastState(_player.playbackEvent);
  }

  final ja.AudioPlayer _player;

  /// 需求修复（进度条 bug「刚切歌时拖动后不跳转至相应进度」）：
  /// 装载期间（loading/idle）的 seek 在 just_audio 内会被丢弃 ——
  /// 挂起待 ready 后补执行（15s TTL 防陈旧残留）
  Duration? _pendingSeek;
  DateTime? _pendingSeekAt;

  /// UI 层订阅的平滑进度流（约 200ms 一次）。
  /// audio_service 的 BaseAudioHandler 不内置 positionStream，
  /// 这里基于 just_audio 的 createPositionStream 自建。
  late final Stream<Duration> positionStream = _player.createPositionStream(
    steps: 600,
    minPeriod: const Duration(milliseconds: 16),
    maxPeriod: const Duration(milliseconds: 200),
  );

  /// 通知栏/蓝牙的上一首/下一首由上层（PlayerNotifier）接管，
  /// 以支持随机的洗牌逻辑；未注册时退回内核队列行为。
  Future<void> Function()? _onNextRequest;
  Future<void> Function()? _onPreviousRequest;

  /// 需求：通知栏增加红心 —— 由上层注入 toggleLike 回调；
  /// 喜欢状态变化时经 [setLiked] 同步通知栏图标（空心⇄实心）。
  Future<void> Function()? _onToggleLike;
  bool _liked = false;

  /// 需求第三十批（逆向网易云官方 9.6.40 还原）：播放错误驱动的
  /// 「refreshNewUrlAndRetry」恢复入口。官方内核 HttpBaseDataSource 在
  /// 读流失败（直链 403 等）时不通知用户，而是立即重取同资源 URL
  /// 校验后无缝替换继续播放；上层在此注入等价恢复逻辑，[position]
  /// 为错误瞬间的播放进度（错误后内核可能已重置，必须此刻抓取）。
  Future<void> Function(Object error, Duration position)? _onPlaybackError;

  /// 允许与其他应用同时播放（需求第三十六批）：true = 忽略系统音频
  /// 焦点打断（其它应用发声不暂停本应用）；false = 标准焦点行为。
  bool _allowSimultaneous = false;

  /// 打断监听订阅（应用生命周期持有；调试/测试可主动取消）
  StreamSubscription<session_lib.AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;

  /// 主动取消打断监听（调试用途；正常生命周期内不调用）
  void cancelInterruptionSubscriptions() {
    _interruptionSub?.cancel();
    _noisySub?.cancel();
  }

  /// 播放错误恢复回调注入（上层 PlayerNotifier 调用）。
  void setPlaybackErrorHandler(
    Future<void> Function(Object error, Duration position)? handler,
  ) {
    _onPlaybackError = handler;
  }

  /// 播放内核暴露给 UI 层（进度条等需要 select 精细监听的场景）
  ja.AudioPlayer get player => _player;

  // ---------------------------------------------------------------- init

  void setSkipHandlers({
    required Future<void> Function() onNext,
    required Future<void> Function() onPrevious,
  }) {
    _onNextRequest = onNext;
    _onPreviousRequest = onPrevious;
  }

  /// 通知栏红心点击 → 上层执行喜欢/取消喜欢（成功后回调 [setLiked]）
  void setLikeHandler(Future<void> Function()? handler) {
    _onToggleLike = handler;
  }

  /// 同步通知栏红心状态（状态变化才重新广播，避免无谓的通知刷新）
  void setLiked(bool liked) {
    if (_liked == liked) return;
    _liked = liked;
    _broadcastState(_player.playbackEvent);
  }

  /// 允许与其他应用同时播放开关（需求第三十六批）：由上层设置
  /// 变化时同步（app.dart 监听设置 provider）
  void setAllowSimultaneousPlayback(bool on) {
    _allowSimultaneous = on;
    // 从「同时播放」切回标准行为时恢复完整音量（防 duck 态残留）
    if (!on) {
      _player.setVolume(1.0);
    }
  }

  /// 音频焦点打断自行监听（第三十六批需求）：just_audio 内置打断处理
  /// 已关闭（handleInterruptions: false），这里按「允许与其他应用同时
  /// 播放」开关接管 —— 开启时忽略打断不暂停；关闭时保持标准行为
  /// （打断开始暂停 / duck 压低音量、结束恢复），拔耳机（becomingNoisy）
  /// 无论开关一律暂停（外放泄漏保护，与所有主流播放器一致）。
  Future<void> _bindInterruptions() async {
    try {
      final session_lib.AudioSession session = await session_lib
          .AudioSession
          .instance
          .timeout(const Duration(seconds: 5));
      _interruptionSub = session.interruptionEventStream.listen((
        session_lib.AudioInterruptionEvent event,
      ) {
        if (_allowSimultaneous) return; // 同时播放：忽略一切打断
        if (event.begin) {
          switch (event.type) {
            case session_lib.AudioInterruptionType.pause:
            case session_lib.AudioInterruptionType.unknown:
              _player.pause();
            case session_lib.AudioInterruptionType.duck:
              _player.setVolume(0.3);
          }
        } else {
          switch (event.type) {
            case session_lib.AudioInterruptionType.duck:
              _player.setVolume(1.0);
            case session_lib.AudioInterruptionType.pause:
            case session_lib.AudioInterruptionType.unknown:
              // 打断结束不自动恢复（与网易云一致，由用户决定续播）
              break;
          }
        }
      });
      _noisySub = session.becomingNoisyEventStream.listen((_) {
        _player.pause();
      });
    } catch (e) {
      debugPrint('MingAudioHandler audio_session bind failed: $e');
    }
  }

  void _bindEventStreams() {
    _player.playbackEventStream.listen(
      _broadcastState,
      onError: (Object e, StackTrace st) {
        debugPrint('MingAudioHandler playbackEvent error: $e');
        // 需求第三十批：错误不再被吞掉 —— 转发上层触发直链重取恢复
        // （官方语义：读流失败 → refreshNewUrlAndRetry → 无缝续播）。
        // 错误瞬间抓取进度：此刻内核尚未重置 position，恢复时直接
        // 从原进度续播，用户几乎无感。
        final Future<void> Function(Object, Duration)? h = _onPlaybackError;
        if (h != null) {
          final Duration pos = _player.position;
          scheduleMicrotask(() {
            if (!identical(_onPlaybackError, h)) return;
            unawaited(h(e, pos));
          });
        }
      },
    );
    // 装载完成后补执行挂起的 seek（需求修复：切歌瞬间拖动进度条丢失；
    // 15s TTL 防陈旧位置落到新曲目上）
    _player.processingStateStream.listen((ja.ProcessingState st) {
      final Duration? pending = _pendingSeek;
      if (pending == null) return;
      if (st == ja.ProcessingState.ready) {
        final DateTime? at = _pendingSeekAt;
        _pendingSeek = null;
        _pendingSeekAt = null;
        final bool fresh =
            at != null &&
            DateTime.now().difference(at) <= const Duration(seconds: 15);
        if (fresh) {
          _player.seek(pending).catchError((Object e) {
            debugPrint('MingAudioHandler pendingSeek error: $e');
          });
        }
      } else if (st == ja.ProcessingState.idle) {
        _pendingSeek = null;
        _pendingSeekAt = null;
      }
    });
    // 曲目切换时同步 MediaItem（锁屏封面/标题）
    _player.sequenceStateStream
        .map((ja.SequenceState? s) => s?.currentIndex ?? -1)
        .distinct()
        .listen((int i) {
          if (i >= 0) _notifyMediaItem(i);
        });
  }

  // ---------------------------------------------------------------- queue

  /// 装载播放队列并定位到 [initialIndex]
  Future<void> loadQueue(List<Track> tracks, {int initialIndex = 0}) async {
    if (tracks.isEmpty) {
      // 空队列：清空内核与状态，避免 clamp(0, -1) 抛 ArgumentError
      queue.add(<MediaItem>[]);
      await _player.stop();
      return;
    }
    queue.add(tracks.map(_mediaItemOf).toList(growable: false));
    final List<ja.AudioSource> sources = <ja.AudioSource>[
      for (final Track t in tracks) _sourceOf(t),
    ];
    await _player.setAudioSources(
      sources,
      initialIndex: initialIndex.clamp(0, sources.length - 1),
    );
    await _notifyMediaItem(initialIndex);
  }

  ja.AudioSource _sourceOf(Track t) {
    final String src = t.source;
    // 本地文件（本地音乐页）：绝对路径 / file:// URI
    if (src.startsWith('file://')) {
      return ja.AudioSource.uri(Uri.parse(src));
    }
    if (src.startsWith('/')) {
      return ja.AudioSource.uri(Uri.file(src));
    }
    if (t.isNetwork) {
      return ja.AudioSource.uri(Uri.parse(src));
    }
    // AudioSource.asset 需要完整 asset key（含 assets/ 前缀）
    return ja.AudioSource.asset('assets/$src');
  }

  /// 增量插入「下一首播放」（修复：手动插队时播放短暂停顿）。
  ///
  /// 旧实现 insertNext 用 loadQueue 重建整个内核队列 —— setAudioSources
  /// 会重新装载全部音源，当前曲目被重新初始化，出现可感知的停顿；
  /// 改用 just_audio 的 insertAudioSource 仅在 [atIndex] 处追加一个音源，
  /// 当前音轨完全不重载，无停顿无跳变。
  Future<void> insertTrackNext(Track t, {required int atIndex}) async {
    final int safe = atIndex.clamp(0, _player.audioSources.length);
    await _player.insertAudioSource(safe, _sourceOf(t));
    // audio_service 队列同步插入（通知栏/队列面板共用数据源）
    final List<MediaItem> q = List<MediaItem>.of(queue.value);
    q.insert(safe.clamp(0, q.length), _mediaItemOf(t));
    queue.add(q);
  }

  /// 增量移除队列中 [index] 处曲目（配合 insertTrackNext 去重，不打断播放）。
  /// 当前播放曲目不可移除（返回 false 交由上层保守处理）。
  Future<bool> removeTrackAt(int index) async {
    if (index < 0 || index >= _player.audioSources.length) return false;
    if (index == _player.currentIndex) return false;
    await _player.removeAudioSourceAt(index);
    final List<MediaItem> q = List<MediaItem>.of(queue.value);
    if (index < q.length) q.removeAt(index);
    queue.add(q);
    return true;
  }

  /// 原位替换非当前曲目的音源（需求第二十九批「按需保鲜」：临期直链
  /// 后台重取后原位换新，不打断当前播放）。
  /// 实现：先在 index+1 插入新音源，再移除旧 index —— 当前音轨完全不
  /// 重载，播放无感；audio_service 队列同步替换（通知栏/队列面板一致）。
  /// 当前播放曲目不可替换（返回 false 交由上层热替换流程处理）。
  Future<bool> replaceTrackAt(int index, Track t) async {
    if (index < 0 || index >= _player.audioSources.length) return false;
    if (index == _player.currentIndex) return false;
    await _player.insertAudioSource(index + 1, _sourceOf(t));
    await _player.removeAudioSourceAt(index);
    final List<MediaItem> q = List<MediaItem>.of(queue.value);
    if (index < q.length) q[index] = _mediaItemOf(t);
    queue.add(q);
    return true;
  }

  /// 队尾批量追加曲目（需求：私人漫游自动补歌，对齐 Zephyr-Music）——
  /// just_audio addAudioSources 仅在尾部追加音源，当前音轨不重载，
  /// 播放完全无感；audio_service 队列同步追加（通知栏/队列面板一致）。
  Future<void> appendTracks(List<Track> tracks) async {
    if (tracks.isEmpty) return;
    await _player.addAudioSources(<ja.AudioSource>[
      for (final Track t in tracks) _sourceOf(t),
    ]);
    queue.add(<MediaItem>[
      ...queue.value,
      for (final Track t in tracks) _mediaItemOf(t),
    ]);
  }

  MediaItem _mediaItemOf(Track t) {
    final String? cover = t.cover;
    final bool isUrlCover = cover != null && cover.startsWith('http');
    return MediaItem(
      id: t.id,
      album: t.album,
      title: t.title,
      artist: t.artist,
      duration: t.durationMs != null
          ? Duration(milliseconds: t.durationMs!)
          : null,
      // 网络封面：异步解析为本地缓存文件（系统通知栏直接读文件，
      // 规避网易 CDN 对部分节点的 403）；asset 封面记录在 extras
      artUri: isUrlCover ? Uri.parse(cover) : null,
      extras: (cover != null && !isUrlCover)
          ? <String, String>{'assetCover': cover}
          : <String, String>{'urlCover': cover ?? ''},
    );
  }

  final Map<String, Uri> _artworkCache = <String, Uri>{};

  Future<Uri?> resolveArtworkUri(String cover) async {
    if (cover.startsWith('http')) {
      // 通知栏封面：走有界专用存储（修复通知栏封面 403：系统通知直连网易
      // CDN 被拒），最多保留 6 个文件自动淘汰，不属于通用封面缓存。
      // 需求「适当放大歌曲封面」：通知栏取原图分辨率，系统按 largeIcon
      // 缩放后明显更清晰饱满。
      final Uri? cached = _artworkCache[cover];
      if (cached != null) return cached;
      final File? f = await NotificationArtCache.fileFor(cover);
      if (f != null) {
        final Uri uri = Uri.file(f.path);
        _artworkCache[cover] = uri;
        return uri;
      }
      return Uri.parse(cover);
    }
    final Uri? cached = _artworkCache[cover];
    if (cached != null) return cached;
    try {
      final ByteData data = await rootBundle.load(cover);
      final Directory dir = await getApplicationCacheDirectory();
      final String name = cover.split('/').last;
      final File file = File('${dir.path}/$name');
      if (!file.existsSync()) {
        await file.writeAsBytes(data.buffer.asUint8List());
      }
      final Uri uri = Uri.file(file.path);
      _artworkCache[cover] = uri;
      return uri;
    } catch (e) {
      debugPrint('resolveArtworkUri failed: $e');
      return null;
    }
  }

  Future<void> _notifyMediaItem(int index) async {
    final List<MediaItem> q = queue.value;
    if (index < 0 || index >= q.length) return;
    final MediaItem item = q[index];
    if (item.artUri == null && item.extras?['assetCover'] is String) {
      final Uri? uri = await resolveArtworkUri(
        item.extras!['assetCover'] as String,
      );
      if (uri != null) {
        mediaItem.add(item.copyWith(artUri: uri));
        return;
      }
    }
    if (item.extras?['urlCover'] is String &&
        (item.extras!['urlCover'] as String).startsWith('http')) {
      final Uri? uri = await resolveArtworkUri(
        item.extras!['urlCover'] as String,
      );
      if (uri != null && uri.scheme == 'file') {
        mediaItem.add(item.copyWith(artUri: uri));
        return;
      }
    }
    mediaItem.add(item);
  }

  // ---------------------------------------------------------------- intents

  @override
  Future<void> play() async {
    await _player.play();
    _broadcastState(_player.playbackEvent);
  }

  @override
  Future<void> pause() async {
    await _player.pause();
    _broadcastState(_player.playbackEvent);
  }

  @override
  Future<void> skipToNext() async {
    final handler = _onNextRequest;
    if (handler != null) {
      await handler();
    } else {
      await _player.seekToNext();
    }
  }

  @override
  Future<void> skipToPrevious() async {
    final handler = _onPreviousRequest;
    if (handler != null) {
      await handler();
    } else {
      await _player.seekToPrevious();
    }
  }

  @override
  Future<void> seek(Duration position) async {
    final ja.ProcessingState st = _player.processingState;
    // 装载期 seek 会被内核丢弃 → 挂起，ready 后补执行（15s TTL）
    if (st == ja.ProcessingState.loading || st == ja.ProcessingState.idle) {
      final bool stale =
          _pendingSeekAt == null ||
          DateTime.now().difference(_pendingSeekAt!) >
              const Duration(seconds: 15);
      if (stale) _pendingSeekAt = DateTime.now();
      _pendingSeek = position;
      debugPrint('MingAudioHandler seek deferred ($st): $position');
      return;
    }
    await _player.seek(position);
  }

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  /// 自定义通知动作（需求：通知栏红心）。audio_service 把
  /// MediaAction.custom + CustomMediaAction(name) 路由到本回调；
  /// 喜欢操作由上层完成后再回写 [setLiked] 刷新图标。
  @override
  Future<dynamic> customAction(
    String name, [
    Map<String, dynamic>? extras,
  ]) async {
    switch (name) {
      case 'toggleLike':
        final Future<void> Function()? h = _onToggleLike;
        if (h != null) await h();
        return null;
      default:
        return super.customAction(name, extras);
    }
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  /// 用户从最近任务划掉 App：仅在暂停/空闲时释放前台服务，
  /// 正在播放则继续后台运行（系统会维持 foregroundService）。
  @override
  Future<void> onTaskRemoved() async {
    final PlaybackState s = playbackState.value;
    if (!s.playing) {
      await stop();
    }
  }

  /// 需求（第二十四批）「通知栏控制栏清除后无法自动出现」根治：
  /// 用户划掉通知栏媒体控制 → **暂停播放**（audio_service 0.18 默认
  /// 路由到 stop() —— 内核整队停转、会话关闭，App 内再点播放也无法
  /// 恢复，通知栏控制栏从此不再出现）。
  /// 改为仅暂停：队列/会话完整保留，App 内恢复播放时状态重新广播，
  /// 通知栏控制栏自动重现。已暂停时划通知（Android 12+ 允许）为无操作，
  /// 不再重复广播，允许通知保持清除态。
  @override
  Future<void> onNotificationDeleted() async {
    if (!_player.playing) return;
    await pause();
  }

  // ---------------------------------------------------------------- broadcast

  /// 将 just_audio 事件映射为 audio_service 的 PlaybackState。
  /// 通知栏按钮组（需求：增加红心、缩小播放控件 —— 4 键排布比 3 键更紧凑）：
  /// 上一首 | 红心 | 播放/暂停 | 下一首（紧凑展示取上一首/播放/下一首）。
  void _broadcastState(ja.PlaybackEvent event) {
    final bool playing = _player.playing;
    playbackState.add(
      PlaybackState(
        controls: <MediaControl>[
          MediaControl.skipToPrevious,
          MediaControl(
            androidIcon: _liked
                ? 'drawable/ic_notif_heart_filled'
                : 'drawable/ic_notif_heart_outline',
            label: _liked ? '取消喜欢' : '喜欢',
            action: MediaAction.custom,
            customAction: const CustomMediaAction(name: 'toggleLike'),
          ),
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const <MediaAction>{
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        processingState: const <ja.ProcessingState, AudioProcessingState>{
          ja.ProcessingState.idle: AudioProcessingState.idle,
          ja.ProcessingState.loading: AudioProcessingState.loading,
          ja.ProcessingState.buffering: AudioProcessingState.buffering,
          ja.ProcessingState.ready: AudioProcessingState.ready,
          ja.ProcessingState.completed: AudioProcessingState.completed,
        }[event.processingState]!,
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: event.currentIndex,
        // ⚠️ 不传 androidCompactActionIndices —— 通知栏崩溃修复（2026-10-22 荣耀实测）：
        // audio_service 0.18.x 在 Android 侧把 MediaAction.custom（红心）分流进
        // MediaSession，不渲染为通知栏按钮；通知栏按钮（nativeActions）实际只有
        // 上一首/播放暂停/下一首 3 个。此前按「含红心 4 键」坐标系传 [0,2,3]，
        // androidx MediaStyle inflate 时索引 3 越界（IndexOutOfBoundsException:
        // Index: 3, Size: 3 → RemoteServiceException: Couldn't inflate
        // contentViews）→ 通知一更新整个 App 被系统杀死。
        // 不传时引擎自动取 min(3, 按钮数) = [0,1,2]：紧凑显示全部 3 键，恒安全。
        // 红心保留在 controls 中：蓝牙耳机/Android Auto/系统媒体卡片经
        // MediaSession 仍可见可点（customAction 路由已通）；通知栏内嵌红心
        // 需 audio_service 0.19+（Android 侧直接把 custom 渲染为通知按钮），
        // 已列入后续升级项。
      ),
    );
  }
}
