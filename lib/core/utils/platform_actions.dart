/// 平台动作桥（MethodChannel 封装）：分享 / 外链 / 音频下载 / 本地音乐扫描 /
/// 输出路由。所有方法失败静默返回失败值，绝不抛异常打断 UI 流程。
library;

import 'dart:io';

import 'package:flutter/services.dart';

import '../widgets/cover_image.dart';

class PlatformActions {
  PlatformActions._();

  static const MethodChannel _channel = MethodChannel('com.ming.music/media');

  /// 桌面端音频扩展名白名单（第二十八批 Windows 支持的本地扫描用）
  static const List<String> _desktopAudioExts = <String>[
    '.mp3', '.flac', '.m4a', '.aac', '.wav', '.ape', '.ogg', '.opus', '.wma',
  ];

  /// 桌面端用户主目录（Windows=USERPROFILE，Linux/macOS=HOME）
  static String get _desktopHome =>
      Platform.environment['USERPROFILE'] ??
      Platform.environment['HOME'] ??
      '';

  /// 桌面端文件名消毒：去除 Windows 文件系统非法字符
  static String _sanitizeDesktopFileName(String name) =>
      name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

  /// 是否桌面平台（无 MediaStore / 相册通道，走 Dart IO 直写）
  static bool get _isDesktop =>
      !Platform.isAndroid && !Platform.isIOS;

  /// 网络恢复事件通道（原生 ConnectivityManager：只在离线→在线转变时
  /// 发一次事件）。需求：无网播放失败/暂停后，联网自动接续播放。
  static const EventChannel _netEventChannel =
      EventChannel('com.ming.music/net');

  /// 单例广播流（重复订阅安全：EventChannel 每次 listen 重新注册原生回调）
  static Stream<dynamic>? _netStream;

  /// 网络恢复流（离线 → 在线 时 yield 一个事件）。
  /// 桌面端（Windows/Linux/macOS）无 ConnectivityManager 原生事件：
  /// 返回空流永不触发，listen 不再抛 MissingPluginException。
  static Stream<dynamic> networkRestoredStream() {
    if (_isDesktop) return const Stream<Object>.empty();
    return _netStream ??= _netEventChannel.receiveBroadcastStream();
  }

