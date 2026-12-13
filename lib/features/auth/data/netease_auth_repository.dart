/// 网易云登录 / 用户信息 API（参考 Zephyr-Music api/netease/auth.ts + user.ts）。
///
/// 登录方式：
///  - 二维码：/login/qr/key → /login/qr/create → 轮询 /login/qr/check
///    （800=过期 801=等待扫码 802=待确认 803=授权成功返回 cookie）；
///  - 手机：POST /login/cellphone（密码或验证码，/captcha/sent 发送验证码）。
///
/// cookie 经 query 参数透传给 api-enhanced（服务端转发网易云）。
library;

import '../../../core/api/netease_api.dart';

/// VIP 信息（/vip/info/v2，对齐 Zephyr useNeteaseUser.loadVipAndListenData）
class NeteaseVipInfo {
  const NeteaseVipInfo({
    required this.isVip,
    this.redVipLevel = 0,
    this.expireText = '',
  });

  final bool isVip;

  /// 黑胶 VIP 等级（红心 POV 数）
  final int redVipLevel;
  final String expireText;

  static NeteaseVipInfo? fromMap(Object? raw) {
    if (raw is! Map<String, Object?>) return null;
    final int associatorLevel =
        ((raw['associator'] as Map<String, Object?>?)?['vipLevel'] as num?)
            ?.toInt() ??
        0;
    final bool isVip = raw['isVip'] == true || associatorLevel > 0;
    if (!isVip) return null;
    final int redVipLevel = (raw['redVipLevel'] as num?)?.toInt() ?? 0;
    final Object? expire =
        (raw['associator'] as Map<String, Object?>?)?['expireTime'] ??
        (raw['musicPackage'] as Map<String, Object?>?)?['expireTime'];
    String expireText = '';
    if (expire is num && expire > 0) {
      final DateTime d = DateTime.fromMillisecondsSinceEpoch(expire.toInt());
      expireText =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }
    return NeteaseVipInfo(
      isVip: isVip,
      redVipLevel: redVipLevel,
      expireText: expireText,
    );
  }
}

/// 二维码轮询状态
enum QrStatus { idle, loading, waiting, scanned, expired, success }

/// 用户公开资料（login/status → profile，对齐 Zephyr getCachedUser）
class NeteaseProfile {
  const NeteaseProfile({
    required this.userId,
    required this.nickname,
    required this.avatarUrl,
    this.signature = '',
    this.backgroundUrl = '',
    this.vipType = 0,
  });

  final int userId;
  final String nickname;
  final String avatarUrl;
  final String signature;
  final String backgroundUrl;

  /// vipType > 0 为 VIP
  final int vipType;

  bool get isVip => vipType > 0;

  /// 本地资料缓存用（离线恢复登录态）
  Map<String, Object?> toMap() => <String, Object?>{
    'userId': userId,
    'nickname': nickname,
    'avatarUrl': avatarUrl,
    'signature': signature,
    'backgroundUrl': backgroundUrl,
    'vipType': vipType,
  };

