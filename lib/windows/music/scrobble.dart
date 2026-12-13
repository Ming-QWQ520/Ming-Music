// Scrobbling: decides when a track counts as "started" and when it counts as
// "listened", and hands that to plugins that export nowPlaying / scrobble.
// The app only decides the timing and talks to no service itself; plugins
// connect to services such as Last.fm and ListenBrainz.
//
// The rules follow Last.fm's common convention: tracks shorter than 30 seconds
// don't count; a track counts once half of it or 4 minutes (whichever comes
// first) has actually been listened to. Time skipped by seeking doesn't count.

import 'dart:async';
import 'dart:math' as math;

import 'models.dart';

class Scrobbler {
  Scrobbler({
    required this.onNowPlaying,
    required this.onScrobble,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  /// A track started playing.
  final void Function(Track track) onNowPlaying;

  /// A track was listened to long enough. [startedAt] is when playback started,
  /// [playedMs] is how long it was actually listened to.
  final void Function(Track track, DateTime startedAt, int playedMs) onScrobble;

  final DateTime Function() _now;

  /// Tracks shorter than this (milliseconds) aren't scrobbled.
  static const minDurationMs = 30 * 1000;

  /// Listening this long (seconds) always counts, however long the track is.
  static const maxThreshold = 240.0;

  /// Seconds of a [durationMs] ms track that must be heard to count; null when
  /// the track isn't scrobbled.
  static double? thresholdOf(int durationMs) => durationMs < minDurationMs
      ? null
      : math.min(durationMs / 1000 / 2, maxThreshold);

  Track? _track;
  DateTime? _startedAt;
  double _last = 0, _played = 0;
  bool _done = false;

  /// Position (seconds) reported by the engine. When [playing] is false
  /// (paused) the position is only remembered.
  void position(Track t, double at, {required bool playing}) {
    if (_track?.key != t.key) {
      _track = t;
      _startedAt = null;
      _last = at;
      _played = 0;
      _done = false;
    }
    final d = at - _last;
    _last = at;
    if (!playing) return;
    if (_startedAt == null) {
      _startedAt = _now();
      onNowPlaying(t);
    }
    // Seeking jumps the position; only count steady forward progress
    if (d > 0 && d <= 2) _played += d;
    final need = thresholdOf(t.duration);
    if (!_done && need != null && _played >= need) {
      _done = true;
      onScrobble(t, _startedAt!, (_played * 1000).round());
    }
  }

  /// This play finished: playing the same track again counts as a new listen.
  void reset() => _track = null;
}

// ───── Android 端同款歌曲上报机制（第四十五批） ─────
//
// 与 Android 端 player_providers.dart 的 `_schedulePlayStat` /
// `_reportRecentScrobble` / `_flushPlayReport` 语义逐条对齐：
//  ① `/scrobble`（startplay→最近播放 + play→听歌排行计数）——
//     开播后 2.5s 触发，每曲至多一次；每秒 tick 在累计 ≥1s 时兜底补报；
//     失败允许下一秒重试；time = max(1, 已播秒数)；
//  ② `/scrobble/v1`（NCBL clientlog PLV/PLD → 听歌足迹实际时长）——
//     切歌/退出时对上一曲上报：手动切歌 time=累计有效秒数
//     （isAutoNext=false），自然播完 time=完整时长（isAutoNext=true）；
//     0 秒跳过；
//  ③ 每秒 tick 累计**有效播放时长**（暂停不计时，切歌即中断）。
//
// 与上方 Last.fm 式 [Scrobbler] 分工：Scrobbler 只向插件生态广播
// nowPlaying/scrobble 事件（last.fm / ListenBrainz 等外部服务由插件
// 自行对接），本类负责网易云端自身的两个上报端点，互不重复。

/// 一次 `/scrobble/v1` 听歌足迹上报。
class PlayStatReport {
  const PlayStatReport({
    required this.id,
    required this.timeSec,
    required this.isAutoNext,
    this.sourceId,
    this.song,
    this.artist,
    this.total,
  });

  final int id;

  /// 本次上报的听歌秒数（手动切歌=实际秒数，自然播完=完整时长）。
  final int timeSec;

  /// 是否自然播完切歌。
  final bool isAutoNext;

  /// 来源列表 id（网易云语义：sourceid 回退歌曲自身 id）。
  final int? sourceId;
  final String? song;
  final String? artist;
  final int? total;
}

/// Android 端同款双端点上报器：由 [AppState] 在开曲/切歌/自然播完/退出
/// 时驱动。所有网络调用经注入的回调完成，本类不依赖具体客户端。
class PlayStatTracker {
  PlayStatTracker({
    required Future<void> Function(int id, int timeSec) recent,
    required Future<void> Function(PlayStatReport report) listenTime,
    required bool Function() canReport,
    required bool Function() isPlaying,
  }) : _recent = recent,
       _listenTime = listenTime,
       _canReport = canReport,
       _isPlaying = isPlaying;

  final Future<void> Function(int id, int timeSec) _recent;
  final Future<void> Function(PlayStatReport report) _listenTime;
  final bool Function() _canReport;
  final bool Function() _isPlaying;

  /// 最近播放打卡门槛（秒）：累计 ≥1s 才让 startplay 生效。
  static const int _minRecentSec = 1;

  /// 开播后触发最近播放打卡的延时（让累计先到 ≥1s）。
  static const Duration _recentDelay = Duration(milliseconds: 2500);

  String? _key;

  /// 网易云数字曲目 id；null = 非网易云曲目（本地音乐/外部插件源），不统计。
  int? _songId;
  String _song = '', _artist = '';
  int _durationSec = 0;
  int _playedSeconds = 0;
  bool _recentDone = false;
  bool _autoEnded = false;
  Timer? _recentTimer;
  Timer? _tickTimer;

  /// 曲目开播（引擎实际打开）。同曲重复调度（重播/恢复播放）幂等返回，
  /// 不重置累计；切到新曲前先对上一曲执行 [flush]（手动切歌语义）。
  void started({
    required String key,
    required int? songId,
    required String song,
    required String artist,
    required int durationSec,
  }) {
    if (_key == key) return; // 同曲幂等（与 Android _statTrackKey 防抖一致）
    flush(); // 对上一曲上报实际听歌时长（/scrobble/v1，isAutoNext=false）
    _key = key;
    _songId = songId;
    _song = song;
    _artist = artist;
    _durationSec = durationSec;
    _playedSeconds = 0;
    _recentDone = false;
    _autoEnded = false;
    if (songId == null || songId <= 0) return;
    // ① 最近播放：开播后 2.5s 触发（让累计先到 ≥1s，确保 startplay 生效）
    _recentTimer?.cancel();
    _recentTimer = Timer(_recentDelay, () => _reportRecent());
    // ③ 每秒 tick 累计有效播放时长（暂停不计时）；① 的兜底补报同路
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final id = _songId;
      if (id == null || id <= 0) return;
      if (!_isPlaying()) return; // 暂停不累计（Android 每秒 tick 同语义）
      _playedSeconds++;
      _reportRecent();
    });
  }

