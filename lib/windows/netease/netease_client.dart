// 网易云音乐 REST 客户端（musicapi.mingqwq.top / NeteaseCloudMusicAPI Enhanced）。
//
// 与 Android 端（lib/core/api/netease_api.dart）对接同一部署、同一套端点：
//  - 游客凭证：首次请求前调用 /register/anonimous 获取游客 cookie 并持久化，
//    避免未登录时部分接口脱敏（name:null）或 301；
//  - 登录：扫码 /login/qr/key → /login/qr/create → 轮询 /login/qr/check，
//    803 时响应顶层 cookie 字段携带 MUSIC_U；
//  - 防缓存：服务端对相同 URL 有缓存，每次请求附加 timestamp；
//  - 会话失效：登录态下业务码 301/302/401 视为登录失效。
//
// 本文件是 NeteaseSource 的传输层；JSON → 模型的映射见 netease_mapping.dart。

library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../music/source.dart' show SourceError, SourceErrorKind;

/// 业务异常：直接继承 [SourceError]，宿主 `on SourceError` 的错误处理、
/// Toast 文案与重试逻辑无需任何适配；额外携带 [code] 与 [retryable]。
class NeteaseApiException extends SourceError {
  const NeteaseApiException(
    super.kind,
    super.reason, {
    this.code,
    this.retryable = false,
  });

  final int? code;

  /// 网络抖动类错误（扫码轮询等场景可重试）。
  final bool retryable;

  String get message => reason;

  @override
  String toString() => 'NeteaseApiException($code): $reason';
}

/// NeteaseSource 的可持久化键值存储（JSON 文件）。
///
/// 对应原网易云插件的 host.storage：cookies / account / likedIds /
/// likedAt / likedListId / likedCover / sessionEpoch / settings。
class NeteaseStorage {
  NeteaseStorage(this.file);

  final File file;
  Map<String, Object?>? _data;

  Map<String, Object?> _load() {
    if (_data != null) return _data!;
    try {
      final v = jsonDecode(file.readAsStringSync());
      _data = v is Map<String, Object?> ? v : <String, Object?>{};
    } catch (_) {
      _data = <String, Object?>{};
    }
    return _data!;
  }

  Object? get(String key) => _load()[key];

  void set(String key, Object? value) {
    final d = _load();
    if (value == null) {
      d.remove(key);
    } else {
      d[key] = value;
    }
    _save();
  }

  void remove(String key) {
    _load().remove(key);
    _save();
  }

  void _save() {
    try {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(jsonEncode(_load()), flush: true);
    } on FileSystemException {
      // 磁盘不可写时静默：会话仅存活于本次运行。
    }
  }
}

/// HTTP 客户端：cookie 管理（游客 + 登录）与统一 GET/POST。
class NeteaseClient {
  NeteaseClient({required this.storage, this.baseUrl = defaultBaseUrl});

  /// Android 端所用的 API 部署域名。
  static const String defaultBaseUrl = 'https://musicapi.mingqwq.top';

  /// 可测试注入。
  final String baseUrl;
  final NeteaseStorage storage;

  final _client = HttpClient()..connectionTimeout = const Duration(seconds: 10);

  /// 覆写 User-Agent：网易 CDN 对 Dart 默认 UA 风控 403（与 Android 端同策略）。
  String userAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      'Chrome/124.0.0.0 Safari/537.36';

  String? _anonCookie;
  String? _userCookie;
  bool _loadedCookies = false;

  static const Duration _timeout = Duration(seconds: 20);

  // ───── Cookie ─────

  void _loadCookies() {
    if (_loadedCookies) return;
    _loadedCookies = true;
    final jar = storage.get('cookies');
    if (jar is Map) {
      final u = jar['MUSIC_U'];
      if (u is String && u.isNotEmpty) _userCookie = _encodeJar(jar.cast());
    }
  }

  String? get userCookie {
    _loadCookies();
    return _userCookie;
  }

  bool get hasSession => userCookie != null;

  /// 当前生效 cookie（登录态优先，游客兜底）。
  Future<String> effectiveCookie() async {
    _loadCookies();
    if (_userCookie != null) return _userCookie!;
    final anon = await _anonymousCookie();
    return anon.isEmpty ? '' : anon;
  }

  Future<String> _anonymousCookie() async {
    if (_anonCookie != null) return _anonCookie!;
    // 已存储的游客 cookie 直接复用
    final stored = storage.get('anonCookie');
    if (stored is String && stored.isNotEmpty) {
      return _anonCookie = stored;
    }
    try {
      final res = await getJson(
        '/register/anonimous',
        const {},
        throwOnCode: false,
      );
      final cookie = res['cookie'];
      if (cookie is String && cookie.isNotEmpty) {
        final jar = _parseCookieHeader(cookie);
        final encoded = _encodeJar(jar);
        storage.set('anonCookie', encoded);
        return _anonCookie = encoded;
      }
    } on Exception {
      // 拿不到游客 cookie 时请求匿名接口仍可用，失败时按需再试
    }
    return _anonCookie ?? '';
  }

