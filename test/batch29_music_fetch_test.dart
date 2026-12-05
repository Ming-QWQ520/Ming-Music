/// 第二十九批测试：音乐获取方式（302 重定向 / 按需）+ 直链过期跟踪。
///
/// 覆盖：
///  - SongUrlInfo.fromJson：expi 解析（官方约 1200s=20 分钟）、缺失回退
///    默认值、fetchedAt 写入；
///  - isStaleNow：临期判断（1200s 有效期提前 60s 余量 → 1140s 阈值）、
///    无获取记录恒过期 —— 按需模式「临期自动重取」的判定核心；
///  - MusicFetchModeX.fromName：默认按需（null/脏数据）、重定向识别；
///  - songUrlRedirectEndpoint：302 端点 URL 构造（单 id / 档位 /
///    杜比 cookie=os=pc），端点永不过期语义的载体。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ming_music/core/api/netease_api.dart';
import 'package:ming_music/core/api/netease_models.dart';
import 'package:ming_music/features/discover/data/netease_repository.dart';
import 'package:ming_music/features/settings/domain/settings_models.dart';

void main() {
  group('SongUrlInfo expi/获取时间（需求：按需现取 + expi 过期时间）', () {
    test('fromJson 解析 expi 与获取时间', () {
      final SongUrlInfo info = SongUrlInfo.fromJson(<String, Object?>{
        'id': 123,
        'url': 'http://m10.music.126.net/a.mp3',
        'expi': 1200,
        'level': 'exhigh',
      });
      expect(info.expi, 1200);
      expect(info.fetchedAt, isNotNull);
      // 获取时间应为「刚刚」（解析时刻）
      final DateTime now = DateTime.now();
      expect(
        now.difference(info.fetchedAt!).inSeconds.abs(),
        lessThan(5),
      );
    });

    test('expi 缺失回退默认 1200（20 分钟）', () {
      final SongUrlInfo info = SongUrlInfo.fromJson(<String, Object?>{
        'id': 1,
        'url': 'http://m10.music.126.net/b.mp3',
      });
      expect(info.expi, SongUrlInfo.kDefaultUrlExpiSeconds);
      expect(info.expi, 1200);
    });

    test('isStaleNow：新鲜直链未过期', () {
      final DateTime now = DateTime.now();
      final SongUrlInfo info = SongUrlInfo(
        id: 1,
        url: 'http://x',
        expi: 1200,
        fetchedAt: now,
      );
      expect(
          info.isStaleNow(now: now.add(const Duration(minutes: 5))), isFalse);
      // 1140s = 1200s - 60s 安全余量：刚好阈值之前不过期
      expect(
        info.isStaleNow(now: now.add(const Duration(seconds: 1139))),
        isFalse,
      );
    });

    test('isStaleNow：超过 expi-60s 即视为过期（提前余量重取）', () {
      final DateTime now = DateTime.now();
      final SongUrlInfo info = SongUrlInfo(
        id: 1,
        url: 'http://x',
        expi: 1200,
        fetchedAt: now,
      );
      expect(
        info.isStaleNow(now: now.add(const Duration(seconds: 1141))),
        isTrue,
      );
      expect(
        info.isStaleNow(now: now.add(const Duration(minutes: 25))),
        isTrue,
      );
    });

    test('isStaleNow：无获取记录（恢复队列/历史条目）恒过期', () {
      const SongUrlInfo info = SongUrlInfo(id: 1, url: 'http://x');
      expect(info.fetchedAt, isNull);
      expect(info.isStaleNow(), isTrue);
    });

    test('isStaleNow：expi 非法值回退默认档', () {
      final DateTime now = DateTime.now();
      final SongUrlInfo info = SongUrlInfo(
        id: 1,
        url: 'http://x',
        expi: 0,
        fetchedAt: now,
      );
      // expi=0 → 按默认 1200 生效：5 分钟后仍新鲜
      expect(
        info.isStaleNow(now: now.add(const Duration(minutes: 5))),
        isFalse,
      );
    });
  });

  group('MusicFetchMode（需求：设置「音乐获取」，默认按需）', () {
    test('fromName：null / 脏数据 → 默认按需', () {
      expect(MusicFetchModeX.fromName(null), MusicFetchMode.onDemand);
      expect(MusicFetchModeX.fromName(''), MusicFetchMode.onDemand);
      expect(MusicFetchModeX.fromName('bogus'), MusicFetchMode.onDemand);
    });

    test('fromName：两种取值可正确还原', () {
      expect(
        MusicFetchModeX.fromName(MusicFetchMode.onDemand.name),
        MusicFetchMode.onDemand,
      );
      expect(
        MusicFetchModeX.fromName(MusicFetchMode.redirectOnly.name),
        MusicFetchMode.redirectOnly,
      );
    });

    test('fromName：旧档值名 redirect 兼容（第三十一批改名前存量）', () {
      expect(MusicFetchModeX.fromName('redirect'),
          MusicFetchMode.redirectOnly);
    });

    test('label：重定向 / 按需', () {
      expect(MusicFetchMode.redirectOnly.label, '重定向');
      expect(MusicFetchMode.onDemand.label, '按需');
    });
  });

  group('songUrlRedirectEndpoint（需求：302 重定向获取方式）', () {
    late NeteaseRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      repo = NeteaseRepository(
        NeteaseApi(await SharedPreferences.getInstance()),
      );
    });

    test('端点指向 /song/url/v1/302 且携带 id 与 level', () {
      final String url =
          repo.songUrlRedirectEndpoint(1969519579, level: 'exhigh');
      expect(url, startsWith('https://musicapi.mingqwq.top/song/url/v1/302?'));
      expect(url, contains('id=1969519579'));
      expect(url, contains('level=exhigh'));
      // 非 dolby 档位不附带 cookie
      expect(url, isNot(contains('cookie')));
    });

    test('默认档位为 standard', () {
      final String url = repo.songUrlRedirectEndpoint(123);
      expect(url, contains('level=standard'));
    });

    test('杜比档位附加 cookie=os=pc（URL 编码）', () {
      final String url = repo.songUrlRedirectEndpoint(123, level: 'dolby');
      expect(url, contains('cookie=os%3Dpc'));
    });

    test('302 端点 URL 永不过期（不被临期判定误伤的字符串特征）', () {
      // 播放器 _isUrlStale 以 source 含 /song/url/v1/302 识别端点直链
      final String url = repo.songUrlRedirectEndpoint(1);
      expect(url.contains('/song/url/v1/302'), isTrue);
    });
  });
}