  static NeteaseProfile? fromMap(Object? raw, {Object? account}) {
    if (raw is! Map<String, Object?>) return null;
    // userId 兜底 account.id（对齐 Zephyr：p.userId || res.account?.id）
    int userId = (raw['userId'] as num?)?.toInt() ?? 0;
    if (userId == 0 && account is Map<String, Object?>) {
      userId = (account['id'] as num?)?.toInt() ?? 0;
    }
    if (userId == 0) return null;
    return NeteaseProfile(
      userId: userId,
      nickname: (raw['nickname'] as String?)?.isNotEmpty == true
          ? raw['nickname']! as String
          : '网易云用户',
      avatarUrl: normalizeNeteaseUrl(raw['avatarUrl'] as String?),
      signature: (raw['signature'] as String?) ?? '',
      backgroundUrl: normalizeNeteaseUrl(raw['backgroundUrl'] as String?),
      vipType: (raw['vipType'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 用户等级（/user/level）
class NeteaseLevel {
  const NeteaseLevel({required this.level, required this.progress});

  final int level;

  /// 升级进度百分比 0-100（服务端返回 0-1 小数时自动 ×100）
  final int progress;

  static NeteaseLevel? fromMap(Object? raw) {
    if (raw is! Map<String, Object?>) return null;
    final int? level = (raw['level'] as num?)?.toInt();
    if (level == null) return null;
    final double p = (raw['progress'] as num?)?.toDouble() ?? 0;
    // 对齐 Zephyr：progress 为 0~1 小数需 ×100；部分版本直接返回 0~100
    final int percent = p > 0 && p <= 1 ? (p * 100).round() : p.round();
    return NeteaseLevel(level: level, progress: percent.clamp(0, 100));
  }
}

/// 收藏的专辑（/album/sublist 列表项，唱片架数据源）。
class NeteaseUserAlbum {
  const NeteaseUserAlbum({
    required this.id,
    required this.name,
    required this.artist,
    required this.coverUrl,
    this.year = 0,
    this.size = 0,
  });

  final int id;
  final String name;
  final String artist;
  final String coverUrl;

  /// 发行年份（publishTime 毫秒时间戳取年；未知为 0）
  final int year;

  /// 曲目数
  final int size;

  static NeteaseUserAlbum fromMap(Map<String, Object?> j) {
    final Object? artists = j['artists'] ?? j['artist'];
    String artist = '';
    if (artists is List<Object?>) {
      artist = artists
          .whereType<Map<String, Object?>>()
          .map((Map<String, Object?> a) => (a['name'] as String?) ?? '')
          .where((String s) => s.isNotEmpty)
          .join('/');
    }
    final num? publish = j['publishTime'] as num?;
    final int year = publish != null
        ? DateTime.fromMillisecondsSinceEpoch(publish.toInt()).year
        : 0;
    return NeteaseUserAlbum(
      id: (j['id'] as num?)?.toInt() ?? 0,
      name: (j['name'] as String?) ?? '',
      artist: artist,
      coverUrl: normalizeNeteaseUrl(
        (j['picUrl'] as String?) ?? (j['coverImgUrl'] as String?),
      ),
      year: year,
      size: (j['size'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, Object?> toCacheMap() => <String, Object?>{
    'id': id,
    'name': name,
    'artist': artist,
    'picUrl': coverUrl,
    'publishTime': year > 0 ? '$year' : '',
    'size': size,
  };
}

/// 歌单元信息（/user/playlist 列表项）
class NeteaseUserPlaylist {
  const NeteaseUserPlaylist({
    required this.id,
    required this.name,
    required this.coverUrl,
    required this.trackCount,
    this.creatorUserId = 0,
    this.playCount = 0,
    this.description = '',
  });

  final int id;
  final String name;
  final String coverUrl;
  final int trackCount;

  /// 创建者用户 id（区分「我创建的」/「我收藏的」）
  final int creatorUserId;
  final int playCount;
  final String description;

  static NeteaseUserPlaylist fromMap(Map<String, Object?> j) {
    return NeteaseUserPlaylist(
      id: (j['id'] as num?)?.toInt() ?? 0,
      name: (j['name'] as String?) ?? '',
      coverUrl: normalizeNeteaseUrl(
        (j['coverImgUrl'] as String?) ?? (j['picUrl'] as String?),
      ),
      trackCount: (j['trackCount'] as num?)?.toInt() ?? 0,
      creatorUserId: (j['userId'] as num?)?.toInt() ?? 0,
      playCount: (j['playCount'] as num?)?.toInt() ?? 0,
      description: (j['description'] as String?) ?? '',
    );
  }

  /// 本地缓存序列化（第十七批需求：我的页歌单重启直显）
  Map<String, Object?> toCacheMap() => <String, Object?>{
    'id': id,
    'name': name,
    'coverImgUrl': coverUrl,
    'trackCount': trackCount,
    'userId': creatorUserId,
    'playCount': playCount,
    'description': description,
  };

  /// 从缓存反序列化（与 toCacheMap 对成；fromMap 兼容官方 JSON 结构）
  static NeteaseUserPlaylist fromCacheMap(Map<String, Object?> j) =>
      NeteaseUserPlaylist(
        id: (j['id'] as num?)?.toInt() ?? 0,
        name: (j['name'] as String?) ?? '',
        coverUrl: (j['coverImgUrl'] as String?) ?? '',
        trackCount: (j['trackCount'] as num?)?.toInt() ?? 0,
        creatorUserId: (j['userId'] as num?)?.toInt() ?? 0,
        playCount: (j['playCount'] as num?)?.toInt() ?? 0,
        description: (j['description'] as String?) ?? '',
      );
}

/// 用户详情（/user/detail 的 profile 段，对齐 Zephyr）
class NeteaseUserDetail {
  const NeteaseUserDetail({
    this.signature = '',
    this.createDays = 0,
    this.gender = 0,
    this.province = 0,
    this.city = 0,
    this.listenSongs = 0,
  });

  final String signature;

  /// 注册至今天数（createTime 距今）
  final int createDays;

  /// 0 保密 1 男 2 女
  final int gender;
  final int province;
  final int city;

  /// 累计听歌首数
  final int listenSongs;

  static NeteaseUserDetail fromMap(Object? raw) {
    if (raw is! Map<String, Object?>) return const NeteaseUserDetail();
    final int createTimeMs = (raw['createTime'] as num?)?.toInt() ?? 0;
    final int days = createTimeMs > 0
        ? DateTime.now()
              .difference(DateTime.fromMillisecondsSinceEpoch(createTimeMs))
              .inDays
        : 0;
    return NeteaseUserDetail(
      signature: (raw['signature'] as String?) ?? '',
      createDays: days,
      gender: (raw['gender'] as num?)?.toInt() ?? 0,
      province: (raw['province'] as num?)?.toInt() ?? 0,
      city: (raw['city'] as num?)?.toInt() ?? 0,
      listenSongs: (raw['listenSongs'] as num?)?.toInt() ?? 0,
    );
  }

  String get genderLabel => switch (gender) {
    1 => '男',
    2 => '女',
    _ => '',
  };
}

/// 云贝信息（/yunbei/info）
class NeteaseYunbeiInfo {
  const NeteaseYunbeiInfo({this.balance = 0, this.signed = false});

  final int balance;
  final bool signed;

  static NeteaseYunbeiInfo fromMap(Map<String, Object?> j) {
    final Object? data = j['data'] is Map<String, Object?> ? j['data'] : j;
    final Map<String, Object?> m =
        data as Map<String, Object?>? ?? const <String, Object?>{};
    final Object? user = m['userPoint'] is Map<String, Object?>
        ? m['userPoint']
        : m;
    final Map<String, Object?> p =
        user as Map<String, Object?>? ?? const <String, Object?>{};
    return NeteaseYunbeiInfo(
      balance: (p['balance'] as num?)?.toInt() ?? 0,
      signed: (m['mobileSign'] ?? m['pcSign'] ?? p['sign']) == true,
    );
  }
}

/// VIP 成长值（/vip/growthpoint）
class NeteaseVipGrowth {
  const NeteaseVipGrowth({
    this.growthPoint = 0,
    this.level = 0,
    this.levelName = '',
  });

  final int growthPoint;
  final int level;
  final String levelName;

  static NeteaseVipGrowth fromMap(Map<String, Object?> j) {
    final Object? userLevel =
        j['userLevel'] ??
        (j['data'] is Map<String, Object?>
            ? (j['data'] as Map<String, Object?>)['userLevel']
            : null);
    final Map<String, Object?> m =
        userLevel as Map<String, Object?>? ?? const <String, Object?>{};
    return NeteaseVipGrowth(
      growthPoint: (m['growthPoint'] as num?)?.toInt() ?? 0,
      level: (m['level'] as num?)?.toInt() ?? 0,
      levelName: (m['levelName'] as String?) ?? '',
    );
  }
}

class NeteaseAuthRepository {
  NeteaseAuthRepository(this._api);

  final NeteaseApi _api;

  // ------------------------------------------------------------- QR login

  /// 生成二维码 key
  Future<String> qrKey() async {
    final Map<String, Object?> res = await _api.get(
      '/login/qr/key',
      const <String, String>{},
      throwOnCode: false,
    );
    final Map<String, Object?> payload = apiPayload(res);
    final Object? data = payload['unikey'] ?? res['unikey'];
    if (data is String && data.isNotEmpty) return data;
    throw ApiException('二维码 key 获取失败');
  }

  /// 生成二维码 base64 PNG（data:image/png;base64,...）
  Future<String> qrCreate(String key) async {
    final Map<String, Object?> res = await _api.get(
      '/login/qr/create',
      <String, String>{'key': key, 'qrimg': 'true'},
      throwOnCode: false,
    );
    final Map<String, Object?> payload = apiPayload(res);
    final String? qrimg = (payload['qrimg'] ?? res['qrimg']) as String?;
    if (qrimg == null || qrimg.isEmpty) throw ApiException('二维码生成失败');
    return qrimg;
  }

  /// 轮询扫码状态。返回 (code, message, cookie)。
  Future<(int, String, String?)> qrCheck(String key) async {
    final Map<String, Object?> res = await _api.get(
      '/login/qr/check',
      <String, String>{'key': key},
      throwOnCode: false,
    );
    final int code = (res['code'] as num?)?.toInt() ?? 0;
    final String message = (res['message'] as String?) ?? '';
    // 803 时 cookie 在顶层（qr/check 无 data 包裹）
    final String? cookie = res['cookie'] as String?;
    return (code, message, cookie);
  }

  // -------------------------------------------------------- cellphone login

  /// 手机 + 密码/验证码登录。返回 (code, message, cookie)
  Future<(int, String, String?)> loginCellphone({
    required String phone,
    String? password,
    String? countrycode,
    String? captcha,
  }) async {
    final Map<String, String> params = <String, String>{'phone': phone};
    if (password != null && password.isNotEmpty) {
      params['password'] = password;
    }
    if (countrycode != null && countrycode.isNotEmpty) {
      params['countrycode'] = countrycode;
    }
    if (captcha != null && captcha.isNotEmpty) params['captcha'] = captcha;
    final Map<String, Object?> res = await _api.post(
      '/login/cellphone',
      params,
      throwOnCode: false,
    );
    final Map<String, Object?> payload = apiPayload(res);
    final int code = (payload['code'] as num?)?.toInt() ?? 0;
    final String message =
        (payload['message'] as String?) ?? (payload['msg'] as String?) ?? '';
    final String? cookie = (payload['cookie'] ?? res['cookie']) as String?;
    return (code, message, cookie);
  }

  /// 发送验证码
  Future<void> captchaSent(String phone, {String? countrycode}) async {
    final Map<String, String> params = <String, String>{'phone': phone};
    if (countrycode != null && countrycode.isNotEmpty) {
      params['ctcode'] = countrycode;
    }
    await _api.get('/captcha/sent', params, throwOnCode: false);
  }

  // ------------------------------------------------------------ account info

  /// 当前登录状态（未登录时 profile 为 null）
  Future<NeteaseProfile?> loginStatus() async {
    final Map<String, Object?> res = await _api.get(
      '/login/status',
      const <String, String>{},
      throwOnCode: false,
    );
    final Map<String, Object?> payload = apiPayload(res);
    return NeteaseProfile.fromMap(
      payload['profile'],
      account: payload['account'],
    );
  }

  /// 退出登录（服务端注销 + 清除本地 cookie 由 provider 负责）
  Future<void> logout() async {
    try {
      await _api.get('/logout', const <String, String>{}, throwOnCode: false);
    } catch (_) {
      // 服务端注销失败不阻塞本地登出
    }
  }

  /// 用户等级
  Future<NeteaseLevel?> userLevel() async {
    final Map<String, Object?> res = await _api.get(
      '/user/level',
      const <String, String>{},
      throwOnCode: false,
    );
    return NeteaseLevel.fromMap(apiPayload(res));
  }

  /// VIP 信息（/vip/info/v2）
  Future<NeteaseVipInfo?> vipInfo() async {
    final Map<String, Object?> res = await _api.get(
      '/vip/info/v2',
      const <String, String>{},
      throwOnCode: false,
    );
    return NeteaseVipInfo.fromMap(apiPayload(res)['data'] ?? apiPayload(res));
  }

  /// 累计听歌时长（秒）
  Future<int> listenDataTotal() async {
    final Map<String, Object?> res = await _api.get(
      '/listen/data/total',
      const <String, String>{},
      throwOnCode: false,
    );
    final Map<String, Object?> payload = apiPayload(res);
    final Object? data = payload['data'];
    int seconds = 0;
    if (data is Map<String, Object?>) {
      seconds = (data['totalDuration'] as num?)?.toInt() ?? 0;
    } else {
      seconds = (payload['totalDuration'] as num?)?.toInt() ?? 0;
    }
    return seconds;
  }

  /// 用户歌单（第一个通常是「我喜欢的音乐」）
  Future<List<NeteaseUserPlaylist>> userPlaylists(int uid) async {
    final Map<String, Object?> res = await _api.get(
      '/user/playlist',
      <String, String>{'uid': '$uid', 'limit': '50', 'offset': '0'},
      throwOnCode: false,
    );
    final Map<String, Object?> payload = apiPayload(res);
    final Object? list = payload['playlist'];
    if (list is! List<Object?>) return const <NeteaseUserPlaylist>[];
    return list
        .whereType<Map<String, Object?>>()
        .map(NeteaseUserPlaylist.fromMap)
        .where((NeteaseUserPlaylist p) => p.id != 0)
        .toList(growable: false);
  }

  /// 用户收藏的专辑（/album/sublist，唱片架数据源；第四十五批新增：
  /// 与 Windows 端唱片书架/3D Coverflow 同源数据）。
  /// 分页拉取全部页（每页 50，上限 500 防御）。
  Future<List<NeteaseUserAlbum>> userAlbums(int uid) async {
    final List<NeteaseUserAlbum> all = <NeteaseUserAlbum>[];
    for (int offset = 0; offset < 500; offset += 50) {
      final Map<String, Object?> res = await _api.get(
        '/album/sublist',
        <String, String>{'uid': '$uid', 'limit': '50', 'offset': '$offset'},
        throwOnCode: false,
      );
      final Map<String, Object?> payload = apiPayload(res);
      final Object? list = payload['albums'] ?? res['albums'];
      if (list is! List<Object?>) break;
      final List<NeteaseUserAlbum> page = list
          .whereType<Map<String, Object?>>()
          .map(NeteaseUserAlbum.fromMap)
          .where((NeteaseUserAlbum a) => a.id != 0)
          .toList(growable: false);
      all.addAll(page);
      // 不满一页 = 最后一页
      if (page.length < 50) break;
    }
    return all;
  }

  // -------------------------------------------------------- profile detail

  /// 用户详情（/user/detail）：对齐 Zephyr —— 补全 signature/createTime/
  /// gender/city/province/backgroundUrl/listenSongs（login/status 之外的资料）
  Future<NeteaseUserDetail> userDetail(int uid) async {
    final Map<String, Object?> res = await _api.get(
      '/user/detail',
      <String, String>{'uid': '$uid'},
      throwOnCode: false,
    );
    return NeteaseUserDetail.fromMap(
      apiPayload(res)['profile'] ?? apiPayload(res),
    );
  }

  // -------------------------------------------------------- signin (Zephyr)

  /// 每日签到（/daily_signin，type=0 安卓端）。重复签到服务端返回 -2
  Future<int> dailySignin() async {
    final Map<String, Object?> res = await _api.get(
      '/daily_signin',
      const <String, String>{'type': '0'},
    );
    return (res['code'] as num?)?.toInt() ?? 0;
  }

  /// 云贝签到（/yunbei/sign）
  Future<int> yunbeiSign() async {
    final Map<String, Object?> res = await _api.get(
      '/yunbei/sign',
      const <String, String>{'type': '0'},
      throwOnCode: false,
    );
    return ((apiPayload(res)['code'] ?? res['code']) as num?)?.toInt() ?? 0;
  }

  /// 云贝余额与签到状态（/yunbei/info）
  Future<NeteaseYunbeiInfo> yunbeiInfo() async {
    final Map<String, Object?> res = await _api.get(
      '/yunbei/info',
      const <String, String>{},
      throwOnCode: false,
    );
    return NeteaseYunbeiInfo.fromMap(apiPayload(res));
  }

  /// VIP 乐签打卡（/vip/sign）
  Future<bool> vipSign() async {
    final Map<String, Object?> res = await _api.get(
      '/vip/sign',
      const <String, String>{},
      throwOnCode: false,
    );
    return ((apiPayload(res)['code'] ?? res['code']) as num?)?.toInt() == 200;
  }

  /// VIP 成长值（/vip/growthpoint）
  Future<NeteaseVipGrowth> vipGrowthpoint() async {
    final Map<String, Object?> res = await _api.get(
      '/vip/growthpoint',
      const <String, String>{},
      throwOnCode: false,
    );
    return NeteaseVipGrowth.fromMap(apiPayload(res));
  }

  /// VIP 可领取任务列表（/vip/tasks）
  Future<List<String>> vipTasks() async {
    final Map<String, Object?> res = await _api.get(
      '/vip/tasks',
      const <String, String>{},
      throwOnCode: false,
    );
    final Map<String, Object?> payload = apiPayload(res);
    final Object? list = payload['data'] is Map<String, Object?>
        ? (payload['data'] as Map<String, Object?>)['list']
        : payload['list'];
    if (list is! List<Object?>) return const <String>[];
    return list
        .whereType<Map<String, Object?>>()
        .map((Map<String, Object?> t) => (t['id'] ?? '').toString())
        .where((String id) => id.isNotEmpty)
        .toList(growable: false);
  }

  /// 领取 VIP 成长值（/vip/growthpoint/get?ids=）
  Future<bool> vipGrowthpointGet(String ids) async {
    final Map<String, Object?> res = await _api.get(
      '/vip/growthpoint/get',
      <String, String>{'ids': ids},
      throwOnCode: false,
    );
    return ((apiPayload(res)['code'] ?? res['code']) as num?)?.toInt() == 200;
  }

  // --------------------------------------------------------------- likes

  /// 喜欢歌曲 ID 列表
  Future<List<int>> likeList(int uid) async {
    final Map<String, Object?> res = await _api.get(
      '/likelist',
      <String, String>{'uid': '$uid'},
      throwOnCode: false,
    );
    final Map<String, Object?> payload = apiPayload(res);
    final Object? ids = payload['ids'];
    if (ids is! List<Object?>) return const <int>[];
    return ids
        .whereType<num>()
        .map((num e) => e.toInt())
        .toList(growable: false);
  }

  /// 喜欢 / 取消喜欢歌曲（需登录）
  Future<bool> likeSong(int id, {required bool like}) async {
    final Map<String, Object?> res = await _api.get('/like', <String, String>{
      'id': '$id',
      'like': like ? 'true' : 'false',
    }, throwOnCode: false);
    final Map<String, Object?> payload = apiPayload(res);
    return (payload['code'] ?? res['code']) == 200;
  }
}