  /// 系统分享面板。桌面端无系统分享：退化为复制到剪贴板（与常见
  /// 桌面应用同口径），调用方的成功提示语义不变。
  static Future<bool> shareText(String text) async {
    if (_isDesktop) {
      try {
        await Clipboard.setData(ClipboardData(text: text));
        return true;
      } catch (_) {
        return false;
      }
    }
    try {
      return await _channel.invokeMethod<bool>(
            'shareText',
            <String, String>{'text': text},
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// 打开外部链接。桌面端无原生外链通道：Windows 经 cmd start、
  /// Linux 经 xdg-open、macOS 经 open 调起系统默认浏览器。
  static Future<bool> openUrl(String url) async {
    if (_isDesktop) {
      try {
        if (Platform.isWindows) {
          await Process.run('cmd', <String>['/c', 'start', '', url]);
        } else if (Platform.isLinux) {
          await Process.run('xdg-open', <String>[url]);
        } else {
          await Process.run('open', <String>[url]);
        }
        return true;
      } catch (_) {
        return false;
      }
    }
    try {
      return await _channel.invokeMethod<bool>(
            'openUrl',
            <String, String>{'url': url},
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// 保存音频到 Music/MingMusic（下载歌曲 / 设为铃声素材）
  static Future<bool> saveAudio({
    required String name,
    required String mime,
    required Uint8List bytes,
  }) async {
    // 桌面端（Windows/Linux/macOS）：无 MediaStore 通道，
    // Dart IO 直写 ~/Music/MingMusic/（目录不存在则创建）
    if (_isDesktop) {
      try {
        final String home = _desktopHome;
        if (home.isEmpty) return false;
        final Directory dir = Directory('$home/Music/MingMusic');
        if (!dir.existsSync()) dir.createSync(recursive: true);
        final String safe = _sanitizeDesktopFileName(name);
        await File('${dir.path}/$safe').writeAsBytes(bytes, flush: true);
        return true;
      } catch (_) {
        return false;
      }
    }
    try {
      return await _channel.invokeMethod<bool>(
            'saveAudio',
            <String, Object?>{'name': name, 'mime': mime, 'bytes': bytes},
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// 本地音乐扫描：Android 走 MediaStore 音频库；
  /// 桌面端（Windows/Linux/macOS）无 MediaStore，Dart IO 扫描常见
  /// 音乐目录（Music/Downloads/Documents + 主目录浅层），字段与
  /// Android 原生返回对齐：path/title/artist/album/duration(ms)/size。
  static Future<List<Map<String, Object?>>> localAudioFiles() async {
    if (_isDesktop) return _scanDesktopAudio();
    try {
      final Object? raw =
          await _channel.invokeMethod<Object?>('getLocalAudioFiles');
      if (raw is! List<Object?>) return const <Map<String, Object?>>[];
      return raw
          .whereType<Map<Object?, Object?>>()
          .map((Map<Object?, Object?> m) {
        return <String, Object?>{
          for (final MapEntry<Object?, Object?> e in m.entries)
            '${e.key}': e.value,
        };
      }).toList(growable: false);
    } catch (_) {
      return const <Map<String, Object?>>[];
    }
  }

  /// 桌面端本地音频扫描：从常见音乐目录广度优先搜索（深度≤3、
  /// 单次上限 3000 首、跳过隐藏目录与系统目录），返回与 Android
  /// MediaStore 扫描同构的字段映射。
  static Future<List<Map<String, Object?>>> _scanDesktopAudio() async {
    final String home = _desktopHome;
    if (home.isEmpty) return const <Map<String, Object?>>[];
    final List<Directory> roots = <Directory>[
      Directory('$home/Music'),
      Directory('$home/Downloads'),
      Directory('$home/Documents'),
      Directory(home),
    ];
    // 主目录兜底扫描需跳过的重量级/系统目录（小写比对）
    const Set<String> skipDirs = <String>{
      'appdata', 'application data', 'windows', 'system volume information',
      'program files', 'program files (x86)', 'programdata', 'node_modules',
      '.git', 'flutter', 'android', 'library', '\$recycle.bin',
    };
    final List<Map<String, Object?>> out = <Map<String, Object?>>[];
    final Set<String> seen = <String>{};
    final List<(Directory, int)> stack =
        roots.map((Directory d) => (d, 0)).toList();
    while (stack.isNotEmpty && out.length < 3000) {
      final (Directory dir, int depth) = stack.removeLast();
      List<FileSystemEntity> entries;
      try {
        entries = dir.listSync(followLinks: false);
      } catch (_) {
        continue; // 无权限/已删除：跳过整目录
      }
      for (final FileSystemEntity e in entries) {
        final String path = e.path;
        final String base =
            path.split(Platform.pathSeparator).last;
        if (base.startsWith('.')) continue;
        if (e is Directory) {
          if (depth >= 3) continue;
          if (skipDirs.contains(base.toLowerCase())) continue;
          stack.add((e, depth + 1));
        } else if (e is File) {
          final int dot = base.lastIndexOf('.');
          if (dot < 0) continue;
          final String ext = base.substring(dot).toLowerCase();
          if (!_desktopAudioExts.contains(ext)) continue;
          if (!seen.add(path)) continue;
          final String titleNoExt = base.substring(0, dot);
          int? size;
          try {
            size = e.lengthSync();
          } catch (_) {}
          out.add(<String, Object?>{
            'path': path,
            'title': titleNoExt,
            'artist': '',
            'album': '本地音乐',
            'duration': null,
            'size': size,
          });
        }
      }
    }
    out.sort((Map<String, Object?> a, Map<String, Object?> b) =>
        (a['title'] as String).toLowerCase().compareTo(
            (b['title'] as String).toLowerCase()));
    return out;
  }

  /// 输出设备列表（蓝牙 + 本机扬声器：name/type/id/bluetooth/speaker）
  static Future<List<Map<String, Object?>>> localOutputDevices() async {
    try {
      final Object? raw =
          await _channel.invokeMethod<Object?>('getMediaDevices');
      if (raw is! List<Object?>) return const <Map<String, Object?>>[];
      return raw
          .whereType<Map<Object?, Object?>>()
          .map((Map<Object?, Object?> m) {
        return <String, Object?>{
          for (final MapEntry<Object?, Object?> e in m.entries)
            '${e.key}': e.value,
        };
      }).toList(growable: false);
    } catch (_) {
      return const <Map<String, Object?>>[];
    }
  }

  /// 输出设备切换：default=系统自动（蓝牙优先）/ speaker=扬声器 / bluetooth=蓝牙
  static Future<bool> setAudioOutput({
    required String mode,
    int? deviceId,
  }) async {
    try {
      return await _channel.invokeMethod<bool>(
            'setAudioOutput',
            <String, Object?>{'mode': mode, 'deviceId': deviceId},
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// 当前是否有可用网络（ConnectivityManager 实时状态，离线跳歌提示用）
  static Future<bool> isNetworkAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isNetworkAvailable') ?? true;
    } catch (_) {
      return true; // 探测失败按有网处理：宁可少提示不误报
    }
  }

  /// 发一条普通系统通知（需求：无网跳过未缓存歌曲时通知栏提示）。
  /// 使用独立轻量通道，与媒体通知互不干扰；失败静默。
  static Future<void> postStatusNotice({
    required String title,
    required String text,
  }) async {
    try {
      await _channel.invokeMethod<bool>(
        'postStatusNotice',
        <String, String>{'title': title, 'text': text},
      );
    } catch (_) {
      // 通知失败不影响播放流程
    }
  }

  /// 播放页屏幕常亮（需求：设置中「播放页始终亮屏」开关）。
  /// 原生 WindowManager FLAG_KEEP_SCREEN_ON，[on] false 恢复自动熄屏。
  static Future<void> keepScreenOn(bool on) async {
    try {
      await _channel.invokeMethod<bool>(
        'keepScreenOn',
        <String, bool>{'on': on},
      );
    } catch (_) {
      // 失败仅影响常亮功能本身
    }
  }

  /// 音频嗅探 MIME（按文件扩展名，服务端 type 优先）
  static String audioMimeOf(String? type, String url) {
    switch ((type ?? '').toLowerCase()) {
      case 'flac':
        return 'audio/flac';
      case 'ape':
        return 'audio/x-ape';
      case 'wav':
        return 'audio/wav';
      case 'm4a':
      case 'aac':
        return 'audio/mp4a-latm';
    }
    final String lower = url.toLowerCase();
    if (lower.endsWith('.flac')) return 'audio/flac';
    if (lower.endsWith('.m4a')) return 'audio/mp4a-latm';
    return 'audio/mpeg';
  }

  /// 下载网络文件字节（简单重试 1 次）。
  /// 携带浏览器 UA：网易 CDN 对 Dart 默认 UA 返回 403（与封面同理）
  static Future<Uint8List?> downloadBytes(String url) async {
    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        final HttpClient client = HttpClient()
          ..connectionTimeout = const Duration(seconds: 15);
        final HttpClientRequest req = await client.getUrl(Uri.parse(url));
        req.headers
            .set(HttpHeaders.userAgentHeader, CoverImage.kImageUserAgent);
        final HttpClientResponse resp = await req.close().timeout(
              const Duration(seconds: 60),
            );
        if (resp.statusCode != 200) {
          await resp.drain<Object?>();
          continue;
        }
        final Uint8List bytes = Uint8List.fromList(
          await resp.fold<List<int>>(
            <int>[],
            (List<int> acc, List<int> chunk) => acc..addAll(chunk),
          ),
        );
        if (bytes.isNotEmpty) return bytes;
      } catch (_) {
        // 重试
      }
    }
    return null;
  }
}