  /// 扫码登录成功后写入登录 cookie。
  void setUserCookie(String raw) {
    final jar = _parseCookieHeader(raw);
    final musicU = jar['MUSIC_U'];
    if (musicU == null || musicU.isEmpty) {
      throw NeteaseApiException(SourceErrorKind.signIn, '无法确认网易云账号，请重新扫码');
    }
    final encoded = _encodeJar(jar);
    _userCookie = encoded;
    _anonCookie = null;
    storage
      ..set('cookies', jar)
      ..remove('anonCookie');
  }

  /// 退出登录（仅清本地会话，不动官方客户端）。
  void resetSession() {
    _userCookie = null;
    _anonCookie = null;
    storage
      ..set('sessionEpoch', ((storage.get('sessionEpoch') as num?) ?? 0) + 1)
      ..remove('cookies')
      ..remove('account')
      ..remove('likedIds')
      ..remove('likedAt')
      ..remove('likedListId')
      ..remove('likedCover');
  }

  static Map<String, String> _parseCookieHeader(String raw) {
    final jar = <String, String>{};
    for (final part in raw.split(';')) {
      // 只取键值对形式的段，跳过 Path=/xxx、Expires=... 等属性
      final i = part.indexOf('=');
      if (i <= 0) continue;
      final k = part.substring(0, i).trim();
      final v = part.substring(i + 1).trim();
      if (k.isEmpty || v.isEmpty) continue;
      if (k.toLowerCase() == 'path' ||
          k.toLowerCase() == 'expires' ||
          k.toLowerCase() == 'max-age' ||
          k.toLowerCase() == 'domain') {
        continue;
      }
      jar[k] = v;
    }
    return jar;
  }

  static String _encodeJar(Map<String, String> jar) =>
      jar.entries.map((e) => '${e.key}=${e.value}').join('; ');

  // ───── 请求 ─────

  /// 统一 GET：自动附加 cookie 与时间戳，返回解码后的 JSON。
  ///
  /// [allowedCodes]：除 200 外视为成功的业务码（如扫码轮询的 800/801/802/803）。
  /// [throwOnCode]：false 时把业务码原样交给调用方（不抛异常）。
  Future<Map<String, Object?>> getJson(
    String path,
    Map<String, Object> params, {
    List<int> allowedCodes = const [],
    bool throwOnCode = true,
    bool anonymous = false,
  }) => _request('GET', path, params, allowedCodes, throwOnCode, anonymous);

  Future<Map<String, Object?>> postJson(
    String path,
    Map<String, Object> params, {
    List<int> allowedCodes = const [],
    bool throwOnCode = true,
  }) => _request('POST', path, params, allowedCodes, throwOnCode, false);

  /// multipart 表单 POST（歌单封面上传等二进制场景）：与 Android 端
  /// netease_api.dart `playlistCoverUpdate` 的手写 multipart 逐字节一致——
  /// [fields] 进 query（含 cookie/timestamp），文件走 [fileField] 部件。
  Future<Map<String, Object?>> postMultipart(
    String path, {
    Map<String, String> fields = const {},
    required String fileField,
    required String fileName,
    required List<int> bytes,
  }) async {
    final cookie = await effectiveCookie();
    final qs = Uri(
      queryParameters: {
        ...fields,
        if (cookie.isNotEmpty) 'cookie': cookie,
        'timestamp': '${DateTime.now().millisecondsSinceEpoch}',
      },
    ).query;
    final uri = Uri.parse('$baseUrl$path?$qs');
    final boundary =
        'ming${DateTime.now().millisecondsSinceEpoch.toRadixString(16)}';
    final req = await _client.postUrl(uri);
    req.headers.contentType = ContentType.parse(
      'multipart/form-data; boundary=$boundary',
    );
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    req.headers.set(HttpHeaders.userAgentHeader, userAgent);
    final head = StringBuffer()
      ..write('--$boundary\r\n')
      ..write('Content-Disposition: form-data; name="$fileField"; filename="')
      ..write(fileName.replaceAll('"', ''))
      ..write('"\r\n')
      ..write('Content-Type: ${imageMimeFor(fileName)}\r\n\r\n');
    req.add(utf8.encode(head.toString()));
    req.add(bytes);
    req.add(utf8.encode('\r\n--$boundary--\r\n'));
    final res = await req.close().timeout(_timeout);
    final text = await utf8.decodeStream(res);
    return _decode(text, res.statusCode, const [], true);
  }

