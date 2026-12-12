/// 第十六批单测：
///  ① 逐字歌词擦除修复 —— 词尾时间戳钳制（英文歌末词越过行尾时行唱完
///     即擦满）+ 全部词唱完后滚动窗口推满（末字完整入窗）；
///  ② /scrobble/v1 参数拼装（对齐 Zephyr-Music scrobbleV1）；
///  ③ np_settings 媒体输出 'output' 移除迁移（存档过滤丢弃）。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:ming_music/core/utils/karaoke_scroll.dart';
import 'package:ming_music/core/utils/yrc_lyrics.dart';
import 'package:ming_music/features/discover/data/netease_repository.dart';
import 'package:ming_music/features/player/domain/np_settings.dart';

YrcWord word(String text, int startMs, int endMs) => YrcWord(
  text: text,
  start: Duration(milliseconds: startMs),
  end: Duration(milliseconds: endMs),
);

void main() {
  group('第十六批 · 逐字词尾钳制 yrcWordProgress', () {
    // 英文歌实证场景：末词 "you" 的时间戳 (41000-46000) 越过下一行起始
    // (45000) —— 真实播放位置在本行展示期间最多到 45000，旧实现擦除
    // 永远差 (46000-45000)/5000 = 20% 不满。
    test('末词越过行尾：行尾时刻进度必为 1.0', () {
      final YrcWord w = word('you', 41000, 46000);
      final Duration lineEnd = const Duration(milliseconds: 45000);
      expect(
        yrcWordProgress(w, const Duration(milliseconds: 41000), lineEnd),
        0.0,
      );
      expect(
        yrcWordProgress(
          w,
          const Duration(milliseconds: 43000),
          lineEnd,
        ).toStringAsFixed(4),
        '0.5000',
      );
      // 行尾（下一行起始）时刻 = 擦满
      expect(yrcWordProgress(w, lineEnd, lineEnd), 1.0);
      // 行尾之后（间奏继续推进）保持 1.0
      expect(
        yrcWordProgress(w, const Duration(milliseconds: 47000), lineEnd),
        1.0,
      );
    });

    test('末词越过音频末尾（最后一行）：音频结束时刻擦满', () {
      final YrcWord w = word('end', 200000, 203500);
      final Duration audioEnd = const Duration(milliseconds: 203000);
      expect(yrcWordProgress(w, audioEnd, audioEnd), 1.0);
    });

    test('正常词不受钳制影响（lineEnd 宽于词尾）', () {
      final YrcWord w = word('hello ', 1000, 2000);
      expect(
        yrcWordProgress(
          w,
          const Duration(milliseconds: 1500),
          const Duration(milliseconds: 9000),
        ),
        closeTo(0.5, 1e-9),
      );
      expect(
        yrcWordProgress(
          w,
          const Duration(milliseconds: 2000),
          const Duration(milliseconds: 9000),
        ),
        1.0,
      );
    });

    test('lineEnd 为 null 时与旧 YrcWord.progress 语义一致', () {
      final YrcWord w = word('x', 1000, 3000);
      const Duration p = Duration(milliseconds: 2000);
      expect(yrcWordProgress(w, p, null), w.progress(p));
      // 零时长词：越过即满
      final YrcWord z = word('z', 1000, 1000);
      expect(yrcWordProgress(z, const Duration(milliseconds: 1001), null), 1.0);
      expect(yrcWordProgress(z, const Duration(milliseconds: 999), null), 0.0);
    });
  });

  group('第十六批 · yrcAllSungAt（必定唱完时刻）', () {
    test('取各词钳制后词尾的最大值', () {
      final List<YrcWord> words = <YrcWord>[
        word('a ', 1000, 2000),
        word('b ', 2000, 3000),
        word('c', 3000, 99999), // 越过行尾
      ];
      final Duration? allSung = yrcAllSungAt(
        words,
        const Duration(milliseconds: 5000),
      );
      expect(allSung, const Duration(milliseconds: 5000));
    });

    test('空词表返回 null', () {
      expect(yrcAllSungAt(<YrcWord>[], null), isNull);
    });
  });

  group('第十六批 · karaokePostSingSettle（唱完后滚动推满）', () {
    const double anchor = 100.0;
    const double maxScroll = 500.0;

    test('未唱完：保持锚定偏移不变', () {
      expect(
        karaokePostSingSettle(
          anchorScrollX: anchor,
          maxScrollX: maxScroll,
          allSung: false,
          position: const Duration(seconds: 10),
          allSungAt: const Duration(seconds: 5),
        ),
        anchor,
      );
    });

    test('唱完瞬间：仍在锚定位', () {
      expect(
        karaokePostSingSettle(
          anchorScrollX: anchor,
          maxScrollX: maxScroll,
          allSung: true,
          position: const Duration(seconds: 5),
          allSungAt: const Duration(seconds: 5),
        ),
        anchor,
      );
    });

    test('唱完 0.4s：推进一半；唱完 0.8s 及以后：推满', () {
      expect(
        karaokePostSingSettle(
          anchorScrollX: anchor,
          maxScrollX: maxScroll,
          allSung: true,
          position: const Duration(milliseconds: 5400),
          allSungAt: const Duration(seconds: 5),
        ),
        closeTo(300.0, 1e-6),
      );
      expect(
        karaokePostSingSettle(
          anchorScrollX: anchor,
          maxScrollX: maxScroll,
          allSung: true,
          position: const Duration(milliseconds: 5800),
          allSungAt: const Duration(seconds: 5),
        ),
        closeTo(500.0, 1e-6),
      );
      expect(
        karaokePostSingSettle(
          anchorScrollX: anchor,
          maxScrollX: maxScroll,
          allSung: true,
          position: const Duration(seconds: 30),
          allSungAt: const Duration(seconds: 5),
        ),
        closeTo(500.0, 1e-6),
      );
    });

    test('锚定位已到最大：保持不变；allSungAt 缺失：保持锚定', () {
      expect(
        karaokePostSingSettle(
          anchorScrollX: maxScroll,
          maxScrollX: maxScroll,
          allSung: true,
          position: const Duration(seconds: 30),
          allSungAt: const Duration(seconds: 5),
        ),
        maxScroll,
      );
      expect(
        karaokePostSingSettle(
          anchorScrollX: anchor,
          maxScrollX: maxScroll,
          allSung: true,
          position: const Duration(seconds: 30),
          allSungAt: null,
        ),
        anchor,
      );
    });
  });

  group('第十六批 · /scrobble/v1 参数拼装（对齐 Zephyr scrobbleV1）', () {
    test('手动切歌：sourceid/song/artist/total 齐全，无 isAutoNext', () {
      final Map<String, String> params = NeteaseRepository.scrobbleV1Params(
        12345,
        42,
        sourceId: 12345,
        song: 'Song A',
        artist: 'Artist B',
        total: 210,
        isAutoNext: false,
      );
      expect(params['id'], '12345');
      expect(params['time'], '42');
      expect(params['sourceid'], '12345');
      expect(params['song'], 'Song A');
      expect(params['artist'], 'Artist B');
      expect(params['total'], '210');
      expect(params.containsKey('isAutoNext'), isFalse);
    });

    test('自然播完：携带 isAutoNext=true；0 值字段省略', () {
      final Map<String, String> withAuto = NeteaseRepository.scrobbleV1Params(
        999,
        210,
        song: 'S',
        artist: 'A',
        total: 210,
        isAutoNext: true,
      );
      expect(withAuto['isAutoNext'], 'true');
      expect(withAuto.containsKey('sourceid'), isFalse);

      // 0/空 元数据全部省略
      final Map<String, String> bare = NeteaseRepository.scrobbleV1Params(
        1,
        5,
        sourceId: 0,
        song: '',
        artist: '',
        total: 0,
      );
      expect(bare.containsKey('sourceid'), isFalse);
      expect(bare.containsKey('song'), isFalse);
      expect(bare.containsKey('artist'), isFalse);
      expect(bare.containsKey('total'), isFalse);
    });
  });

  group('第十六批 · 媒体输出移除（np_settings 存档迁移）', () {
    test('kStripButtonIds/defaults 不含 output', () {
      expect(kStripButtonIds.contains('output'), isFalse);
      expect(kStripButtonDefaults.contains('output'), isFalse);
      // 旧档含 'output' 的存档被过滤丢弃
      final NpPlayerSettings restored = NpPlayerSettings.fromMap(
        <Object?, Object?>{
          '_v': 6,
          'stripButtons': <Object?>['output', 'similar', 'settings'],
        },
      );
      expect(restored.stripButtons, <String>['similar', 'settings']);
    });
  });
}
