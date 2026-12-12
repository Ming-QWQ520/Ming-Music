/// 第三十八批测试：缓存页元信息根治 + 缓存优先播放判定。
///
/// 背景（上一轮修复失败的两个代码级根因）：
///  - 根因①（key 错位）：播放链路固定用「请求档」写 meta（单键写入），
///    但播放源经常跨档命中本地缓存文件（实际文件可能是
///    `123456_lossless.done` 而当前设置 standard）—— meta 被写到孤儿键
///    `123456_standard`，listEntries 按文件名反解 songId/level 查 meta
///    永远 miss，缓存页歌名/封面恒空；
///  - 根因②（占位值毒化）：缓存页兜底文案（「歌曲 `<id>`」/「元信息未
///    记录」）被当真值写入 meta.json，回填判定「非空即跳过」永久阻断。
///
/// 覆盖：
///  - cacheLevelFromSource：播放源反解真实 (songId, level) —— 标准路径 /
///    Windows 盘符路径 / file:// 前缀 / 非缓存路径 / level 含下划线 /
///    怪文件名；
///  - isPlaceholderSongMeta：占位元信息判定四场景；
///  - cacheFirstDecision：缓存优先判定矩阵（在线/离线/精确档/跨档/无缓存）；
///  - saveEntryMetaForSong：多档位写入（临时目录真盘 IO，含根因①复现、
///    占位过滤、合并保护与 listEntries 反查闭环）。
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ming_music/features/player/services/song_cache.dart';

