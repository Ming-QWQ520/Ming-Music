/// 第三十批测试：播放错误驱动即时恢复（逆向网易云官方 9.6.40 还原）。
///
/// 逆向结论（官方 HttpBaseDataSource / nmcache.SongUrlInfoCacheManager）：
///  - 官方从不长期信任一条直链：读流失败（直链 403 等）触发
///    refreshNewUrlAndRetry —— force 清缓存重取同资源 URL，校验
///    br+md5 一致后 setUrl 无缝热替换继续播放；
///  - 重试有上限（"403 retry count exceed limit"），防止连环重载；
///  - 本批以「错误驱动恢复 + 60s 窗口限流」100% 还原该策略，
///    与第二十九批「时间驱动保鲜循环」互补成双保险。
///
/// 覆盖：
///  - PlayerNotifier.recoveryAllowedByLimit：窗口判定纯函数 ——
///    无历史允许 / 窗口内前 2 次允许 / 第 3 次拒绝 / 窗口滑出重置 /
///    换曲重置；
///  - SongUrlInfo.force 语义的载体（isStaleNow 联动）与恢复场景下
///    直链临期判定（错误恢复 force 重取的等价前置条件）。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:ming_music/core/api/netease_models.dart';
import 'package:ming_music/features/player/providers/player_providers.dart';

void main() {
  group('播放错误恢复重试限流（官方 retry count exceed limit 还原）', () {
    final DateTime t0 = DateTime(2026, 12, 6, 12, 0, 0);

    test('无历史窗口（首次错误）→ 允许恢复', () {
      expect(
        PlayerNotifier.recoveryAllowedByLimit(
          windowTrackId: null,
          windowStart: null,
          attempts: 0,
          trackId: 123,
          now: t0,
        ),
        isTrue,
      );
    });

    test('同一曲目窗口内第 1、2 次尝试 → 允许', () {
      for (final int attempts in <int>[0, 1]) {
        expect(
          PlayerNotifier.recoveryAllowedByLimit(
            windowTrackId: 123,
            windowStart: t0,
            attempts: attempts,
            trackId: 123,
            now: t0.add(const Duration(seconds: 10)),
          ),
          isTrue,
          reason: '窗口内第 ${attempts + 1} 次尝试应允许',
        );
      }
    });

    test('同一曲目窗口内第 3 次尝试 → 拒绝（官方超限语义）', () {
      expect(
        PlayerNotifier.recoveryAllowedByLimit(
          windowTrackId: 123,
          windowStart: t0,
          attempts: PlayerNotifier.kMaxRecoveryAttemptsPerWindow,
          trackId: 123,
          now: t0.add(const Duration(seconds: 20)),
        ),
        isFalse,
      );
      expect(PlayerNotifier.kMaxRecoveryAttemptsPerWindow, 2);
    });

    test('窗口滑出 60s → 视为新窗口允许（重置计数）', () {
      expect(
        PlayerNotifier.recoveryAllowedByLimit(
          windowTrackId: 123,
          windowStart: t0,
          attempts: PlayerNotifier.kMaxRecoveryAttemptsPerWindow,
          trackId: 123,
          // 恰好 60s：未滑出（> kRecoveryWindow 才滑出）→ 仍拒绝
          now: t0.add(PlayerNotifier.kRecoveryWindow),
        ),
        isFalse,
      );
      // 61s：滑出 → 允许
      expect(
        PlayerNotifier.recoveryAllowedByLimit(
          windowTrackId: 123,
          windowStart: t0,
          attempts: PlayerNotifier.kMaxRecoveryAttemptsPerWindow,
          trackId: 123,
          now: t0.add(const Duration(seconds: 61)),
        ),
        isTrue,
      );
    });

    test('换曲 → 新窗口允许（不同歌曲互不挤占重试额度）', () {
      expect(
        PlayerNotifier.recoveryAllowedByLimit(
          windowTrackId: 123,
          windowStart: t0,
          attempts: PlayerNotifier.kMaxRecoveryAttemptsPerWindow,
          trackId: 456,
          now: t0.add(const Duration(seconds: 5)),
        ),
        isTrue,
      );
    });

    test('窗口时长常量为 60s（官方重试限流时间窗同量级）', () {
      expect(PlayerNotifier.kRecoveryWindow, const Duration(seconds: 60));
    });
  });

  group('错误恢复的直链判定前置（force 重取的等价条件）', () {
    test('过期直链 isStaleNow → 错误恢复必然 force 重取而非复用缓存', () {
      // 官方 w.a(force=true)：清两级缓存直连网络 —— 对应本工程
      // _resolveSingleUrl(force: true) 先移除 _urlCache 条目；
      // 此处断言判定载体：错误瞬间内核持有的直链在缓存视图中已过期
      final DateTime fetched = DateTime.now();
      final SongUrlInfo stale = SongUrlInfo(
        id: 1,
        url: 'http://expired.example/a.mp3',
        expi: 1200,
        fetchedAt: fetched.subtract(const Duration(minutes: 25)),
      );
      expect(stale.isStaleNow(), isTrue);
      final SongUrlInfo fresh = SongUrlInfo(
        id: 1,
        url: 'http://fresh.example/b.mp3',
        expi: 1200,
        fetchedAt: fetched,
      );
      expect(fresh.isStaleNow(), isFalse);
    });
  });
}
