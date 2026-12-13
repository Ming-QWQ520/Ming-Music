// 网易云音乐原生数据源（musicapi.mingqwq.top 直连）。
//
// 完整移植自原内置网易云源插件（index.js），把插件的 eapi 私有协议全部替换为
// 与 Android 端一致的 NeteaseCloudMusicAPI Enhanced REST 端点；对外行为与
// 插件时代保持一致：相同的 op 面、相同的模型协议（rawOps），宿主的 SWR 磁盘
// 缓存、乐观更新与解码管线无需任何改动。
//
// 与插件不同的三点：
//  - 不再经 QuickJS 沙箱，直接在应用进程内运行（无 MCP / 无遥测 / 无插件安装）；
//  - 登录态/收藏种子数据持久化在 support 目录的 netease-storage.json；
//  - 传输层 cookie 语义与 Android 端逐字对齐（cookie 参数透传 + timestamp 防缓存）。

library;

import 'dart:async';
import 'dart:io';

import '../music/models.dart' as m;
import '../music/source.dart';
import '../system.dart' show openExternal;
import 'netease_client.dart' as api;
import 'netease_mapping.dart' as map;

const int _page = 50;
const int _commentPage = 20;
const int _detailBatch = 500;
const int _likedTtlMs = 30 * 1000;
const int _likedPageTtlMs = 5 * 60 * 1000;

/// 心动模式电台 id（接着当前歌曲继续推荐）。
const String heartbeatStation = 'heartbeat';

/// 私人漫游（客户端的私人 FM）。
const String roamStation = 'roam';

/// 私人雷达歌单：官方的个性化雷达入口。
const String _personalRadar = '3136952023';

/// 「云音乐官方歌单」账号：官方歌单和雷达歌单都在这里。
const String _officialOwner = '1463586082';

/// 音质档位：YPM 档位名 → /song/url/v1 level。
const Map<String, String> _levels = {
  'hires': 'hires',
  'lossless': 'lossless',
  'high': 'exhigh',
  'standard': 'standard',
};

/// 歌单广场顶部常用分类。
const List<String> _square = [
  '推荐',
  '官方',
  '精品',
  '华语',
  '流行',
  '摇滚',
  '民谣',
  '电子',
  '轻音乐',
];

/// 风格频道：显示名 → 歌单分类（客户端里的风格页，接口没公开，用同名分类代替）。
const List<(String, String)> _styles = [
  ('欧美', '欧美'),
  ('情歌', '浪漫'),
  ('出行', '旅行'),
  ('R&B', 'R&B/Soul'),
  ('放松', '放松'),
  ('驾车', '驾车'),
  ('摇滚', '摇滚'),
  ('跑步', '运动'),
  ('说唱', '说唱'),
  ('电音', '电子'),
  ('OST', '影视原声'),
  ('舞蹈', '舞曲'),
  ('乡村乐', '乡村'),
  ('经典', '经典'),
  ('粤语', '粤语'),
  ('K-Pop', '韩语'),
  ('日语', '日语'),
  ('游戏', '游戏'),
  ('轻音乐', '轻音乐'),
  ('二次元', 'ACG'),
  ('古典', '古典'),
  ('儿歌', '儿童'),
  ('爵士', '爵士'),
  ('民谣', '民谣'),
  ('拉丁', '拉丁'),
  ('国风', '古风'),
  ('蓝调', '蓝调'),
  ('乐器', '器乐'),
  ('华语', '华语'),
  ('专注', '学习'),
];

/// 发现页顶部分类卡：精选、歌单广场、排行榜、我的云盘，后面是风格频道。
List<(String, String)> get _tabs => [
  ('精选', 'feature'),
  ('歌单广场', 'square'),
  ('排行榜', 'chart'),
  ('我的云盘', 'cloud'),
  ..._styles.map((s) => (s.$1, 'style:${s.$1}')),
];

/// 扫码提示：QR 内容 + 说明文字。
typedef SignInPromptCallback = void Function(String qr, String text);

/// 收藏快照：entries 按收藏时间倒序，known 是详情缓存。
typedef _LikedSnapshot = ({
  List<({String id, String added})> entries,
  Map<String, Map<String, Object?>> known,
});

class NeteaseSource extends Source {
  NeteaseSource({required this.storage})
    : client = api.NeteaseClient(storage: storage);

  /// 独立 JSON 存储（cookies / likedIds / settings …）。
  final api.NeteaseStorage storage;
  final api.NeteaseClient client;

  /// 宿主接线的扫码提示回调（对应插件的 host.signInPrompt）。
  SignInPromptCallback? onPrompt;

  /// 宿主接线的取消检测（用户关闭扫码窗后，轮询循环立即结束）。
  bool Function()? isCancelled;

  /// 会话/收藏缓存失效时通知宿主（拉新红心态等）。
  void Function()? onSessionChanged;

  @override
  m.SourceInfo get info => m.SourceInfo(
    id: 'netease',
    name: '网易云音乐',
    version: '1.0.0',
    settings: const [
      m.Setting(
        key: 'quality',
        label: '音质',
        type: 'select',
        defaultValue: '',
        help: '优先使用所选音质，不可用时自动降低',
        options: [
          m.SettingOption(value: '', label: '跟随播放器'),
          m.SettingOption(value: 'standard', label: '标准'),
          m.SettingOption(value: 'high', label: '极高'),
          m.SettingOption(value: 'lossless', label: '无损'),
          m.SettingOption(value: 'hires', label: 'Hi-Res'),
        ],
      ),
      m.Setting(key: 'hideLyricTranslation', label: '隐藏歌词翻译', type: 'boolean'),
    ],
    searchKinds: const [
      m.SearchKind.tracks,
      m.SearchKind.albums,
      m.SearchKind.artists,
      m.SearchKind.playlists,
    ],
  );

  @override
  Set<String> get ops => const {
    'account',
    'signIn',
    'signOut',
    'profile',
    'home',
    'browse',
    'search',
    'suggest',
    'hotSearches',
    'liked',
    'isLiked',
    'like',
    'scrobble',
    'album',
    'artist',
    'saveAlbum',
    'savedAlbums',
    'playlists',
    'playlist',
    'addToPlaylist',
    'removeFromPlaylist',
    'createPlaylist',
    'renamePlaylist',
    'savePlaylist',
    'deletePlaylist',
    'lyrics',
    'stream',
    'similar',
    'recent',
    'station',
    'comments',
    'postComment',
    'likeComment',
    'trackMenu',
    'menuAction',
  };

  @override
  bool get rawOps => true;

  String get _id => info.id;

  String get currentUserId {
    final a = storage.get('account');
    return a is Map ? map.sid(a['id']) : '';
  }

  bool get hasSession => client.hasSession;

  // ───── Settings ─────

  @override
  String setting(String key) => '${storage.get('settings/$key') ?? ''}';

  @override
  Future<void> setSetting(String key, String value) async {
    storage.set('settings/$key', value.isEmpty ? null : value);
  }

  // ───── 账号 ─────