void main() {
  group('cacheLevelFromSource：播放源反解真实缓存档位', () {
    test('标准 POSIX 绝对路径（media_cache 下 <songId>_<level>.done）', () {
      final ({int songId, String level})? r = cacheLevelFromSource(
        '/data/user/0/com.ming.music/files/media_cache/123456_lossless.done',
      );
      expect(r, isNotNull);
      expect(r!.songId, 123456);
      expect(r.level, 'lossless');
    });

    test('Windows 带盘符反斜杠路径', () {
      final ({int songId, String level})? r = cacheLevelFromSource(
        r'C:\Users\me\AppData\Support\media_cache\42_standard.done',
      );
      expect(r, isNotNull);
      expect(r!.songId, 42);
      expect(r.level, 'standard');
    });

    test('file:// 前缀 URI 同样可反解', () {
      final ({int songId, String level})? r = cacheLevelFromSource(
        'file:///data/app/media_cache/7_hires.done',
      );
      expect(r, isNotNull);
      expect(r!.songId, 7);
      expect(r.level, 'hires');
    });

    test('非缓存路径返回 null（网络直链/本地音乐/asset/空串/.part）', () {
      expect(cacheLevelFromSource('https://music.163.com/song?id=1'), isNull);
      expect(cacheLevelFromSource('http://m8.music.126.net/a.mp3'), isNull);
      expect(
        cacheLevelFromSource('/storage/emulated/0/Music/song.flac'),
        isNull,
      );
      expect(cacheLevelFromSource('assets/images/cover.png'), isNull);
      expect(cacheLevelFromSource(''), isNull);
      // 半成品临时文件不是可播缓存条目
      expect(cacheLevelFromSource('/cache/123456_lossless.part'), isNull);
    });

    test('level 含下划线不被截断（前缀只按首个下划线切 songId）', () {
      final ({int songId, String level})? r = cacheLevelFromSource(
        '/cache/999_my_level.done',
      );
      expect(r, isNotNull);
      expect(r!.songId, 999);
      expect(r.level, 'my_level');
    });

    test('怪文件名返回 null', () {
      // 双后缀 / 非数字 songId / 缺 songId / 空 level / 缺下划线 / 纯目录
      expect(cacheLevelFromSource('/cache/123456_lossless.done.bak'), isNull);
      expect(cacheLevelFromSource('/cache/abc_lossless.done'), isNull);
      expect(cacheLevelFromSource('/cache/_lossless.done'), isNull);
      expect(cacheLevelFromSource('/cache/123456_.done'), isNull);
      expect(cacheLevelFromSource('/cache/123456.done'), isNull);
      expect(cacheLevelFromSource('/cache/0_lossless.done'), isNull);
    });
  });

  group('isPlaceholderSongMeta：占位元信息判定', () {
    test('title 为「歌曲 `<id>`」兜底文案 → 占位（artist 任意）', () {
      expect(isPlaceholderSongMeta('歌曲 123456', '元信息未记录'), isTrue);
      expect(isPlaceholderSongMeta('歌曲 123456', '周杰伦'), isTrue);
      expect(isPlaceholderSongMeta('歌曲 123456', null), isTrue);
    });

    test('artist 为「元信息未记录」兜底文案 → 占位（title 任意）', () {
      expect(isPlaceholderSongMeta('晴天', '元信息未记录'), isTrue);
      expect(isPlaceholderSongMeta(null, '元信息未记录'), isTrue);
    });

    test('真实歌名/歌手 → 非占位', () {
      expect(isPlaceholderSongMeta('晴天', '周杰伦'), isFalse);
    });

    test('null/空串不算占位（属于「缺失」，由既有回填逻辑处理）', () {
      expect(isPlaceholderSongMeta(null, null), isFalse);
      expect(isPlaceholderSongMeta('', ''), isFalse);
      // 非完整匹配的相似文案不误判
      expect(isPlaceholderSongMeta('歌曲', '周杰伦'), isFalse);
      expect(isPlaceholderSongMeta('歌曲abc', '周杰伦'), isFalse);
      expect(isPlaceholderSongMeta('歌曲 123456 bonus', '周杰伦'), isFalse);
    });
  });

  group('cacheFirstDecision：缓存优先判定矩阵', () {
    test('在线 + 精确档缓存命中 → 缓存优先（不请求网络 URL）', () {
      expect(
        cacheFirstDecision(
          hasExactLevelCache: true,
          isOnline: true,
          hasAnyLevelCache: true,
        ),
        CacheFirstAction.exactCache,
      );
    });

    test('离线 + 精确档缓存命中 → 仍精确档优先', () {
      expect(
        cacheFirstDecision(
          hasExactLevelCache: true,
          isOnline: false,
          hasAnyLevelCache: false,
        ),
        CacheFirstAction.exactCache,
      );
    });

    test('离线 + 无精确档 + 存在跨档缓存 → 跨档兜底（第二十一批语义保留）', () {
      expect(
        cacheFirstDecision(
          hasExactLevelCache: false,
          isOnline: false,
          hasAnyLevelCache: true,
        ),
        CacheFirstAction.anyCache,
      );
    });

    test('离线 + 无任何缓存 → 走网络（失败由既有降级/恢复链路处理）', () {
      expect(
        cacheFirstDecision(
          hasExactLevelCache: false,
          isOnline: false,
          hasAnyLevelCache: false,
        ),
        CacheFirstAction.network,
      );
    });

    test('在线 + 无精确档（即使存在跨档缓存）→ 走网络（切档不回退旧档缓存）', () {
      expect(
        cacheFirstDecision(
          hasExactLevelCache: false,
          isOnline: true,
          hasAnyLevelCache: true,
        ),
        CacheFirstAction.network,
      );
    });

    test('在线 + 无任何缓存 → 走网络', () {
      expect(
        cacheFirstDecision(
          hasExactLevelCache: false,
          isOnline: true,
          hasAnyLevelCache: false,
        ),
        CacheFirstAction.network,
      );
    });
  });

  group('saveEntryMetaForSong：按歌曲多档位写入（临时目录真盘 IO）', () {
    late Directory dir;
    late SongCacheService cache;

    /// 读取 meta.json 中 [key] 条目（缺失/损坏返回空表，与生产读取同语义）
    Future<Map<String, Object?>> metaOf(String key) async {
      final File f = File('${dir.path}/meta.json');
      if (!f.existsSync()) return <String, Object?>{};
      final Object? decoded = jsonDecode(await f.readAsString());
      if (decoded is! Map<String, Object?>) return <String, Object?>{};
      final Object? entry = decoded[key];
      return entry is Map<String, Object?> ? entry : <String, Object?>{};
    }

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('ming_cache_test_');
      cache = SongCacheService.forDir(dir);
    });

    tearDown(() async {
      try {
        await dir.delete(recursive: true);
      } catch (_) {
        // 临时目录清理失败不影响测试结论
      }
    });

    test('多档位文件并存 → 同一份元信息写入每一个真实档位键', () async {
      File('${dir.path}/123_lossless.done').writeAsStringSync('flac-bytes');
      File('${dir.path}/123_standard.done').writeAsStringSync('mp3-bytes');

      await cache.saveEntryMetaForSong(
        '123',
        title: '晴天',
        artist: '周杰伦',
        cover: 'http://p.test/cover?param=500y500',
        level: 'standard', // 请求档与实际档不同也不影响：以磁盘文件为准
      );

      for (final String key in <String>['123_lossless', '123_standard']) {
        final Map<String, Object?> m = await metaOf(key);
        expect(m['title'], '晴天', reason: '键 $key 应有歌名');
        expect(m['artist'], '周杰伦', reason: '键 $key 应有歌手');
        expect(m['cover'], 'http://p.test/cover?param=500y500');
        expect(m['id'], 123);
      }
      final Map<String, Object?> lossless = await metaOf('123_lossless');
      expect(lossless['level'], 'lossless');
      final Map<String, Object?> standard = await metaOf('123_standard');
      expect(standard['level'], 'standard');
    });

    test('根因①复现：跨档命中时不再写孤儿键，真实文件键必有元信息', () async {
      // 旧实现：文件是 123_lossless.done，请求档 standard → meta 只写
      // 123_standard 孤儿键，listEntries 反查 123_lossless 恒 miss
      File('${dir.path}/123_lossless.done').writeAsStringSync('flac-bytes');
      await cache.saveEntryMetaForSong(
        '123',
        title: '七里香',
        artist: '周杰伦',
        cover: '',
        level: 'standard',
      );

      final Map<String, Object?> real = await metaOf('123_lossless');
      expect(real['title'], '七里香');
      final List<CacheEntry> entries = await cache.listEntries();
      expect(entries, hasLength(1));
      expect(entries.first.key, '123_lossless');
      expect(entries.first.title, '七里香');
      expect(entries.first.artist, '周杰伦');
    });

    test('目录中无任何缓存文件 → 落到 level 指定的兜底键', () async {
      await cache.saveEntryMetaForSong(
        '456',
        title: '稻香',
        artist: '周杰伦',
        cover: '',
        level: 'hires',
      );
      final Map<String, Object?> m = await metaOf('456_hires');
      expect(m['title'], '稻香');
      expect(m['level'], 'hires');
    });

    test('无文件且未传 level → 不写任何键', () async {
      await cache.saveEntryMetaForSong('789', title: '夜曲', artist: '周杰伦');
      expect(File('${dir.path}/meta.json').existsSync(), isFalse);
    });

    test('占位文案过滤：兜底文案按空串处理，不落盘毒化（根因②）', () async {
      await cache.saveEntryMetaForSong(
        '321',
        title: '歌曲 321', // 缓存页兜底文案（旧毒化值形态）
        artist: '元信息未记录',
        cover: '',
        level: 'standard',
      );
      final Map<String, Object?> m = await metaOf('321_standard');
      expect(m['title'], ''); // 占位不写入
      expect(m['artist'], ''); // 占位不写入
    });

    test('合并保护：fresh 为空不覆盖旧值，fresh 非空才覆盖', () async {
      File('${dir.path}/123_standard.done').writeAsStringSync('mp3-bytes');
      await cache.saveEntryMetaForSong(
        '123',
        title: '旧歌名',
        artist: '旧歌手',
        cover: '',
        level: 'standard',
      );
      // 第二次写入：title/artist 为空（如占位被过滤后）→ 保留旧值；
      // cover 非空 → 覆盖
      await cache.saveEntryMetaForSong(
        '123',
        title: '',
        artist: '',
        cover: 'http://p.test/new.png',
        level: 'standard',
      );
      final Map<String, Object?> m = await metaOf('123_standard');
      expect(m['title'], '旧歌名');
      expect(m['artist'], '旧歌手');
      expect(m['cover'], 'http://p.test/new.png');
    });

    test('at 字段：已有条目保留原缓存时间，新条目写入当前时间', () async {
      File('${dir.path}/123_standard.done').writeAsStringSync('mp3-bytes');
      await cache.saveEntryMetaForSong(
        '123',
        title: '晴天',
        artist: '周杰伦',
        cover: '',
        level: 'standard',
      );
      final Map<String, Object?> first = await metaOf('123_standard');
      final int at = first['at']! as int;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await cache.saveEntryMetaForSong(
        '123',
        title: '',
        artist: '',
        cover: '',
        level: 'standard',
      );
      final Map<String, Object?> second = await metaOf('123_standard');
      expect(second['at'], at); // 合并写不刷新缓存时间
    });

    test('cachedPathFor 命中 forDir 注入的临时目录（测试构造自检）', () async {
      File('${dir.path}/123_exhigh.done').writeAsStringSync('mp3-bytes');
      final String? path = await cache.cachedPathFor(123, 'exhigh');
      expect(path, '${dir.path}/123_exhigh.done');
      expect(await cache.cachedPathFor(123, 'lossless'), isNull);
    });
  });
}
