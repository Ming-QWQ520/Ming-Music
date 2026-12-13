// 网易云 REST 响应 → YesPlayMusic 插件协议 JSON 的映射。
//
// 等价移植自原网易云源插件的 models.js（协议形状与 lib/windows/music/models.dart
// 的 fromJson/toJson 一一对应），使 NeteaseSource.raw() 的返回值可以直接进入
// 宿主的 SWR 磁盘缓存与既有解码管线，行为与插件时代完全一致。

library;

typedef Json = Map<String, Object?>;

String sid(Object? x) => x == null ? '' : '$x';

/// http:// 统一升级 https://（网易 CDN 两者同内容，避免混合内容策略问题）。
String image(Object? x) {
  final s = x == null ? '' : '$x';
  return s.startsWith('http://') ? 'https://${s.substring(7)}' : s;
}

/// 毫秒时间戳 → ISO 8601（收藏时间等）；无效值返回空串。
String timestamp(Object? x) {
  final n = x is num ? x.toInt() : int.tryParse('$x') ?? 0;
  if (n <= 0) return '';
  return DateTime.fromMillisecondsSinceEpoch(n).toIso8601String();
}

/// 毫秒时间戳 → yyyy-MM-dd（专辑发行日期）。
String date(Object? x) {
  final iso = timestamp(x);
  return iso.isEmpty ? '' : iso.substring(0, 10);
}

Json artist(Object? x) {
  final j = x is Map ? x.cast<String, Object?>() : const <String, Object?>{};
  return {
    'id': sid(j['id']),
    'name': '${j['name'] ?? '未知歌手'}',
    'imageUrl': image(j['picUrl'] ?? j['img1v1Url']),
  };
}

Json album(Object? x) {
  final j = x is Map ? x.cast<String, Object?>() : const <String, Object?>{};
  final artists = j['artists'] is List
      ? j['artists']! as List
      : j['artist'] is Map
      ? [j['artist']!]
      : const [];
  final type = '${j['type'] ?? ''}'.toLowerCase();
  return {
    'id': sid(j['id']),
    'name': '${j['name'] ?? '未知专辑'}',
    'imageUrl': image(j['picUrl'] ?? j['blurPicUrl']),
    'artists': [for (final a in artists) artist(a)],
    'trackCount': j['size'] is num
        ? (j['size'] as num).toInt()
        : j['songCount'] is num
        ? (j['songCount'] as num).toInt()
        : 0,
    'released': date(j['publishTime']),
    'copyright': '${j['copyright'] ?? ''}',
    'kind': type.contains('single')
        ? 'single'
        : type == 'ep'
        ? 'ep'
        : 'album',
  };
}

/// [privilege]：网易云 privilege 对象；st<0 或无版权标记视为不可播。
Json track(Object? x, [Object? privilege]) {
  final j = x is Map ? x.cast<String, Object?>() : const <String, Object?>{};
  final priv = privilege is Map
      ? privilege.cast<String, Object?>()
      : j['privilege'] is Map
      ? (j['privilege'] as Map).cast<String, Object?>()
      : const <String, Object?>{};
  final st = priv['st'] is num ? (priv['st'] as num).toInt() : 0;
  final ar = (j['ar'] as List?) ?? (j['artists'] as List?) ?? const [];
  return {
    'id': sid(j['id']),
    'name': '${j['name'] ?? '未知歌曲'}',
    'artists': [for (final a in ar) artist(a)],
    'album': album(j['al'] ?? j['album']),
    'duration': j['dt'] is num
        ? (j['dt'] as num).toInt()
        : j['duration'] is num
        ? (j['duration'] as num).toInt()
        : 0,
    'url': 'https://music.163.com/song?id=${sid(j['id'])}',
    'unavailable': st < 0 || j['noCopyrightRcmd'] != null,
  };
}