  /// 校验当前会话并把账号写进存储；网络错误保留会话，只有确实过期才清掉。
  Future<m.Account> _verify() async {
    final res = await client.getJson('/login/status', const {});
    final data = res['data'] is Map
        ? (res['data'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final profile = data['profile'] is Map
        ? (data['profile'] as Map).cast<String, Object?>()
        : null;
    final userId = profile == null ? '' : map.sid(profile['userId']);
    if (userId.isEmpty || !hasSession) {
      throw const api.NeteaseApiException(
        SourceErrorKind.signIn,
        '无法确认网易云账号，请重新登录',
      );
    }
    final account = {
      'id': userId,
      'name': '${profile!['nickname'] ?? '网易云用户'}',
      'imageUrl': map.image(profile['avatarUrl']),
    };
    final old = storage.get('account');
    if (old is! Map || map.sid(old['id']) != userId) {
      storage
        ..remove('likedIds')
        ..remove('likedAt')
        ..remove('likedListId')
        ..remove('likedCover');
    }
    storage.set('account', account);
    return m.Account.fromJson(account.cast<String, dynamic>());
  }

  @override
  Future<m.Account?> account() async {
    if (!hasSession) return null;
    try {
      return await _verify();
    } on api.NeteaseApiException catch (e) {
      if (e.kind != SourceErrorKind.signIn) rethrow;
      _resetSession();
      return null;
    }
  }

  void _resetSession() {
    client.resetSession();
    _likedCache = null;
    _likedListIdCache = null;
    onSessionChanged?.call();
  }

  @override
  Future<m.Account> signIn() => _qrSignIn();

  /// 扫码登录：/login/qr/key → 轮询 /login/qr/check（800 换码 / 801 等待 /
  /// 802 已扫 / 803 成功带 cookie）。生成新二维码时保留原会话；用户取消或
  /// 网络失败不登出已有账号。
  Future<m.Account> _qrSignIn() async {
    final epoch = storage.get('sessionEpoch');
    final deadline = DateTime.now().add(const Duration(minutes: 8));
    void alive() {
      if (isCancelled?.call() ?? false) {
        throw const api.NeteaseApiException(
          SourceErrorKind.signIn,
          '扫码登录已取消，请重新点击登录',
        );
      }
      if (storage.get('sessionEpoch') != epoch) {
        throw const api.NeteaseApiException(
          SourceErrorKind.signIn,
          '登录状态已变化，请重新扫码',
        );
      }
      if (DateTime.now().isAfter(deadline)) {
        throw const api.NeteaseApiException(
          SourceErrorKind.signIn,
          '扫码登录超时，请重新点击登录',
        );
      }
    }

    Future<Map<String, Object?>> request(
      String path,
      Map<String, Object> params,
    ) async {
      var retry = 0;
      while (true) {
        alive();
        try {
          final res = await client.getJson(
            path,
            params,
            throwOnCode: false,
            anonymous: true,
          );
          alive();
          return res;
        } on api.NeteaseApiException catch (e) {
          alive();
          if (!e.retryable || retry >= 2) rethrow;
          retry++;
          onPrompt?.call('', '网络暂时不稳定，正在重试…');
          await Future<void>.delayed(Duration(milliseconds: 1500 * retry));
        }
      }
    }

    while (DateTime.now().isBefore(deadline)) {
      alive();
      onPrompt?.call('', '正在获取新的登录二维码…');
      final keyRes = await request('/login/qr/key', const {});
      final data = keyRes['data'] is Map
          ? (keyRes['data'] as Map).cast<String, Object?>()
          : const <String, Object?>{};
      final key = map.sid(data['unikey']);
      if (key.isEmpty) {
        throw const api.NeteaseApiException(
          SourceErrorKind.failed,
          '网易云未返回登录二维码，请稍后重试',
        );
      }
      // 官方二维码内容（与客户端扫的码一致）。
      final qr = 'https://music.163.com/login?codekey=$key';
      final created = DateTime.now();
      onPrompt?.call(qr, '请用网易云音乐 App 扫码，并在手机上确认登录');
      // 即使服务端一直返回等待状态，也提前轮换，避免展示已失效的旧码。
      var refreshKey = false;
      while (!refreshKey &&
          DateTime.now().difference(created) < const Duration(seconds: 120)) {
        await Future<void>.delayed(const Duration(milliseconds: 1800));
        alive();
        final res = await request('/login/qr/check', {'key': key});
        final code = (res['code'] as num?)?.toInt() ?? 0;
        if (code == 800) {
          onPrompt?.call('', '二维码已过期，正在刷新…');
          await Future<void>.delayed(const Duration(seconds: 2));
          alive();
          refreshKey = true;
        } else if (code == 801) {
          onPrompt?.call(qr, '请用网易云音乐 App 扫码，并在手机上确认登录');
        } else if (code == 802) {
          onPrompt?.call(qr, '已扫码，请在手机上确认登录');
        } else if (code == 803) {
          client.setUserCookie('${res['cookie'] ?? ''}');
          final account = await _verify();
          alive();
          return account;
        } else {
          throw const api.NeteaseApiException(
            SourceErrorKind.failed,
            '网易云暂时无法完成扫码登录，请稍后重试',
          );
        }
      }
    }
    throw const api.NeteaseApiException(
      SourceErrorKind.signIn,
      '扫码登录超时，请重新点击登录',
    );
  }

  @override
  Future<void> signOut() async {
    // 仅退出本应用，避免使用户官方客户端的登录失效。
    _resetSession();
  }

  // ───── 档案 ─────

  @override
  Future<m.Profile> profile() async {
    final uid = currentUserId;
    if (uid.isEmpty) {
      throw const api.NeteaseApiException(SourceErrorKind.signIn, '请先登录网易云音乐');
    }
    final detail = await client.getJson('/user/detail', {'uid': uid});
    final profile = detail['profile'] is Map
        ? (detail['profile'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    // 听歌排行（最近一周）；失败静默为空。
    var topTitle = '';
    var topTracks = <({m.Track track, int plays})>[];
    try {
      final rec = await client.getJson('/user/record', {'uid': uid, 'type': 1});
      final list = rec['list'] is List ? rec['list'] as List : const [];
      topTitle = '本周最常听';
      topTracks = [
        for (final x in list.take(10))
          if (x is Map && x['song'] is Map)
            (
              track: trackFromJson(map.track(x['song'])),
              plays: (x['playCount'] as num?)?.toInt() ?? 0,
            ),
      ];
    } on api.NeteaseApiException {
      // 网络错误时档案仍可展示
    }
    final own = [
      for (final p in await playlists())
        if (p.mine) p,
    ];
    final level = detail['level'];
    return m.Profile(
      name: '${profile['nickname'] ?? '网易云用户'}',
      imageUrl: map.image(profile['avatarUrl']),
      signature: '${profile['signature'] ?? ''}',
      badges: [
        if (level is num) 'Lv.${level.toInt()}',
        if ('${detail['vipType'] ?? 0}' == '11') '黑胶VIP',
      ],
      facts: [
        (label: '关注', value: '${(profile['follows'] as num?)?.toInt() ?? 0}'),
        (label: '粉丝', value: '${(profile['followeds'] as num?)?.toInt() ?? 0}'),
        (
          label: '动态',
          value: '${(profile['eventCount'] as num?)?.toInt() ?? 0}',
        ),
      ],
      stats: [
        m.ProfileStat(
          label: '听过的歌',
          value: (profile['listenSongs'] as num?)?.toInt() ?? 0,
          unit: '首',
        ),
        m.ProfileStat(label: '创建歌单', value: own.length, unit: '个'),
      ],
      topArtists: const [],
      topTitle: topTitle,
      topTracks: topTracks,
      playlists: own,
    );
  }

  // ───── 搜索 ─────

  static const _searchTypes = {
    m.SearchKind.tracks: 1,
    m.SearchKind.albums: 10,
    m.SearchKind.artists: 100,
    m.SearchKind.playlists: 1000,
  };

  static const _searchFields = {
    m.SearchKind.tracks: ('songs', 'songCount'),
    m.SearchKind.albums: ('albums', 'albumCount'),
    m.SearchKind.artists: ('artists', 'artistCount'),
    m.SearchKind.playlists: ('playlists', 'playlistCount'),
  };

  Future<Map<String, Object?>> _searchJson(
    String query,
    m.SearchKind kind,
    int offset,
  ) async {
    final type = _searchTypes[kind];
    if (type == null) {
      throw const api.NeteaseApiException(
        SourceErrorKind.unsupported,
        '不支持这种搜索类型',
      );
    }
    final q = query.trim();
    if (q.isEmpty) return {kind.name: <Object?>[], 'more': false};
    final j = await client.getJson('/cloudsearch', {
      'keywords': q,
      'type': type,
      'limit': _page,
      'offset': offset < 0 ? 0 : offset,
    });
    final r = j['result'] is Map
        ? (j['result'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final (field, countField) = _searchFields[kind]!;
    final items = r[field] is List ? r[field] as List : const [];
    final mapped = <Map<String, Object?>>[
      for (final x in items)
        switch (kind) {
          m.SearchKind.tracks => map.track(x),
          m.SearchKind.albums => map.album(x),
          m.SearchKind.artists => map.artist(x),
          _ => map.playlist(x, currentUserId),
        },
    ];
    final total = r[countField];
    return {
      kind.name: mapped,
      'more': total is num
          ? (offset < 0 ? 0 : offset) + items.length < total
          : r['hasMore'] == true,
      if (total is num) 'total': total,
    };
  }

  @override
  Future<m.SearchResult> search(
    String query,
    m.SearchKind kind, {
    int offset = 0,
  }) async {
    final j = await _searchJson(query, kind, offset);
    return m.SearchResult.fromJson(j.cast<String, dynamic>());
  }

  @override
  Future<List<String>> suggest(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final j = await client.getJson('/search/suggest', {'keywords': q});
    final r = j['result'] is Map
        ? (j['result'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    String name(Object? x) => x is Map ? '${x['name'] ?? ''}' : '';
    final out = <String>{};
    for (final list in [r['songs'], r['artists'], r['albums']]) {
      if (list is! List) continue;
      for (final x in list) {
        final n = name(x);
        if (n.isNotEmpty) out.add(n);
      }
    }
    return out.take(10).toList();
  }

  @override
  Future<List<m.HotSearch>> hotSearches() async {
    final j = await client.getJson('/search/hot/detail', const {});
    final data = j['data'] is List ? j['data'] as List : const [];
    return [
      for (final x in data)
        if (x is Map)
          m.HotSearch(
            '${x['searchWord'] ?? x['word'] ?? ''}',
            '${x['content'] ?? ''}',
          ),
    ];
  }

  // ───── 歌曲详情 ─────

  /// 批量补全歌曲详情（专辑封面 / 可播性）；分块请求。
  Future<List<Map<String, Object?>>> details(List<String> ids) async {
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < ids.length; i += _detailBatch) {
      final batch = ids.sublist(i, (i + _detailBatch).clamp(0, ids.length));
      final j = await client.getJson('/song/detail', {'ids': batch.join(',')});
      final privileges = <String, Map<String, Object?>>{};
      for (final x
          in j['privileges'] is List ? j['privileges'] as List : const []) {
        if (x is Map) privileges[map.sid(x['id'])] = x.cast<String, Object?>();
      }
      final songs = <String, Map<String, Object?>>{};
      for (final x in j['songs'] is List ? j['songs'] as List : const []) {
        if (x is Map) {
          final id = map.sid(x['id']);
          songs[id] = map.track(x, privileges[id]);
        }
      }
      for (final id in batch) {
        final s = songs[id];
        out.add(s ?? {'id': id, 'name': '歌曲暂不可用', 'unavailable': true});
      }
    }
    return out;
  }

  m.Track trackFromJson(Map<String, Object?> j) =>
      m.Track.fromJson(j.cast<String, dynamic>()).withSource(_id);

  // ───── 专辑 / 歌手 ─────

  Map<String, Object?> _privilegeOf(Map<String, Object?> j, String id) {
    for (final x
        in j['privileges'] is List ? j['privileges'] as List : const []) {
      if (x is Map && map.sid(x['id']) == id) {
        return x.cast<String, Object?>();
      }
    }
    return const <String, Object?>{};
  }

  @override
  Future<m.AlbumPage> album(String id) async {
    final j = await client.getJson('/album', {'id': id});
    final a = map.album(j['album']);
    final tracks = <m.Track>[];
    for (final x in j['songs'] is List ? j['songs'] as List : const []) {
      if (x is! Map) continue;
      final t = {
        ...map.track(x, _privilegeOf(j, map.sid(x['id']))),
        'album': a,
      };
      tracks.add(trackFromJson(t));
    }
    return m.AlbumPage(
      album: m.Album.fromJson(a.cast<String, dynamic>()),
      tracks: tracks,
    );
  }

  @override
  Future<m.ArtistPage> artist(String id) async {
    final results = await Future.wait([
      client.getJson('/artists', {'id': id}),
      client.getJson('/artist/album', {'id': id, 'limit': 100, 'offset': 0}),
    ]);
    final j = results[0];
    final albumsJ = results[1];
    final a = j['artist'] is Map
        ? (j['artist'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    // /artist/detail 有更完整的封面与简介。
    Map<String, Object?> detail;
    try {
      final d = await client.getJson('/artist/detail', {'id': id});
      detail = d['data'] is Map && (d['data'] as Map)['artist'] is Map
          ? ((d['data'] as Map)['artist'] as Map).cast<String, Object?>()
          : const <String, Object?>{};
    } on api.NeteaseApiException {
      detail = const <String, Object?>{};
    }
    final artistJson = map.artist({
      'id': a['id'] ?? id,
      'name': a['name'],
      'picUrl':
          detail['cover'] ?? detail['picUrl'] ?? a['picUrl'] ?? a['img1v1Url'],
    });
    // 相似歌手（需登录；失败静默为空）。
    final related = <m.Artist>[];
    try {
      final s = await client.getJson('/simi/artist', {'id': id});
      for (final x in s['artists'] is List ? s['artists'] as List : const []) {
        if (x is Map) {
          related.add(m.Artist.fromJson(map.artist(x).cast<String, dynamic>()));
        }
      }
    } on api.NeteaseApiException {
      // 未登录时没有相似歌手
    }
    return m.ArtistPage(
      artist: m.Artist.fromJson(artistJson.cast<String, dynamic>()),
      tracks: [
        for (final x
            in j['hotSongs'] is List ? j['hotSongs'] as List : const [])
          if (x is Map) trackFromJson(map.track(x)),
      ],
      albums: [
        for (final x
            in albumsJ['hotAlbums'] is List
                ? albumsJ['hotAlbums'] as List
                : const [])
          if (x is Map) m.Album.fromJson(map.album(x).cast<String, dynamic>()),
      ],
      related: related,
    );
  }

  @override
  Future<List<m.Album>> savedAlbums({int offset = 0}) async {
    final raw = await _savedAlbumsRaw(offset < 0 ? 0 : offset);
    return [for (final a in raw) m.Album.fromJson(a.cast<String, dynamic>())];
  }

  Future<List<Map<String, Object?>>> _savedAlbumsRaw(int offset) async {
    final j = await client.getJson('/album/sublist', {
      'limit': _page,
      'offset': offset,
    });
    final data = j['data'] is List ? j['data'] as List : const [];
    return [
      for (final x in data)
        if (x is Map) {...map.album(x), 'saved': true},
    ];
  }

  @override
  Future<void> saveAlbum(String id, bool on) =>
      client.getJson('/album/sub', {'id': id, 't': on ? '1' : '0'});

  // ───── 用户歌单 ─────

  /// /user/playlist 原始条目（需要 updateTime / specialType 等原始字段）。
  Future<List<Map<String, Object?>>> _rawUserPlaylists(String uid) async {
    final out = <Map<String, Object?>>[];
    for (var offset = 0; offset < 10000; offset += 1000) {
      final j = await client.getJson('/user/playlist', {
        'uid': uid,
        'limit': 1000,
        'offset': offset,
      });
      final items = j['playlist'] is List ? j['playlist'] as List : const [];
      for (final x in items) {
        if (x is Map) out.add(x.cast<String, Object?>());
      }
      if (j['more'] != true || items.isEmpty) return out;
    }
    return out;
  }

  /// 「我喜欢的音乐」固定是 specialType 5；自己的歌单列表里 creator 就是本人，
  /// 接口偶尔不返回 creator。
  bool _isLikedPlaylist(Map<String, Object?> j, String userId) {
    if (map.sid(j['specialType']) != '5') return false;
    final creator = j['creator'] is Map
        ? (j['creator'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final creatorId = map.sid(creator['userId']);
    return userId.isEmpty || creatorId.isEmpty || creatorId == userId;
  }

  /// 映射后的用户歌单（模型协议 JSON）。
  Future<List<Map<String, Object?>>> _mappedUserPlaylists(String uid) async {
    final raw = await _rawUserPlaylists(uid);
    if (raw.length > 10000) {
      throw const api.NeteaseApiException(
        SourceErrorKind.unsupported,
        '账号歌单数量超过当前支持范围',
      );
    }
    return [for (final x in raw) map.playlist(x, uid)];
  }

  Future<m.Account> _requireAccount() {
    final a = storage.get('account');
    if (!hasSession || a is! Map) {
      throw const api.NeteaseApiException(SourceErrorKind.signIn, '请先登录网易云音乐');
    }
    return Future.value(m.Account.fromJson(a.cast<String, dynamic>()));
  }

  @override
  Future<List<m.Playlist>> playlists() async {
    final user = await _requireAccount();
    final list = await _mappedUserPlaylists(user.id);
    // 记住红心歌单编号与封面，首页/红心页省一次查找。
    for (final p in list) {
      if (p['fixed'] == true) {
        storage
          ..set('likedListId', p['id'])
          ..set('likedCover', p['imageUrl']);
        break;
      }
    }
    return [
      for (final p in list) m.Playlist.fromJson(p.cast<String, dynamic>()),
    ];
  }

  // ───── 歌单详情 ─────

  Future<Map<String, Object?>> _playlistJson(String id) async {
    final j = await client.getJson('/playlist/detail', {'id': id, 'n': 1000});
    final p = j['playlist'] is Map
        ? (j['playlist'] as Map).cast<String, Object?>()
        : null;
    if (p == null) {
      throw const api.NeteaseApiException(
        SourceErrorKind.unavailable,
        '歌单不存在，或没有访问权限',
      );
    }
    final entries =
        map.playlistEntryList(p) ?? const <({String id, String added})>[];
    if (entries.length > 10000) {
      throw const api.NeteaseApiException(
        SourceErrorKind.unsupported,
        '该歌单超过一万首，暂不支持一次载入，请拆分后再打开',
      );
    }
    final known = <String, Map<String, Object?>>{};
    for (final x in p['tracks'] is List ? p['tracks'] as List : const []) {
      if (x is Map) {
        final tid = map.sid(x['id']);
        known[tid] = map.track(x, _privilegeOf(j, tid));
      }
    }
    final missing = <String>[];
    for (final e in entries) {
      if (!known.containsKey(e.id) && !missing.contains(e.id)) {
        missing.add(e.id);
      }
    }
    for (final t in await details(missing)) {
      known[map.sid(t['id'])] = t;
    }
    final tracks = entries.isNotEmpty
        ? <Map<String, Object?>>[
            for (final e in entries)
              if (known[e.id] != null) {...known[e.id]!, 'added': e.added},
          ]
        : known.values.toList();
    return {
      ...map.playlist(p, currentUserId),
      'station': heartbeatStation,
      'tracks': tracks,
      'trackCount': p['trackCount'] is num
          ? (p['trackCount'] as num).toInt()
          : tracks.length,
    };
  }

  @override
  Future<m.Playlist> playlist(String id) async =>
      m.Playlist.fromJson((await _playlistJson(id)).cast<String, dynamic>());

  @override
  Future<void> addToPlaylist(String id, List<String> trackIds) =>
      _manipulatePlaylistTracks(id, trackIds, 'add');

  @override
  Future<void> removeFromPlaylist(String id, List<String> trackIds) =>
      _manipulatePlaylistTracks(id, trackIds, 'del');

  Future<void> _manipulatePlaylistTracks(
    String playlistId,
    List<String> trackIds,
    String op,
  ) async {
    await _requireAccount();
    final ids = trackIds.toSet().toList();
    if (ids.isEmpty) return;
    final j = await client.getJson('/playlist/tracks', {
      'op': op,
      'pid': playlistId,
      'tracks': ids.join(','),
    }, throwOnCode: false);
    final body = j['body'] is Map
        ? (j['body'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final code =
        (body['code'] as num?)?.toInt() ?? (j['code'] as num?)?.toInt() ?? 200;
    if (code != 200) {
      final reason = '${body['message'] ?? body['msg'] ?? '操作失败，请稍后重试'}';
      throw api.NeteaseApiException(SourceErrorKind.failed, reason, code: code);
    }
  }

  @override
  Future<m.Playlist> createPlaylist(String name) async {
    await _requireAccount();
    final j = await client.getJson('/playlist/create', {'name': name});
    var id = map.sid(j['id']);
    if (id.isEmpty && j['playlist'] is Map) {
      id = map.sid((j['playlist'] as Map)['id']);
    }
    if (id.isEmpty || id == 'null') {
      throw const api.NeteaseApiException(
        SourceErrorKind.failed,
        '歌单创建失败，请稍后重试',
      );
    }
    return playlist(id);
  }

  @override
  Future<void> renamePlaylist(String id, String name) async {
    await _requireAccount();
    await client.getJson('/playlist/name/update', {'id': id, 'name': name});
  }

  /// 更新歌单描述（/playlist/desc/update）：与 Android 端
  /// `playlistDescUpdate` 同端点同参数。
  Future<void> updatePlaylistDesc(String id, String desc) async {
    await _requireAccount();
    await client.postJson('/playlist/desc/update', {
      'id': id,
      'desc': desc,
    });
  }

  /// 更新歌单封面（/playlist/cover/update，multipart imgFile）：与 Android
  /// 端 `playlistCoverUpdate` 同实现——query 带 id/imgSize=300/cookie，
  /// 文件走手写 multipart 部件；业务码非 200 抛失败。
  Future<void> updatePlaylistCover(String id, String imagePath) async {
    await _requireAccount();
    final file = File(imagePath);
    if (!await file.exists()) {
      throw const api.NeteaseApiException(
        SourceErrorKind.failed,
        '封面图片不存在，请重新选择',
      );
    }
    final bytes = await file.readAsBytes();
    // 文件名仅用于 multipart 头（服务端按 Content-Type 识别格式）；
    // 反斜杠路径统一按 / 切尾段（与 Android 端一致）
    final fileName = imagePath.replaceAll('\\', '/').split('/').last;
    final j = await client.postMultipart(
      '/playlist/cover/update',
      fields: {'id': id, 'imgSize': '300'},
      fileField: 'imgFile',
      fileName: fileName,
      bytes: bytes,
    );
    final code = j['code'];
    if (code is int && code != 200) {
      throw api.NeteaseApiException(
        SourceErrorKind.failed,
        '封面更新失败（$code）：请检查图片格式与大小',
        code: code,
      );
    }
  }

  /// 收藏（[on]=true）/取消收藏歌单（/playlist/subscribe）：与 Android 端
  /// `playlistSubscribe` 同端点同参数（t=1 收藏 / t=2 取消）。
  @override
  Future<void> savePlaylist(String id, bool on) async {
    await _requireAccount();
    final pid = int.tryParse(id);
    if (pid == null || pid <= 0) return;
    await client.postJson('/playlist/subscribe', {
      't': on ? '1' : '2',
      'id': '$pid',
    });
  }

  @override
  Future<void> deletePlaylist(String id) async {
    await _requireAccount();
    await client.getJson('/playlist/delete', {'id': id});
  }

  // ───── 红心 ─────

  String? _likedListIdCache;

  Future<String> _likedListId(String uid) async {
    if (_likedListIdCache != null) return _likedListIdCache!;
    final stored = map.sid(storage.get('likedListId'));
    if (stored.isNotEmpty) return _likedListIdCache = stored;
    for (final x in await _rawUserPlaylists(uid)) {
      if (_isLikedPlaylist(x, uid)) {
        final id = map.sid(x['id']);
        storage
          ..set('likedListId', id)
          ..set('likedCover', map.image(x['coverImgUrl']));
        return _likedListIdCache = id;
      }
    }
    return _likedListIdCache = '';
  }

  /// 「我喜欢的音乐」歌单封面；只在第一次需要时取一次。
  Future<String> _likedCover(String listId) async {
    final cached = map.sid(storage.get('likedCover'));
    if (cached.isNotEmpty) return cached;
    final j = await client.getJson('/playlist/detail', {'id': listId, 'n': 0});
    final p = j['playlist'] is Map
        ? (j['playlist'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final cover = map.sid(p['coverImgUrl']);
    storage.set('likedCover', cover);
    return cover;
  }

  int _atOf(({String id, String added}) e) => int.tryParse(e.added) ?? 0;

  Future<List<String>> _likedIds() async {
    final user = await _requireAccount();
    final cached = storage.get('likedIds');
    final at = (storage.get('likedAt') as num?)?.toInt() ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (cached is List && now - at < _likedTtlMs) {
      return [for (final x in cached) map.sid(x)];
    }
    final j = await client.getJson('/likelist', {'uid': user.id});
    final ids = [
      for (final x in j['ids'] is List ? j['ids'] as List : const [])
        map.sid(x),
    ];
    storage
      ..set('likedIds', ids)
      ..set('likedAt', now);
    return ids;
  }

  ({String key, int fetchedAt, _LikedSnapshot snapshot})? _likedCache;

  /// 红心快照：优先用红心歌单的 trackIds[].at（带收藏时间、倒序），
  /// 找不到红心歌单或缺曲目编号时回退到 /likelist 的 id 列表（无时间）。
  Future<_LikedSnapshot> _likedSnapshot(bool refresh) async {
    final user = await _requireAccount();
    final key = '${user.id}:${map.sid(storage.get('sessionEpoch'))}';
    final ttl = refresh ? _likedTtlMs : _likedPageTtlMs;
    final now = DateTime.now().millisecondsSinceEpoch;
    final c = _likedCache;
    if (c != null && c.key == key && now - c.fetchedAt < ttl) {
      return c.snapshot;
    }
    var entries = <({String id, String added})>[];
    var known = <String, Map<String, Object?>>{};
    final listId = await _likedListId(user.id);
    if (listId.isNotEmpty) {
      Map<String, Object?> j;
      try {
        j = await client.getJson('/playlist/detail', {'id': listId, 'n': 0});
      } on api.NeteaseApiException catch (e) {
        if (e.kind == SourceErrorKind.signIn) rethrow;
        // 缓存的歌单编号失效时清掉，下次重新查找。
        storage.remove('likedListId');
        _likedListIdCache = null;
        j = const <String, Object?>{};
      }
      final p = j['playlist'] is Map
          ? (j['playlist'] as Map).cast<String, Object?>()
          : const <String, Object?>{};
      final trackIds = map.playlistEntryList(p) ?? const [];
      if (trackIds.isNotEmpty) {
        // 接口不保证顺序，按收藏时间倒序排。
        final sorted = [...trackIds]
          ..sort((a, b) => _atOf(b).compareTo(_atOf(a)));
        entries = sorted;
        for (final x in p['tracks'] is List ? p['tracks'] as List : const []) {
          if (x is Map) {
            final tid = map.sid(x['id']);
            known[tid] = map.track(x, _privilegeOf(j, tid));
          }
        }
      } else if ((p['trackCount'] as num?)?.toInt() == 0) {
        entries = [];
      }
    }
    if (entries.isEmpty && listId.isNotEmpty) {
      // 红心歌单存在但详情里没有 trackIds：再试一次，避免误回退。
      final ids = await _likedIds();
      if (ids.isNotEmpty && _likedCache == null) {
        entries = [for (final id in ids) (id: id, added: '')];
      }
    }
    if (entries.isEmpty && listId.isEmpty) {
      // 完全找不到红心歌单时，回退到喜欢编号列表接口。
      entries = [for (final id in await _likedIds()) (id: id, added: '')];
    }
    final snapshot = (entries: entries, known: known);
    _likedCache = (key: key, fetchedAt: now, snapshot: snapshot);
    // likedIds 的短缓存跟着排序结果走，isLiked 这类查询不用重新打接口。
    storage
      ..set('likedIds', [for (final e in entries) e.id])
      ..set('likedAt', now);
    return snapshot;
  }

  @override
  Future<m.TrackPage> liked({int offset = 0}) async {
    final start = offset < 0 ? 0 : offset;
    final snapshot = await _likedSnapshot(start == 0);
    final slice = snapshot.entries.sublist(
      start,
      (start + _page).clamp(0, snapshot.entries.length),
    );
    final missing = <String>[];
    for (final e in slice) {
      if (!snapshot.known.containsKey(e.id) && !missing.contains(e.id)) {
        missing.add(e.id);
      }
    }
    for (final t in await details(missing)) {
      snapshot.known[map.sid(t['id'])] = t;
    }
    return m.TrackPage(
      tracks: [
        for (final e in slice)
          if (snapshot.known[e.id] != null)
            trackFromJson({...snapshot.known[e.id]!, 'added': e.added}),
      ],
      more: start + _page < snapshot.entries.length,
    );
  }

  @override
  Future<Map<String, bool>> isLiked(List<String> ids) async {
    if (!hasSession) return {for (final id in ids) id: false};
    final set = (await _likedIds()).toSet();
    return {for (final id in ids) id: set.contains(id)};
  }

  @override
  Future<void> like(String id, bool on) async {
    await _requireAccount();
    await client.getJson('/like', {'id': id, 'like': on ? 'true' : 'false'});
    _likedCache = null;
    storage
      ..remove('likedIds')
      ..remove('likedAt');
  }

  // ───── 听歌上报（与 Android 端对齐，由 PlayStatTracker 驱动） ─────
  //（旧版 Last.fm 阈值式 scrobble 重写已移除：播满一半/4 分钟再报与
  //  Android 开播 2.5s 打卡叠加会造成服务端重复计数；现在 /scrobble 只由
  //  开播 2.5s 打卡触发一次，听歌足迹走 /scrobble/v1。）

  /// ① 最近播放/听歌排行打卡（/scrobble）：Android 端
  /// `_reportRecentScrobble` 同端点同参数——id/sourceid 缺省回退歌曲自身
  /// id，time 为实际收听秒数。未登录或非数字曲目静默跳过，不影响播放。
  Future<void> recentScrobble(int id, int timeSec) async {
    if (id <= 0) return;
    if (!hasSession) return;
    if (timeSec <= 0) return;
    await client.getJson('/scrobble', {
      'id': '$id',
      'sourceid': '$id',
      'time': '$timeSec',
    });
  }

  /// ② 听歌时长上报（/scrobble/v1，NCBL clientlog PLV/PLD → 听歌足迹）：
  /// Android 端 `scrobbleV1` 同参数语义——0/空值字段全部省略，isAutoNext
  /// =true 才携带；手动切歌 time=实际秒数，自然播完=完整时长。
  Future<void> scrobbleV1Report({
    required int id,
    required int timeSec,
    int? sourceId,
    String? song,
    String? artist,
    int? total,
    bool isAutoNext = false,
  }) async {
    if (id <= 0) return;
    if (!hasSession) return;
    if (timeSec <= 0) return;
    await client.getJson('/scrobble/v1', {
      'id': '$id',
      'time': '$timeSec',
      if (sourceId != null && sourceId > 0) 'sourceid': '$sourceId',
      if (song != null && song.isNotEmpty) 'song': song,
      if (artist != null && artist.isNotEmpty) 'artist': artist,
      if (total != null && total > 0) 'total': '$total',
      if (isAutoNext) 'isAutoNext': 'true',
    });
  }

  // ───── 相似歌曲 / 最近播放 ─────

  @override
  Future<List<m.Track>> similar(String id) async {
    final j = await client.getJson('/simi/song', {'id': id});
    return [
      for (final x in j['songs'] is List ? j['songs'] as List : const [])
        if (x is Map) trackFromJson(map.track(x)),
    ];
  }

  @override
  Future<List<m.Track>> recent() async {
    await _requireAccount();
    final j = await client.getJson('/record/recent/song', {'limit': 50});
    final data = j['data'] is Map
        ? (j['data'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final list = data['list'] is List ? data['list'] as List : const [];
    return [
      for (final x in list)
        if (x is Map && (x['data'] is Map || x['song'] is Map))
          trackFromJson(map.track(x['data'] ?? x['song'])),
    ];
  }

  // ───── 电台 ─────

  /// 心动模式需要接着的歌（最近播放第一首，否则红心第一首）。
  Future<String> _heartbeatSeed() async {
    try {
      final played = await recent();
      if (played.isNotEmpty) return played.first.id;
    } on api.NeteaseApiException catch (e) {
      if (e.kind == SourceErrorKind.signIn) rethrow;
    }
    try {
      final ids = await _likedIds();
      if (ids.isNotEmpty) return ids.first;
    } on api.NeteaseApiException catch (e) {
      if (e.kind == SourceErrorKind.signIn) rethrow;
    }
    throw const api.NeteaseApiException(
      SourceErrorKind.unavailable,
      '心动模式需要先收藏或播放一些歌曲',
    );
  }

  @override
  Future<m.TrackPage> station(String id, {String seed = ''}) async {
    // 私人漫游：不需要 seed，翻页即换一批。
    if (id.split(':').first == roamStation) {
      await _requireAccount();
      final j = await client.getJson('/personal_fm', const {});
      final data = j['data'] is List ? j['data'] as List : const [];
      final tracks = <m.Track>[
        for (final x in data)
          if (x is Map && x['id'] != null)
            trackFromJson(map.track(x, x['privilege'])),
      ];
      if (tracks.isEmpty) {
        throw const api.NeteaseApiException(
          SourceErrorKind.unavailable,
          '私人漫游暂时没有可推荐的歌曲',
        );
      }
      return m.TrackPage(tracks: tracks, more: true);
    }
    if (id.split(':').first != heartbeatStation) {
      throw const api.NeteaseApiException(
        SourceErrorKind.unsupported,
        '不支持这个电台',
      );
    }
    final user = await _requireAccount();
    final explicit = seed.isNotEmpty;
    final start = seed.isNotEmpty ? seed : await _heartbeatSeed();
    final playlistId = await _likedListId(user.id);
    if (playlistId.isEmpty) {
      throw const api.NeteaseApiException(
        SourceErrorKind.unavailable,
        '心动模式需要先收藏或播放一些歌曲',
      );
    }
    final j = await client.getJson('/playmode/intelligence/list', {
      'songId': start,
      'type': 'fromPlayOne',
      'playlistId': playlistId,
      'startMusicId': start,
      'count': 100,
    });
    final seen = <String>{start};
    final tracks = <m.Track>[];
    // 把 seed 放在队首：宿主换队列时看到队首就是正在播放的歌，会接着播完它，
    // 播完后自然进入推荐。续批时 seed 是队列最后一首，宿主追加时按 key 去重。
    if (explicit) {
      try {
        final lead = await details([start]);
        if (lead.isNotEmpty && lead.first['unavailable'] != true) {
          tracks.add(trackFromJson(lead.first));
        }
      } on api.NeteaseApiException {
        // 补不到详情就不放队首
      }
    }
    for (final item in j['data'] is List ? j['data'] as List : const []) {
      if (item is! Map || item['songInfo'] is! Map) continue;
      final song = (item['songInfo'] as Map).cast<String, Object?>();
      final sid = map.sid(song['id']);
      if (sid.isEmpty || seen.contains(sid)) continue;
      seen.add(sid);
      tracks.add(trackFromJson(map.track(song, song['privilege'])));
    }
    if (tracks.isEmpty) {
      throw const api.NeteaseApiException(
        SourceErrorKind.unavailable,
        '心动模式暂时没有可推荐的歌曲',
      );
    }
    return m.TrackPage(tracks: tracks, more: true);
  }

  // ───── 首页 ─────

  /// 官方账号下的雷达歌单（「私人雷达/华语私人雷达…」）。
  Future<List<Map<String, Object?>>> _officialRadars() async {
    final raw = await _rawUserPlaylists(_officialOwner);
    return [
      for (final p in raw)
        if ('${p['name'] ?? ''}'.contains('雷达')) map.playlist(p, currentUserId),
    ];
  }

  Map<String, Object?> _feedPlaylist(Object? r, {bool split = false}) {
    final j = r is Map ? r.cast<String, Object?>() : const <String, Object?>{};
    final ui = j['uiElement'] is Map
        ? (j['uiElement'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final ext = j['resourceExtInfo'] is Map
        ? (j['resourceExtInfo'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final raw = _mainTitle(ui);
    final i = raw.indexOf('|');
    final (name, subtitle) = split && i > 0
        ? (raw.substring(0, i).trim(), raw.substring(i + 1).trim())
        : (raw, '');
    return {
      'id': map.sid(j['resourceId']),
      'name': name,
      'subtitle': subtitle,
      'imageUrl': map.sizedCover(_feedImage(ui)),
      'plays': (ext['playCount'] as num?)?.toInt() ?? 0,
    };
  }

  String _mainTitle(Map<String, Object?> ui) =>
      '${(ui['mainTitle'] is Map ? (ui['mainTitle'] as Map)['title'] : '') ?? ''}'
          .trim();

  Object? _feedImage(Map<String, Object?> ui) =>
      ui['image'] is Map ? (ui['image'] as Map)['imageUrl'] : '';

  Map<String, Object?>? _feedSong(Object? r) {
    final j = r is Map ? r.cast<String, Object?>() : const <String, Object?>{};
    final ext = j['resourceExtInfo'] is Map
        ? (j['resourceExtInfo'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final song = ext['songData'] ?? ext['song'];
    if (song is! Map) return null;
    final t = map.track(song, ext['songPrivilege']);
    final album = t['album'] is Map
        ? (t['album'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    if (map.sid(album['imageUrl']).isEmpty) {
      final ui = j['uiElement'] is Map
          ? (j['uiElement'] as Map).cast<String, Object?>()
          : const <String, Object?>{};
      t['album'] = {...album, 'imageUrl': map.sizedCover(_feedImage(ui))};
    }
    return t;
  }

  Iterable<Object?> _feedResources(Object? b) {
    final j = b is Map ? b.cast<String, Object?>() : const <String, Object?>{};
    final out = <Object?>[];
    for (final c
        in j['creatives'] is List ? j['creatives'] as List : const []) {
      if (c is Map) {
        final res = c['resources'];
        if (res is List) out.addAll(res);
      }
    }
    return out;
  }

  String _feedTitle(Object? b) {
    final j = b is Map ? b.cast<String, Object?>() : const <String, Object?>{};
    final sub = j['uiElement'] is Map
        ? (j['uiElement'] as Map).cast<String, Object?>()
        : const <String, Object?>{};
    return '${(sub['subTitle'] is Map ? (sub['subTitle'] as Map)['title'] : '') ?? ''}'
        .trim();
  }

  /// 榜单精选卡：/toplist/detail 返回各榜前三名曲目。
  List<Map<String, Object?>> _chartCards(List<dynamic> list, [int? limit]) {
    final withTracks = [
      for (final x in list)
        if (x is Map && x['tracks'] is List && (x['tracks'] as List).isNotEmpty)
          x,
    ];
    final picked = limit == null ? withTracks : withTracks.take(limit).toList();
    return [
      for (final x in picked)
        {
          ...map.playlist(x, currentUserId),
          'description': '${x['updateFrequency'] ?? ''}',
          'tracks': <Map<String, Object?>>[
            for (var i = 0; i < (x['tracks'] as List).length && i < 3; i++)
              if ((x['tracks'] as List)[i] is Map)
                {
                  'id': '${map.sid(x['id'])}-$i',
                  'name': '${((x['tracks'] as List)[i] as Map)['first'] ?? ''}',
                  'artists': [
                    {
                      'id': '',
                      'name':
                          '${((x['tracks'] as List)[i] as Map)['second'] ?? ''}',
                    },
                  ],
                },
          ],
        },
    ];
  }

  @override
  Future<m.Browse> home() async {
    final j = await client.getJson('/personalized', {'limit': 24});
    final personalized = <Map<String, Object?>>[
      for (final x in j['result'] is List ? j['result'] as List : const [])
        if (x is Map) map.playlist(x, currentUserId),
    ];
    final sections = <Map<String, Object?>>[];
    var featured = 0;
    if (hasSession) {
      final extra = <Map<String, Object?>>[];
      if (currentUserId.isNotEmpty) {
        try {
          final listId = await _likedListId(currentUserId);
          if (listId.isNotEmpty) {
            var cover = '';
            try {
              cover = await _likedCover(listId);
            } on Exception {
              // 封面拿不到就留空
            }
            extra.add({
              'title': '我喜欢的音乐',
              'subtitle': '从你收藏的歌曲继续',
              'playlist': listId,
              'imageUrl': cover,
            });
          }
        } on Exception {
          // 取不到就不放这一行
        }
      }
      try {
        final played = (await recent()).take(50).toList();
        if (played.isNotEmpty) {
          extra.add({
            'title': '最近播放',
            'subtitle': '接着上次的收听',
            'tracks': <Map<String, Object?>>[
              for (final t in played) _trackJsonOf(t),
            ],
          });
        }
      } on api.NeteaseApiException catch (e) {
        if (e.kind == SourceErrorKind.signIn) rethrow;
      }
      // 私人漫游：客户端首页的常驻入口。
      extra.add({
        'title': '私人漫游',
        'subtitle': '根据你的口味无限推荐',
        'station': roamStation,
      });

      final heroes = <Map<String, Object?>>[];
      var daily = false;
      try {
        final d = await client.getJson('/recommend/songs', const {});
        final data = d['data'] is Map
            ? (d['data'] as Map).cast<String, Object?>()
            : const <String, Object?>{};
        final tracks = <Map<String, Object?>>[
          for (final x
              in data['dailySongs'] is List
                  ? data['dailySongs'] as List
                  : const [])
            if (x is Map) map.track(x),
        ];
        if (tracks.isNotEmpty) {
          heroes.add({
            'title': '每日推荐',
            'subtitle': '根据你的听歌喜好更新',
            'tracks': tracks,
          });
          daily = true;
        }
      } on api.NeteaseApiException catch (e) {
        if (e.kind == SourceErrorKind.signIn) rethrow;
      }
      // 私人雷达：和客户端一样用大卡，今天的第一首做副标题。
      try {
        final radar = await client.getJson('/playlist/detail', {
          'id': _personalRadar,
          'n': 1000,
        });
        final p = radar['playlist'] is Map
            ? (radar['playlist'] as Map).cast<String, Object?>()
            : null;
        if (p != null) {
          final first =
              (p['tracks'] is List && (p['tracks'] as List).isNotEmpty)
              ? (p['tracks'] as List).first
              : null;
          heroes.add({
            'title': '私人雷达',
            'subtitle': first is Map
                ? '今天从「${first['name'] ?? ''}」听起'
                : '每天更新 35 首',
            'playlist': _personalRadar,
            'imageUrl': map.sizedCover(p['coverImgUrl']),
          });
        }
      } on Exception {
        // 雷达取不到就用推荐歌单补位
      }
      while (heroes.length < 2 && featured < personalized.length) {
        final p = personalized[featured++];
        heroes.add({
          'title': p['name'],
          'subtitle': p['owner'],
          'playlist': p['id'],
          'imageUrl': p['imageUrl'],
        });
      }
      while (heroes.length < 2 && extra.isNotEmpty) {
        heroes.add(extra.removeAt(0));
      }
      sections.add({
        'style': 'modes',
        'modes': [
          ...heroes,
          {
            'title': '心动模式',
            'subtitle': '接着当前歌曲继续推荐',
            'station': heartbeatStation,
          },
          ...extra,
        ],
      });
      if (!daily) {
        sections.add({
          'title': '每日推荐',
          'links': [
            {'title': '每日推荐歌曲', 'page': 'daily', 'subtitle': '根据你的听歌喜好更新'},
          ],
        });
      }

      // 推荐流：推荐歌单、为你推荐的歌曲、雷达歌单，顺序照客户端首页。
      var feed = const <Object?>[];
      try {
        final f = await client.getJson('/homepage/block/page', const {});
        final data = f['data'] is Map
            ? (f['data'] as Map).cast<String, Object?>()
            : const <String, Object?>{};
        feed = data['blocks'] is List ? data['blocks'] as List : const [];
      } on Exception {
        // feed 失败时退回个性化歌单
      }
      Map<String, Object?>? byCode(String code) {
        for (final b in feed) {
          if (b is Map && b['blockCode'] == code) {
            return b.cast<String, Object?>();
          }
        }
        return null;
      }

      final rcmd = byCode('HOMEPAGE_BLOCK_PLAYLIST_RCMD');
      final seen = <String>{};
      final lists =
          <Map<String, Object?>>[
            for (final r in rcmd == null ? const [] : _feedResources(rcmd))
              _feedPlaylist(r),
            ...personalized.skip(featured),
          ].where((p) {
            final id = '${p['id'] ?? ''}';
            return id.isNotEmpty && seen.add(id);
          }).toList();
      if (lists.isNotEmpty) {
        sections.add({
          'title': '推荐歌单',
          'style': 'shelf',
          'playlists': lists.take(24).toList(),
        });
      }

      final styleBlock = byCode('HOMEPAGE_BLOCK_STYLE_RCMD');
      if (styleBlock != null) {
        final raw = [for (final r in _feedResources(styleBlock)) _feedSong(r)]
            .whereType<Map<String, Object?>>()
            .toList();
        final label = _feedTitle(styleBlock).isNotEmpty
            ? _feedTitle(styleBlock)
            : '为你推荐';
        if (raw.isNotEmpty) {
          var tracks = raw;
          try {
            final hydrated = await details(
              raw.map((t) => map.sid(t['id'])).toSet().toList(),
            );
            final full = <String, Map<String, Object?>>{};
            for (final t in hydrated) {
              final name = '${t['name'] ?? ''}';
              if (name.isNotEmpty && name != '歌曲暂不可用') {
                full[map.sid(t['id'])] = t;
              }
            }
            tracks = [for (final t in raw) full[map.sid(t['id'])] ?? t];
          } on Exception {
            // 详情失败就用原始数据
          }
          sections.add({
            'title': label,
            'style': 'songs',
            'tracks': tracks.take(24).toList(),
          });
        }
      }

      final mgc = byCode('HOMEPAGE_BLOCK_MGC_PLAYLIST');
      var radars = <Map<String, Object?>>[];
      try {
        final raw = await _officialRadars();
        radars = [
          for (final p in raw)
            {
              'id': p['id'],
              'name': _splitTitle('${p['name'] ?? ''}').$1,
              'subtitle': _splitTitle('${p['name'] ?? ''}').$2,
              'imageUrl': p['imageUrl'],
              'plays': p['plays'] ?? 0,
            },
        ];
      } on Exception {
        // 官方雷达取不到就只放 feed 里的
      }
      final radarSeen = <String>{};
      final radarLists =
          <Map<String, Object?>>[
            for (final r in mgc == null ? const [] : _feedResources(mgc))
              _feedPlaylist(r, split: true),
            ...radars,
          ].where((p) {
            final id = '${p['id'] ?? ''}';
            return id.isNotEmpty && radarSeen.add(id);
          }).toList();
      if (radarLists.isNotEmpty) {
        sections.add({
          'title': (mgc != null && _feedTitle(mgc).isNotEmpty)
              ? _feedTitle(mgc)
              : '雷达歌单',
          'style': 'shelf',
          'playlists': radarLists,
        });
      }
    } else {
      sections.add({
        'title': '推荐歌单',
        'style': 'shelf',
        'playlists': personalized,
      });
    }
    // 榜单精选：客户端首页的歌单榜前几名，前三名可见。
    try {
      final tops = await client.getJson('/toplist/detail', const {});
      final list = tops['list'] is List ? tops['list'] as List : const [];
      final charts = _chartCards(list, 4);
      if (charts.isNotEmpty) {
        sections.add({'title': '榜单精选', 'style': 'charts', 'playlists': charts});
      }
    } on Exception {
      // 榜单取不到就省略
    }
    sections.add({
      'title': '发现音乐',
      'links': [
        {'title': '排行榜', 'page': 'chart'},
        {'title': '最新专辑', 'page': 'new-albums'},
        {'title': '歌单广场', 'page': 'square'},
      ],
    });
    return m.Browse(
      sections: [
        for (final s in sections) m.Section.fromJson(s.cast<String, dynamic>()),
      ],
    );
  }

  (String, String) _splitTitle(String raw) {
    final s = raw.trim();
    final i = s.indexOf('|');
    return i > 0
        ? (s.substring(0, i).trim(), s.substring(i + 1).trim())
        : (s, '');
  }

  Map<String, Object?> _trackJsonOf(m.Track t) => {
    'id': t.id,
    'name': t.name,
    'artists': [
      for (final a in t.artists) {'id': a.id, 'name': a.name},
    ],
    'album': {
      'id': t.album.id,
      'name': t.album.name,
      'imageUrl': t.album.imageUrl,
    },
    'duration': t.duration,
    'source': _id,
    if (t.unavailable) 'unavailable': true,
    if (t.added.isNotEmpty) 'added': t.added,
  };

  List<Map<String, Object>> _discoverTabs(String active) => [
    for (final (title, page) in _tabs)
      {'title': title, 'page': page, 'selected': page == active},
  ];

  // ───── 发现 ─────

  /// 精选 tab：官方歌单、最新音乐、榜单精选，和客户端「精选」一致。
  Future<m.Browse> _featureTab() async {
    final official = await _officialPicks();
    final newsongs = await _newSongs();
    final charts = await _chartCardsOfToplist(4);
    final sections = <Map<String, Object?>>[];
    if (official.isNotEmpty) {
      sections.add({'title': '官方歌单', 'style': 'shelf', 'playlists': official});
    }
    if (newsongs.isNotEmpty) {
      sections.add({'title': '最新音乐', 'style': 'songs', 'tracks': newsongs});
    }
    if (charts.isNotEmpty) {
      sections.add({'title': '排行榜', 'style': 'charts', 'playlists': charts});
    }
    return _browse(sections, active: 'feature');
  }

  /// 官方歌单按人挑的接口没公开；官方账号下播放量高的基本就是每周更新的那些。
  Future<List<Map<String, Object?>>> _officialPicks() async {
    final raw = await _rawUserPlaylists(_officialOwner);
    final picks =
        [
          for (final p in raw)
            if (!'${p['name'] ?? ''}'.contains('雷达') &&
                ((p['playCount'] as num?) ?? 0) >= 1e6)
              p,
        ]..sort(
          (a, b) => ((b['updateTime'] as num?) ?? 0).compareTo(
            (a['updateTime'] as num?) ?? 0,
          ),
        );
    return [
      for (final p in picks.take(18))
        {
          ...map.playlist(p, currentUserId),
          'subtitle': _splitTitle('${p['name'] ?? ''}').$2,
        },
    ];
  }

  /// 最新音乐（/personalized/newsong + 详情补全封面与可播性）。
  Future<List<Map<String, Object?>>> _newSongs() async {
    final j = await client.getJson('/personalized/newsong', {'limit': 24});
    final songs = <Map<String, Object?>>[
      for (final x in j['result'] is List ? j['result'] as List : const [])
        if (x is Map && x['song'] is Map)
          (x['song'] as Map).cast<String, Object?>(),
    ];
    if (songs.isEmpty) return songs;
    final full = <String, Map<String, Object?>>{};
    try {
      final ids = songs
          .map((s) => map.sid(s['id']))
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();
      for (final t in await details(ids)) {
        final name = '${t['name'] ?? ''}';
        if (name.isNotEmpty && name != '歌曲暂不可用') {
          full[map.sid(t['id'])] = t;
        }
      }
    } on Exception {
      // 详情失败就用原始数据
    }
    return [
      for (final s in songs)
        full[map.sid(s['id'])] ?? map.track(s, s['privilege']),
    ];
  }

  Future<List<Map<String, Object?>>> _chartCardsOfToplist(int? limit) async {
    final tops = await client.getJson('/toplist/detail', const {});
    return _chartCards(
      tops['list'] is List ? tops['list'] as List : const [],
      limit,
    );
  }

  /// 歌单广场：一排常用分类，后面「更多分类」按语种/风格/场景/情感/主题分组。
  Future<m.Browse> _squareTab(String cat) async {
    final List<Map<String, Object?>> lists;
    if (cat == '推荐') {
      lists = await _personalized(60);
    } else if (cat == '官方') {
      final raw = await _rawUserPlaylists(_officialOwner);
      final filtered =
          [
            for (final p in raw)
              if (!'${p['name'] ?? ''}'.contains('雷达'))
                map.playlist(p, currentUserId),
          ]..sort(
            (a, b) => ((b['plays'] as num?) ?? 0).compareTo(
              (a['plays'] as num?) ?? 0,
            ),
          );
      lists = filtered.take(60).toList();
    } else if (cat == '精品') {
      final j = await client.getJson('/top/playlist/highquality', {
        'cat': '全部',
        'limit': 60,
      });
      lists = [
        for (final x
            in j['playlists'] is List ? j['playlists'] as List : const [])
          if (x is Map) map.playlist(x, currentUserId),
      ];
    } else {
      final j = await client.getJson('/top/playlist', {
        'cat': cat,
        'order': 'hot',
        'limit': 60,
        'offset': 0,
      });
      lists = [
        for (final x
            in j['playlists'] is List ? j['playlists'] as List : const [])
          if (x is Map) map.playlist(x, currentUserId),
      ];
    }
    final row = <Map<String, Object?>>[
      for (final c in _square)
        {'title': c, 'page': 'square:$c', 'selected': c == cat},
      if (!_square.contains(cat))
        {'title': cat, 'page': 'square:$cat', 'selected': true},
    ];
    // 更多分类（/playlist/catlist 的 sub 按语种/风格/场景/情感/主题分组）。
    try {
      final cats = await client.getJson('/playlist/catlist', const {});
      final categories = cats['categories'] is Map
          ? (cats['categories'] as Map).cast<String, Object?>()
          : const <String, Object?>{};
      final groups = <Map<String, Object?>>[
        for (final e in categories.entries)
          {
            'title': '${e.value}',
            'options': <Map<String, Object?>>[
              for (final x
                  in cats['sub'] is List ? cats['sub'] as List : const [])
                if (x is Map && '${x['category']}' == e.key)
                  {'title': '${x['name']}', 'page': 'square:${x['name']}'},
            ],
          },
      ];
      if (groups.isNotEmpty) {
        row.add({'title': '更多分类', 'page': '', 'groups': groups});
      }
    } on Exception {
      // 分类目录拿不到就只有常用分类
    }
    return m.Browse(
      tabs: _tabsJson('square'),
      filters: [
        [for (final c in row) m.Choice.fromJson(c.cast<String, dynamic>())],
      ],
      sections: [
        m.Section.fromJson(<String, dynamic>{
          'title': '',
          'style': 'grid',
          'playlists': lists,
        }),
      ],
    );
  }

  Future<List<Map<String, Object?>>> _personalized(int limit) async {
    final j = await client.getJson('/personalized', {'limit': limit});
    return [
      for (final x in j['result'] is List ? j['result'] as List : const [])
        if (x is Map) map.playlist(x, currentUserId),
    ];
  }

  /// 排行榜 tab：官方榜（有前三名）+ 其余榜单网格。
  Future<m.Browse> _chartTab() async {
    final j = await client.getJson('/toplist/detail', const {});
    final list = j['list'] is List ? j['list'] as List : const [];
    final withTracks = <Map<String, Object?>>[];
    final rest = <Map<String, Object?>>[];
    for (final x in list) {
      if (x is! Map) continue;
      if (x['tracks'] is List && (x['tracks'] as List).isNotEmpty) {
        withTracks.add(x.cast<String, Object?>());
      } else {
        rest.add(x.cast<String, Object?>());
      }
    }
    final sections = <Map<String, Object?>>[];
    if (withTracks.isNotEmpty) {
      sections.add({
        'title': '官方榜',
        'style': 'charts',
        'playlists': _chartCards(withTracks),
      });
    }
    if (rest.isNotEmpty) {
      sections.add({
        'title': '更多榜单',
        'style': 'grid',
        'playlists': [
          for (final x in rest)
            {
              'id': map.sid(x['id']),
              'name': '${x['name'] ?? ''}',
              'imageUrl': map.sizedCover(x['coverImgUrl'] ?? x['picUrl']),
              'subtitle': '${x['updateFrequency'] ?? ''}',
            },
        ],
      });
    }
    return _browse(sections, active: 'chart');
  }

  /// 风格频道：精品 + 热门歌单（客户端里是单独搭的页面，用同名歌单分类代替）。
  Future<m.Browse> _styleTab(String name) async {
    final cat = _styles
        .firstWhere((s) => s.$1 == name, orElse: () => (name, name))
        .$2;
    final results = await Future.wait([
      client
          .getJson('/top/playlist/highquality', {'cat': cat, 'limit': 18})
          .then(
            (r) => [
              for (final x
                  in r['playlists'] is List ? r['playlists'] as List : const [])
                if (x is Map) map.playlist(x, currentUserId),
            ],
          ),
      client
          .getJson('/top/playlist', {
            'cat': cat,
            'order': 'hot',
            'limit': 48,
            'offset': 0,
          })
          .then(
            (r) => [
              for (final x
                  in r['playlists'] is List ? r['playlists'] as List : const [])
                if (x is Map) map.playlist(x, currentUserId),
            ],
          ),
    ]);
    final sections = <Map<String, Object?>>[];
    if ((results[0] as List).isNotEmpty) {
      sections.add({
        'title': '精品歌单',
        'style': 'shelf',
        'playlists': results[0],
      });
    }
    if ((results[1] as List).isNotEmpty) {
      sections.add({'title': '热门歌单', 'style': 'grid', 'playlists': results[1]});
    }
    return _browse(sections, active: 'style:$name');
  }

  /// 云盘页（含分页）。
  Future<m.Browse> _cloudPage(String page) async {
    await _requireAccount();
    final rawOffset = page == 'cloud' ? '0' : page.substring(6);
    if (!RegExp(r'^\d+$').hasMatch(rawOffset)) {
      throw const api.NeteaseApiException(
        SourceErrorKind.unsupported,
        '不支持这个发现页面',
      );
    }
    final offset = int.parse(rawOffset);
    final j = await client.getJson('/user/cloud', {
      'limit': _page,
      'offset': offset,
    });
    final data = j['data'] is List ? j['data'] as List : const [];
    final next = offset + data.length;
    final hasMore =
        j['hasMore'] == true ||
        j['hasMore'] == 1 ||
        ((j['count'] as num?)?.toInt() ?? 0) > next;
    final more = data.isNotEmpty && hasMore;
    final sections = <m.Section>[
      m.Section.fromJson(<String, dynamic>{
        'title': '我的云盘',
        'tracks': [
          for (final x in data)
            if (x is Map) map.cloudTrack(x),
        ],
        'empty': '云盘中还没有歌曲',
      }),
    ];
    final links = <Map<String, Object?>>[
      if (offset > 0)
        {
          'title': '上一页',
          'page': 'cloud:${offset - _page < 0 ? 0 : offset - _page}',
        },
      if (more) {'title': '下一页', 'page': 'cloud:$next'},
    ];
    if (links.isNotEmpty) {
      sections.add(m.Section.fromJson(<String, dynamic>{'links': links}));
    }
    return m.Browse(
      tabs: _tabsJson('cloud'),
      // 发现页通过 filters 翻页；保留 links 兼容旧版页面。
      filters: links.isNotEmpty
          ? [
              [
                for (final l in links)
                  m.Choice.fromJson(l.cast<String, dynamic>()),
              ],
            ]
          : const [],
      sections: sections,
    );
  }

  List<m.Choice> _tabsJson(String active) => [
    for (final t in _discoverTabs(active))
      m.Choice.fromJson(t.cast<String, dynamic>()),
  ];

  m.Browse _browse(
    List<Map<String, Object?>> sections, {
    required String active,
  }) => m.Browse(
    tabs: _tabsJson(active),
    sections: [
      for (final s in sections) m.Section.fromJson(s.cast<String, dynamic>()),
    ],
  );

  @override
  Future<m.Browse> browse(String page) async {
    // 云盘（含分页）和每日推荐保留独立页面；其余按客户端发现的 tab 结构走。
    if (page == 'cloud' || page.startsWith('cloud:')) {
      return _cloudPage(page);
    }
    if (page == 'daily') {
      await _requireAccount();
      final j = await client.getJson('/recommend/songs', const {});
      final data = j['data'] is Map
          ? (j['data'] as Map).cast<String, Object?>()
          : const <String, Object?>{};
      return m.Browse(
        sections: [
          m.Section.fromJson(<String, dynamic>{
            'tracks': [
              for (final x
                  in data['dailySongs'] is List
                      ? data['dailySongs'] as List
                      : const [])
                if (x is Map) map.track(x),
            ],
          }),
        ],
      );
    }
    if (page == 'new-albums') {
      final j = await client.getJson('/album/new', {'limit': 50});
      return m.Browse(
        sections: [
          m.Section.fromJson(<String, dynamic>{
            'style': 'grid',
            'albums': [
              for (final x
                  in j['albums'] is List ? j['albums'] as List : const [])
                if (x is Map) map.album(x),
            ],
          }),
        ],
      );
    }
    final parts = page.isEmpty ? <String>['feature'] : page.split(':');
    final tab = parts.first;
    final arg = parts.skip(1).join(':');
    return switch (tab) {
      'feature' => _featureTab(),
      'square' => _squareTab(arg.isEmpty ? '推荐' : arg),
      'chart' => _chartTab(),
      'style' => _styleTab(arg.isEmpty ? _styles.first.$1 : arg),
      _ => throw const api.NeteaseApiException(
        SourceErrorKind.unsupported,
        '不支持这个发现页面',
      ),
    };
  }

  // ───── 播放 ─────

  @override
  Future<m.AudioStream> stream(String id, {String quality = 'high'}) async {
    final order = _levels.keys.toList();
    final settingQuality = setting('quality');
    // 插件设置优先于宿主的默认档位；空设置保留原来的跟随行为。
    final selected = order.contains(settingQuality)
        ? settingQuality
        : order.contains(quality)
        ? quality
        : 'high';
    for (final candidate in order.skip(order.indexOf(selected))) {
      final level = _levels[candidate]!;
      final j = await client.getJson('/song/url/v1', {
        'id': id,
        'level': level,
      });
      final data = j['data'] is List ? j['data'] as List : const [];
      final s = data.isEmpty ? null : data.first;
      if (s is! Map) continue;
      final url = '${s['url'] ?? ''}';
      // 无完整音频时只向下尝试；登录失效、网络和验证错误原样报告。
      if (url.isEmpty ||
          !RegExp(r'^https?://', caseSensitive: false).hasMatch(url) ||
          (s['freeTrialInfo'] != null && '${s['freeTrialInfo']}' != 'null')) {
        continue;
      }
      return m.AudioStream(
        url: url.replaceFirst(
          RegExp(r'^http://', caseSensitive: false),
          'https://',
        ),
        type: '${s['type'] ?? 'mp3'}',
        quality: '${s['level'] ?? level}',
        bitRate: (s['br'] as num?)?.toInt() ?? 0,
        size: (s['size'] as num?)?.toInt() ?? 0,
      );
    }
    throw api.NeteaseApiException(
      SourceErrorKind.unavailable,
      hasSession
          ? '此歌曲需要会员、单独购买，或当前地区无版权；不会以试听片段代替完整歌曲'
          : '此歌曲需要登录或相应会员权限，请先扫码登录网易云音乐',
    );
  }

  @override
  Future<m.Lyrics> lyrics(String id) async {
    final j = await client.getJson('/lyric/new', {'id': id});
    String lrc = '';
    String translation = '';
    if (j['lrc'] is Map) lrc = '${(j['lrc'] as Map)['lyric'] ?? ''}';
    if (j['tlyric'] is Map) {
      translation = '${(j['tlyric'] as Map)['lyric'] ?? ''}';
    }
    // 云盘歌曲没有在线歌词时，取上传文件内嵌的 LYRICS 标签（部署未提供
    // /cloud/lyric 端点时静默跳过，保持无歌词）。
    if (_missingOnlineLyrics(lrc, j) && currentUserId.isNotEmpty) {
      try {
        final cloud = await client.getJson('/cloud/lyric', {
          'userId': currentUserId,
          'songId': id,
        });
        final l = cloud['lrc'];
        final embedded = l is Map ? '${l['lyric'] ?? ''}' : '';
        if (embedded.trim().isNotEmpty) {
          lrc = embedded;
          translation = cloud['tlyric'] is Map
              ? '${(cloud['tlyric'] as Map)['lyric'] ?? ''}'
              : '';
        }
      } on Exception {
        // 内嵌歌词是可选的
      }
    }
    if (setting('hideLyricTranslation') == 'true') translation = '';
    return m.Lyrics(lrc: lrc, translation: translation);
  }

  static final _lyricPlaceholder = RegExp(r'^(暂无歌词|无歌词|纯音乐|纯音乐，?请欣赏)$');

  bool _missingOnlineLyrics(String lrc, Map<String, Object?> j) {
    if (j['nolyric'] == true || j['uncollected'] == true) return true;
    final text = lrc.replaceAll(RegExp(r'\[[^\]]*\]'), '').trim();
    return text.isEmpty || _lyricPlaceholder.hasMatch(text);
  }

  // ───── 评论 ─────

  @override
  Future<m.CommentPage> comments(
    String id, {
    String sort = 'hot',
    int offset = 0,
  }) async {
    final start = offset < 0 ? 0 : offset;
    final hot = sort == 'hot';
    final j = await client.getJson('/comment/new', {
      'type': 0,
      'id': id,
      'pageSize': _commentPage,
      'pageNo': start ~/ _commentPage + 1,
      'sortType': hot ? 2 : 3,
    });
    final data = j['data'] is Map
        ? (j['data'] as Map).cast<String, Object?>()
        : j;
    final hotList = data['hotComments'];
    final list = hot
        ? (hotList is List && hotList.isNotEmpty ? hotList : data['comments'])
        : data['comments'];
    return m.CommentPage(
      comments: [
        for (final x in list is List ? list : const [])
          if (x is Map)
            m.Comment.fromJson(map.comment(x).cast<String, dynamic>()),
      ],
      total: (data['totalCount'] as num?)?.toInt() ?? 0,
      more: hot ? false : data['hasMore'] == true,
    );
  }

  @override
  Future<m.Comment?> postComment(
    String id,
    String text, {
    String replyTo = '',
  }) async {
    // 网易云评论接口风控：os=android 模拟移动端（与 Android 端同策略）。
    final j = await client.postJson('/comment', {
      't': replyTo.isEmpty ? '1' : '2',
      'type': 0,
      'id': id,
      'content': text,
      if (replyTo.isNotEmpty) 'commentId': replyTo,
      'os': 'android',
    }, throwOnCode: false);
    final code = (j['code'] as num?)?.toInt() ?? 0;
    if (code != 200) {
      throw api.NeteaseApiException(
        SourceErrorKind.failed,
        '${j['message'] ?? j['msg'] ?? '评论发送失败，请稍后重试'}',
        code: code,
      );
    }
    return null;
  }

  @override
  Future<void> likeComment(String id, String commentId, bool on) async {
    final j = await client.postJson('/comment/like', {
      'id': id,
      'cid': commentId,
      't': on ? '1' : '0',
      'type': 0,
    }, throwOnCode: false);
    final code = (j['code'] as num?)?.toInt() ?? 0;
    if (code != 200) {
      throw api.NeteaseApiException(
        SourceErrorKind.failed,
        '${j['message'] ?? j['msg'] ?? '操作失败，请稍后重试'}',
        code: code,
      );
    }
  }

  // ───── 上下文菜单 ─────

  @override
  Future<m.TrackMenu> trackMenu(m.Track track, {String playlist = ''}) async =>
      const m.TrackMenu(
        items: [
          m.MenuEntry(id: 'heartbeat', title: '从这里开始心动模式', icon: 'radio'),
          m.MenuEntry(id: 'open-netease', title: '在网易云音乐网页打开'),
        ],
      );

  @override
  Future<m.MenuResult> menuAction(
    String id,
    m.Track track, {
    String playlist = '',
  }) async {
    if (id == 'heartbeat') {
      return m.MenuResult(station: heartbeatStation, seed: track.id);
    }
    if (id != 'open-netease') {
      throw const api.NeteaseApiException(
        SourceErrorKind.unsupported,
        '未知菜单操作',
      );
    }
    openExternal('https://music.163.com/song?id=${track.id}');
    return const m.MenuResult();
  }

  // ───── Raw op 协议（宿主 SWR 磁盘缓存走这里）─────

  @override
  Future<Object?> raw(
    String op, [
    Map<String, Object?> params = const {},
    bool trackList = false,
  ]) async {
    final id = '${params['id'] ?? ''}';
    final offset = (params['offset'] as num?)?.toInt() ?? 0;
    final Object? out;
    try {
      if (op == Op.home) {
        out = _browseJson(await home());
      } else if (op == Op.browse) {
        out = _browseJson(await browse('${params['page'] ?? ''}'));
      } else if (op == Op.album) {
        out = _albumJson(await album(id));
      } else if (op == Op.artist) {
        out = _artistJson(await artist(id));
      } else if (op == Op.playlist) {
        out = await _playlistJson(id);
      } else if (op == Op.lyrics) {
        out = _lyricsJson(await lyrics(id));
      } else if (op == Op.similar) {
        out = [for (final t in await similar(id)) _trackJsonOf(t)];
      } else if (op == Op.profile) {
        out = _profileJson(await profile());
      } else if (op == Op.hotSearches) {
        out = [
          for (final h in await hotSearches()) {'word': h.word, 'hint': h.hint},
        ];
      } else if (op == Op.liked) {
        // 红心分页由 offset 承载；快照层已有节流。
        final page = await liked(offset: offset);
        out = {
          'tracks': [for (final t in page.tracks) _trackJsonOf(t)],
          'more': page.more,
        };
      } else if (op == Op.savedAlbums) {
        out = await _savedAlbumsRaw(offset);
      } else if (op == Op.playlists) {
        out = await playlistsRaw();
      } else {
        throw const SourceError(SourceErrorKind.unsupported, '该操作不受支持');
      }
    } on SourceError {
      rethrow;
    } catch (e) {
      if (e is api.NeteaseApiException) rethrow;
      throw SourceError(SourceErrorKind.failed, '$e');
    }
    if (trackList && out is List) {
      // 让宿主拿到已带 source 标记的普通曲目列表。
      return [
        for (final t in out)
          if (t is Map) {...t.cast<String, Object?>(), 'source': _id},
      ];
    }
    return out;
  }

  Future<List<Map<String, Object?>>> playlistsRaw() async {
    final user = await _requireAccount();
    return _mappedUserPlaylists(user.id);
  }

  Map<String, Object?> _browseJson(m.Browse b) => {
    'sections': [
      for (final s in b.sections)
        {
          'title': s.title,
          'subtitle': s.subtitle,
          'style': s.style,
          'tracks': [for (final t in s.tracks) _trackJsonOf(t)],
          'albums': [for (final a in s.albums) _albumToRaw(a)],
          'artists': [
            for (final a in s.artists)
              {'id': a.id, 'name': a.name, 'imageUrl': a.imageUrl},
          ],
          'playlists': [for (final p in s.playlists) _playlistToRaw(p)],
          'modes': [
            for (final mode in s.modes)
              {
                'title': mode.title,
                'subtitle': mode.subtitle,
                'note': mode.note,
                'imageUrl': mode.imageUrl,
                'tracks': [for (final t in mode.tracks) _trackJsonOf(t)],
                'playlist': mode.playlist,
                'station': mode.station,
              },
          ],
        },
    ],
    'tabs': [for (final c in b.tabs) _choiceToRaw(c)],
    'filters': [
      for (final row in b.filters) [for (final c in row) _choiceToRaw(c)],
    ],
  };

  Map<String, Object?> _choiceToRaw(m.Choice c) => {
    'title': c.title,
    'page': c.page,
    'selected': c.selected,
    'groups': [
      for (final g in c.groups)
        {
          'title': g.title,
          'options': [
            for (final o in g.options)
              {'title': o.title, 'page': o.page, 'selected': o.selected},
          ],
        },
    ],
  };

  Map<String, Object?> _albumJson(m.AlbumPage p) => {
    'album': _albumToRaw(p.album),
    'tracks': [for (final t in p.tracks) _trackJsonOf(t)],
  };

  Map<String, Object?> _artistJson(m.ArtistPage p) => {
    'artist': {
      'id': p.artist.id,
      'name': p.artist.name,
      'imageUrl': p.artist.imageUrl,
    },
    'tracks': [for (final t in p.tracks) _trackJsonOf(t)],
    'albums': [for (final a in p.albums) _albumToRaw(a)],
    'related': [
      for (final a in p.related)
        {'id': a.id, 'name': a.name, 'imageUrl': a.imageUrl},
    ],
  };

  Map<String, Object?> _lyricsJson(m.Lyrics l) => {
    'lrc': l.lrc,
    'translation': l.translation,
    'lines': const <Object?>[],
  };

  Map<String, Object?> _profileJson(m.Profile p) => {
    'name': p.name,
    'imageUrl': p.imageUrl,
    'signature': p.signature,
    'badges': p.badges,
    'facts': [
      for (final f in p.facts) {'label': f.label, 'value': f.value},
    ],
    'stats': [
      for (final s in p.stats)
        {'label': s.label, 'value': s.value, 'unit': s.unit, 'link': s.link},
    ],
    'topArtists': const <Object?>[],
    'topTitle': p.topTitle,
    'topTracks': {
      'title': p.topTitle,
      'tracks': [
        for (final t in p.topTracks)
          {'track': _trackJsonOf(t.track), 'plays': t.plays},
      ],
    },
    'playlists': [for (final pl in p.playlists) _playlistToRaw(pl)],
  };

  Map<String, Object?> _albumToRaw(m.Album a) => {
    'id': a.id,
    'name': a.name,
    'imageUrl': a.imageUrl,
    'artists': [
      for (final x in a.artists)
        {'id': x.id, 'name': x.name, 'imageUrl': x.imageUrl},
    ],
    'released': a.released,
    'saved': a.saved,
    'added': a.added,
    'kind': a.kind,
    'trackCount': a.trackCount,
    'copyright': a.copyright,
  };

  Map<String, Object?> _playlistToRaw(m.Playlist p) => {
    'id': p.id,
    'name': p.name,
    'imageUrl': p.imageUrl,
    'description': p.description,
    'owner': p.owner,
    'subtitle': p.subtitle,
    'trackCount': p.trackCount,
    'mine': p.mine,
    'saved': p.saved,
    'fixed': p.fixed,
    'tracks': [for (final t in p.tracks) _trackJsonOf(t)],
    'plays': p.plays,
  };

  @override
  Future<void> close() => Future.sync(client.close);
}
