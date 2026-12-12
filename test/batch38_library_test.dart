/// 第三十八批测试：本地音乐页对齐 kgka_Music_hl + 云盘上传「本地选择」。
///
/// 覆盖：
///  - 本地音乐排序纯函数（domain/local_audio_sort.dart）：默认(扫描原序)/
///    标题/歌手/时长四模式，含中文标题码元序、同键稳定序、时长缺失置底；
///  - 云盘上传文件名取尾适配（core/utils/audio_file_picker.dart 的
///    AudioFilePicker.baseName，复用原 cloud_drive_page 内联实现口径）：
///    Windows 反斜杠 / Unix 正斜杠 / 混合分隔符 / 尾分隔符边界。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:ming_music/core/utils/audio_file_picker.dart';
import 'package:ming_music/features/library/domain/local_audio_sort.dart';

/// 构造扫描记录（字段与 PlatformActions.localAudioFiles 返回同构）
Map<String, Object?> _file({
  String path = '',
  String title = '',
  String artist = '',
  String album = '本地音乐',
  int? duration,
}) => <String, Object?>{
  'path': path,
  'title': title,
  'artist': artist,
  'album': album,
  'duration': duration,
  'size': 1024,
};

List<String> _titles(List<Map<String, Object?>> files) => <String>[
  for (final Map<String, Object?> f in files) '${f['title']}',
];

