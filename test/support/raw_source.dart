// 测试用 raw 协程数据源：行为可编程（分页/出错/调用计数），对应原
// QuickJS 插件 fixture 的能力（fixture.js），不再依赖插件运行时。

import 'dart:async';

import 'package:ming_music/windows/music/models.dart' as m;
import 'package:ming_music/windows/music/source.dart';

/// 可编程的 raw-ops Source：[handler] 按 op 返回原始协议 JSON。
class RawTestSource extends Source {
  RawTestSource({
    this.id = 'raw',
    this.name = 'Raw',
    Set<String>? ops,
    this.handler,
  }) : ops = ops ?? {Op.liked, Op.savedAlbums, Op.playlists};

  @override
  final String id;

  final String name;
  final Future<Object?> Function(String op, Map<String, Object?> params)?
  handler;

  @override
  final Set<String> ops;

  var offline = false;

  /// op → 调用次数。
  final calls = <String, int>{};

  @override
  m.SourceInfo get info => m.SourceInfo(id: id, name: name);

  @override
  bool get rawOps => true;

  int countOf(String op) => calls[op] ?? 0;

  void reset() {
    calls.clear();
    offline = false;
  }

  @override
  Future<Object?> raw(
    String op, [
    Map<String, Object?> params = const {},
    bool trackList = false,
  ]) async {
    calls[op] = countOf(op) + 1;
    if (offline) {
      throw SourceError(SourceErrorKind.failed, 'offline');
    }
    final out = await handler?.call(op, params);
    if (trackList && out is List) {
      return [
        for (final t in out)
          if (t is Map) {...t.cast<String, Object?>(), 'source': id},
      ];
    }
    return out;
  }
}

/// 曲目协议 JSON。
m.Json trackJson(int i) => {'id': '$i', 'name': 'Song $i', 'duration': 180000};

/// 专辑协议 JSON。
m.Json albumJson(int i) => {
  'id': 'a$i',
  'name': 'Album $i',
  'trackCount': 2,
  'released': '2024-0$i-01',
};

/// liked 分页 handler：[pageSize] 一页共 [total] 首；[shouldFail] 为真时抛错。
Future<Object?> Function(String, Map<String, Object?>) pagedLiked({
  int total = 5,
  int pageSize = 2,
  bool Function()? shouldFail,
}) => (op, params) async {
  if (op != Op.liked) throw SourceError(SourceErrorKind.unsupported, op);
  final offset = (params['offset'] as num?)?.toInt() ?? 0;
  if (shouldFail?.call() ?? false) {
    throw SourceError(SourceErrorKind.failed, 'offline');
  }
  final end = (offset + pageSize).clamp(0, total);
  return {
    'tracks': [for (var i = offset; i < end; i++) trackJson(i + 1)],
    'more': end < total,
  };
};