/// 云盘条目：保留上传记录的 songId（可能与匹配的公共曲库编号不同）。
Json cloudTrack(Object? x) {
  final j = x is Map ? x.cast<String, Object?>() : const <String, Object?>{};
  final song = j['simpleSong'] is Map
      ? (j['simpleSong'] as Map).cast<String, Object?>()
      : const <String, Object?>{};
  String songId = '';
  for (final v in [j['songId'], song['id']]) {
    final s = sid(v);
    if (RegExp(r'^\d+$').hasMatch(s) && !RegExp(r'^0+$').hasMatch(s)) {
      songId = s;
      break;
    }
  }
  final name = j['songName'] ?? song['name'] ?? j['fileName'] ?? '未知歌曲';
  final arRaw = (song['ar'] is List && (song['ar'] as List).isNotEmpty)
      ? song['ar']
      : (song['artists'] is List && (song['artists'] as List).isNotEmpty)
      ? song['artists']
      : [
          {'name': j['artist'] ?? '未知歌手'},
        ];
  final al0 = song['al'] is Map
      ? (song['al'] as Map).cast<String, Object?>()
      : song['album'] is Map
      ? (song['album'] as Map).cast<String, Object?>()
      : <String, Object?>{};
  final alName = '${j['album'] ?? al0['name'] ?? '未知专辑'}';
  final alPic = j['cover'] ?? al0['picUrl'];
  final mapped = track({
    ...song,
    'id': songId,
    'name': name,
    'ar': arRaw,
    'al': {...al0, 'name': alName, 'picUrl': alPic},
  });
  // 公共曲库下架不代表用户云盘文件不可播；可播性由取播放地址时确认。
  return {...mapped, 'unavailable': songId.isEmpty};
}

/// 歌单（[userId]：当前登录用户 id，用于区分自己/收藏）。
Json playlist(Object? x, [String userId = '']) {
  final j = x is Map ? x.cast<String, Object?>() : const <String, Object?>{};
  final creator = j['creator'] is Map
      ? (j['creator'] as Map).cast<String, Object?>()
      : const <String, Object?>{};
  final mine =
      userId.isNotEmpty && sid(creator['userId'] ?? j['userId']) == userId;
  return {
    'id': sid(j['id']),
    'name': '${j['name'] ?? '未命名歌单'}',
    'imageUrl': image(j['coverImgUrl'] ?? j['picUrl']),
    'description': '${j['description'] ?? ''}',
    'owner': '${creator['nickname'] ?? ''}',
    // 创建者头像（需求：歌单详情正确渲染创建者头像；缺失时空串回退首字圆标）
    'ownerAvatar': image(creator['avatarUrl'] ?? j['creatorAvatarUrl']),
    'trackCount': j['trackCount'] is num
        ? (j['trackCount'] as num).toInt()
        : j['tracks'] is List
        ? (j['tracks'] as List).length
        : 0,
    'plays': j['playCount'] is num ? (j['playCount'] as num).toInt() : 0,
    'mine': mine,
    'saved': j['subscribed'] == true,
    'fixed': mine && sid(j['specialType']) == '5',
  };
}

Json comment(Object? x) {
  final j = x is Map ? x.cast<String, Object?>() : const <String, Object?>{};
  final user = j['user'] is Map
      ? (j['user'] as Map).cast<String, Object?>()
      : const <String, Object?>{};
  final repliedList = j['beReplied'] is List
      ? (j['beReplied'] as List)
      : const [];
  final replied = repliedList.isEmpty
      ? const <String, Object?>{}
      : repliedList.first is Map
      ? (repliedList.first as Map).cast<String, Object?>()
      : const <String, Object?>{};
  final result = {
    'id': sid(j['commentId']),
    'text': '${j['content'] ?? ''}',
    'user': {
      'id': sid(user['userId']),
      'name': '${user['nickname'] ?? ''}',
      'imageUrl': image(user['avatarUrl']),
    },
    'time': j['time'] is num ? (j['time'] as num).toInt() : 0,
    'likes': j['likedCount'] is num ? (j['likedCount'] as num).toInt() : 0,
    'liked': j['liked'] == true,
  };
  if (replied.isNotEmpty) {
    final ru = replied['user'] is Map
        ? (replied['user'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    result['replyTo'] = {
      'id': sid(replied['beRepliedCommentId']),
      'user': {'name': '${ru['nickname'] ?? ''}'},
      'text': '${replied['content'] ?? ''}',
    };
  }
  return result;
}

/// /playlist/detail 的 trackIds → [{id, added}]；缺歌单 id 时返回 null。
List<({String id, String added})>? playlistEntryList(Object? p) {
  final j = p is Map ? p.cast<String, Object?>() : null;
  if (j == null) return null;
  final ids = j['trackIds'];
  if (ids is! List) return null;
  return [
    for (final x in ids)
      if (x is Map) (id: sid(x['id']), added: timestamp(x['at'])),
  ];
}

/// 云盘歌单封面尺寸化（p*.music.126.net 追加 ?param=WxH 省流量）。
String sizedCover(Object? u, [int size = 512]) {
  final url = image(u).split('?').first;
  if (RegExp(r'\.music\.126\.net/').hasMatch(url)) {
    return '$url?param=${size}y$size';
  }
  return url;
}