void main() {
  group('本地音乐排序比较器（第三十八批：对齐 kgka「排序方式」弹层）', () {
    test('默认排序 = 扫描原序（不重排、不改入参）', () {
      final List<Map<String, Object?>> input = <Map<String, Object?>>[
        _file(title: '晴天', artist: '周杰伦'),
        _file(title: 'ABC', artist: '匿名'),
        _file(title: '七里香', artist: '周杰伦'),
      ];
      final List<Map<String, Object?>> out = sortLocalAudio(
        input,
        LocalSortMode.defaultOrder,
      );
      expect(_titles(out), <String>['晴天', 'ABC', '七里香']);
      // 返回新列表，不修改入参
      expect(identical(out, input), isFalse);
      expect(_titles(input), <String>['晴天', 'ABC', '七里香']);
    });

    test('按标题：英文大小写不敏感', () {
      final List<Map<String, Object?>> out =
          sortLocalAudio(<Map<String, Object?>>[
            _file(title: 'Bcd', artist: 'x'),
            _file(title: 'abc', artist: 'y'),
            _file(title: 'Abc', artist: 'z'),
          ], LocalSortMode.byTitle);
      // 'abc' 与 'Abc' 键相同 → 稳定序保持原相对顺序
      expect(_titles(out), <String>['abc', 'Abc', 'Bcd']);
    });

    test('按标题：中文标题按 UTF-16 码元序（英文在前，确定性结果）', () {
      // kgka 用拼音库排序；本仓纯函数口径为码元序：
      // 'A'(0x41) < '七'(0x4E03) < '晴'(0x6674) < '阿'(0x963F)
      final List<Map<String, Object?>> out =
          sortLocalAudio(<Map<String, Object?>>[
            _file(title: '晴天'),
            _file(title: '阿凡达'),
            _file(title: '七里香'),
            _file(title: 'ABC'),
          ], LocalSortMode.byTitle);
      expect(_titles(out), <String>['ABC', '七里香', '晴天', '阿凡达']);
    });

    test('按标题：同标题回退按歌手比较', () {
      final List<Map<String, Object?>> out = sortLocalAudio(
        <Map<String, Object?>>[
          _file(title: '同名歌', artist: 'B'),
          _file(title: '同名歌', artist: 'A'),
        ],
        LocalSortMode.byTitle,
      );
      expect(
        <String>[for (final Map<String, Object?> f in out) '${f['artist']}'],
        <String>['A', 'B'],
      );
    });

    test('按标题：完全同键保持扫描原相对顺序（稳定排序）', () {
      final Map<String, Object?> a = _file(title: 'same', artist: 'x');
      final Map<String, Object?> b = _file(title: 'same', artist: 'x');
      final List<Map<String, Object?>> out = sortLocalAudio(
        <Map<String, Object?>>[a, b],
        LocalSortMode.byTitle,
      );
      expect(identical(out[0], a), isTrue);
      expect(identical(out[1], b), isTrue);
    });

    test('按歌手：中文歌手码元序 + 同歌手回退按标题', () {
      // '周'(0x5468) < '林'(0x6797) < '陈'(0x9648)
      final List<Map<String, Object?>> out =
          sortLocalAudio(<Map<String, Object?>>[
            _file(title: 'a', artist: '陈奕迅'),
            _file(title: 'b', artist: '周杰伦'),
            _file(title: 'c', artist: '林俊杰'),
          ], LocalSortMode.byArtist);
      expect(
        <String>[for (final Map<String, Object?> f in out) '${f['artist']}'],
        <String>['周杰伦', '林俊杰', '陈奕迅'],
      );
    });

    test('按时长：已知时长降序（最长在前），缺失时长置底', () {
      final List<Map<String, Object?>> out =
          sortLocalAudio(<Map<String, Object?>>[
            _file(title: '短', duration: 180000),
            _file(title: '未知'),
            _file(title: '长', duration: 240000),
          ], LocalSortMode.byDuration);
      expect(_titles(out), <String>['长', '短', '未知']);
    });

    test('按时长：同时长回退按标题（缺失时长之间同理）', () {
      // 回退同样走码元序：'快'(0x5FEB) < '慢'(0x6162)
      final List<Map<String, Object?>> out = sortLocalAudio(
        <Map<String, Object?>>[_file(title: '慢歌'), _file(title: '快歌')],
        LocalSortMode.byDuration,
      );
      expect(_titles(out), <String>['快歌', '慢歌']);
    });

    test('比较器可直接用于 List.sort（与 sortLocalAudio 结果一致）', () {
      final List<Map<String, Object?>> input = <Map<String, Object?>>[
        _file(title: '晴天', artist: '周杰伦'),
        _file(title: 'ABC'),
        _file(title: '七里香', artist: '周杰伦'),
      ];
      final List<Map<String, Object?>> manual = List.of(input)
        ..sort((a, b) => compareLocalAudio(LocalSortMode.byTitle, a, b));
      expect(
        _titles(manual),
        _titles(sortLocalAudio(input, LocalSortMode.byTitle)),
      );
    });

    test('模式标签文案（页头按钮 + 排序弹层选项共用）', () {
      expect(localSortModeLabel(LocalSortMode.defaultOrder), '默认排序');
      expect(localSortModeLabel(LocalSortMode.byTitle), '按标题');
      expect(localSortModeLabel(LocalSortMode.byArtist), '按歌手');
      expect(localSortModeLabel(LocalSortMode.byDuration), '按时长');
    });
  });

  group('云盘上传文件名取尾适配（第三十八批：从文件管理器选择）', () {
    test('Windows 反斜杠路径取尾', () {
      expect(AudioFilePicker.baseName(r'C:\Users\me\Music\晴天.mp3'), '晴天.mp3');
    });

    test('Unix 正斜杠路径取尾（Android SAF 返回路径）', () {
      expect(
        AudioFilePicker.baseName('/storage/emulated/0/Music/demo.flac'),
        'demo.flac',
      );
    });

    test('混合分隔符（Windows 上部分程序返回正斜杠路径）', () {
      expect(AudioFilePicker.baseName(r'C:/Music\song.wav'), 'song.wav');
    });

    test('无分隔符（纯文件名）原样返回', () {
      expect(AudioFilePicker.baseName('plain.mp3'), 'plain.mp3');
    });

    test('尾分隔符边界：取尾为空（上层走「文件不可用，已跳过」分支）', () {
      expect(AudioFilePicker.baseName(r'C:\dir\'), '');
      expect(AudioFilePicker.baseName('/dir/'), '');
    });
  });
}