  /// 文件名后缀 → MIME（与 Android 端 `_imageMime` 一致，缺省 jpg）。
  static String imageMimeFor(String name) {
    final e = name.toLowerCase().split('.').last;
    return switch (e) {
      'png' => 'image/png',
      'gif' => 'image/gif',
      'bmp' => 'image/bmp',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
  }

  Future<Map<String, Object?>> _request(
    String method,
    String path,
    Map<String, Object> params,
    List<int> allowedCodes,
    bool throwOnCode,
    bool anonymous,
  ) async {
    // 与 Android 端（netease_api.dart）完全一致的请求语义：
    //  - cookie 不走 Cookie 请求头，而是作为 `cookie` 参数透传给
    //    api-enhanced（GET 进 query，POST 进 form body）；
    //  - timestamp 防服务端 2 分钟缓存；
    //  - GET 参数全在 query；POST 参数全在 form body。
    final payload = <String, String>{
      for (final e in params.entries) e.key: '${e.value}',
      if (!anonymous) 'cookie': await effectiveCookie(),
      'timestamp': '${DateTime.now().millisecondsSinceEpoch}',
    };
    final qs = Uri(queryParameters: payload).query;
    final uri = method == 'GET'
        ? Uri.parse('$baseUrl$path?$qs')
        : Uri.parse('$baseUrl$path');
    var attempt = 0;
    while (true) {
      attempt++;
      try {
        final HttpClientRequest req;
        if (method == 'GET') {
          req = await _client.getUrl(uri);
        } else {
          req = await _client.postUrl(uri)
            ..headers.contentType = ContentType(
              'application',
              'x-www-form-urlencoded',
            )
            ..write(qs);
        }
        req.headers.set(HttpHeaders.userAgentHeader, userAgent);
        final res = await req.close().timeout(_timeout);
        final text = await utf8.decodeStream(res);
        return _decode(text, res.statusCode, allowedCodes, throwOnCode);
      } on SocketException {
        if (attempt >= 2) {
          throw NeteaseApiException(
            SourceErrorKind.failed,
            '无法连接音乐服务，请检查网络或稍后重试',
            retryable: true,
          );
        }
        await Future<void>.delayed(const Duration(milliseconds: 800));
      } on TimeoutException {
        if (attempt >= 2) {
          throw NeteaseApiException(
            SourceErrorKind.failed,
            '网络请求超时，请稍后重试',
            retryable: true,
          );
        }
      } on HttpException {
        if (attempt >= 2) {
          throw NeteaseApiException(
            SourceErrorKind.failed,
            '网络请求失败，请稍后重试',
            retryable: true,
          );
        }
      }
    }
  }

  Map<String, Object?> _decode(
    String text,
    int status,
    List<int> allowedCodes,
    bool throwOnCode,
  ) {
    if (status == 404) {
      throw NeteaseApiException(
        SourceErrorKind.failed,
        '接口不存在（HTTP 404），请检查 API 部署',
        code: 404,
      );
    }
    if (status == 429 || status >= 500) {
      throw NeteaseApiException(
        SourceErrorKind.failed,
        '音乐服务暂时不可用（HTTP $status），请稍后重试',
        code: status,
        retryable: true,
      );
    }
    Map<String, Object?> j;
    try {
      final v = jsonDecode(text);
      if (v is! Map) {
        throw const FormatException();
      }
      j = v.cast<String, Object?>();
    } on FormatException {
      throw NeteaseApiException(
        SourceErrorKind.failed,
        '音乐服务返回了无法识别的响应，请稍后重试',
        retryable: true,
      );
    }
    final code = (j['code'] as num?)?.toInt() ?? 200;
    if (code == 200 || allowedCodes.contains(code)) return j;
    if (!throwOnCode) return j;
    // 登录失效
    if (code == 301 || code == 302 || code == 401) {
      throw NeteaseApiException(
        SourceErrorKind.signIn,
        hasSession ? '网易云登录已失效，请重新登录' : '请先登录网易云音乐',
        code: code,
      );
    }
    throw NeteaseApiException(
      SourceErrorKind.failed,
      '网易云请求失败（$code）：${_shortMessage(j)}',
      code: code,
    );
  }

  static String _shortMessage(Map<String, Object?> j) {
    final m = j['message'] ?? j['msg'];
    if (m == null) return '请稍后重试';
    final s = '$m';
    if (s.length > 180) return s.substring(0, 180);
    return s;
  }

  void close() => _client.close(force: true);
}

/// NeteaseSource 持久化文件所在目录（support 目录下的独立 JSON，不与全局 prefs 混用）。
NeteaseStorage neteaseStorage(String supportDir) =>
    NeteaseStorage(File(p.join(supportDir, 'netease-storage.json')));

/// 把 [NeteaseApiException] 转成 [SourceError]（供 Source 层统一抛出）。
SourceError toSourceError(Object e) {
  if (e is NeteaseApiException) {
    return SourceError(
      e.kind,
      e.message,
      e.code == null ? '' : 'code=${e.code}',
    );
  }
  if (e is SourceError) return e;
  return SourceError(SourceErrorKind.failed, '$e');
}