  /// ① 最近播放/听歌排行打卡（/scrobble；登录后；失败静默且允许重试）。
  Future<void> _reportRecent() async {
    final int? id = _songId;
    if (id == null || id <= 0) return;
    if (_recentDone) return;
    if (_playedSeconds < _minRecentSec) return;
    if (!_canReport()) return;
    _recentDone = true;
    final int reportTime = _playedSeconds < _minRecentSec
        ? _minRecentSec
        : _playedSeconds;
    try {
      await _recent(id, reportTime);
    } catch (_) {
      // 失败允许重试：下一秒 tick / 下次切歌前兜底再触发
      _recentDone = false;
    }
  }

  /// 自然播完（引擎 onCompleted / gapless 换曲）：先按完整时长上报
  /// 听歌足迹（isAutoNext=true），再清空统计迎接下一曲。
  void autoEnded() {
    if (_key == null) return;
    _autoEnded = true;
    flush();
  }

  /// ② 切歌/退出前上报实际听歌时长（/scrobble/v1）。
  ///
  /// 手动切歌：time=累计有效秒数，isAutoNext=false；自然播完
  /// （[autoEnded] 置位）：time=完整时长，isAutoNext=true；0 秒跳过。
  void flush() {
    _recentTimer?.cancel();
    _recentTimer = null;
    _tickTimer?.cancel();
    _tickTimer = null;
    final int? id = _songId;
    if (id != null && id > 0 && _playedSeconds > 0 && _canReport()) {
      final bool auto = _autoEnded;
      final int duration = _durationSec;
      final int reportTime = auto
          ? (duration > 0 ? duration : _playedSeconds)
          : _playedSeconds;
      final int total = duration > 0 ? duration : _playedSeconds;
      if (reportTime > 0) {
        // 时长上报失败静默：不影响播放
        _listenTime(
          PlayStatReport(
            id: id,
            timeSec: reportTime,
            isAutoNext: auto,
            sourceId: id,
            song: _song,
            artist: _artist,
            total: total,
          ),
        ).catchError((Object _) {});
      }
    }
    _key = null;
    _songId = null;
    _song = '';
    _artist = '';
    _durationSec = 0;
    _playedSeconds = 0;
    _recentDone = false;
    _autoEnded = false;
  }
}
