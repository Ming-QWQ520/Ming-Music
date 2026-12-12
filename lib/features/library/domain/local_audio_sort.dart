/// 本地音乐排序纯函数（第三十八批：本地音乐页对齐 kgka_Music_hl）。
///
/// 对齐来源（kgka_Music_hl 实测）：
///  - playlist_detail_page `_SongSortMode`：页头「sort 图标 + 当前模式
///    标签」TextButton → 底部弹层「排序方式」选项列表（默认/按歌名/按歌手/
///    按专辑），本仓对齐为 默认/标题/歌手/时长 四模式；
///  - kgka 中文排序走 lpinyin 拼音库（PinyinUtils.comparePinyin）；
///    本仓不引第三方依赖，比较器为纯函数：文本按 UTF-16 码元序
///   （大小写不敏感，中文逐字码元比较，结果确定性）；
///  - 「默认」= 扫描原序（Android MediaStore / 桌面 BFS 扫描的原返回
///    顺序），即任务口径「简单起见用扫描原序作为默认」。
///
/// 输入数据形态与 `PlatformActions.localAudioFiles()` 返回对齐：
/// path / title / artist / album / duration(ms) / size。
library;

/// 本地音乐排序模式。
enum LocalSortMode {
  /// 扫描原序（不重排，等价 kgka 的「默认排序」）
  defaultOrder,

  /// 按标题（英文大小写不敏感，同键回退按歌手）
  byTitle,

  /// 按歌手（同键回退按标题）
  byArtist,

  /// 按时长（降序，最长在前；缺失时长置底）
  byDuration,
}

/// 模式中文标签（页头排序按钮 + 排序弹层选项共用，kgka 同款文案口径）。
String localSortModeLabel(LocalSortMode mode) => switch (mode) {
  LocalSortMode.defaultOrder => '默认排序',
  LocalSortMode.byTitle => '按标题',
  LocalSortMode.byArtist => '按歌手',
  LocalSortMode.byDuration => '按时长',
};

/// 文本比较键：小写化（英文大小写不敏感）；缺失字段归一为空串（置底）。
String _textKey(Map<String, Object?> file, String field) =>
    ('${file[field] ?? ''}').toLowerCase();

/// 时长 ms（缺失/非正数按 0 处理，见 [_byDuration] 置底逻辑）。
int _durationMs(Map<String, Object?> file) =>
    (file['duration'] as num?)?.toInt() ?? 0;

/// 文本双级比较：主键不同用主键，相同回退副键（保证确定性与稳定序）。
int _chain(String aKey, String bKey, String aFallback, String bFallback) {
  final int cmp = aKey.compareTo(bKey);
  if (cmp != 0) return cmp;
  return aFallback.compareTo(bFallback);
}

/// 排序比较器（纯函数，供测试与 [sortLocalAudio] 共用）。
///
/// 返回负数表示 [a] 应排在 [b] 之前。defaultOrder 恒返回 0（由
/// [sortLocalAudio] 直接返回原列表，规避 Dart List.sort 非稳定排序）。
int compareLocalAudio(
  LocalSortMode mode,
  Map<String, Object?> a,
  Map<String, Object?> b,
) => switch (mode) {
  LocalSortMode.defaultOrder => 0,
  LocalSortMode.byTitle => _chain(
    _textKey(a, 'title'),
    _textKey(b, 'title'),
    _textKey(a, 'artist'),
    _textKey(b, 'artist'),
  ),
  LocalSortMode.byArtist => _chain(
    _textKey(a, 'artist'),
    _textKey(b, 'artist'),
    _textKey(a, 'title'),
    _textKey(b, 'title'),
  ),
  LocalSortMode.byDuration => _byDuration(a, b),
};

/// 时长比较：已知时长降序（最长在前，便于定位长音频/无损大文件）；
/// 缺失时长（桌面端扫描无法从文件名解析 duration，恒为 null）置底，
/// 同为缺失或同时长时回退标题比较。
int _byDuration(Map<String, Object?> a, Map<String, Object?> b) {
  final int da = _durationMs(a);
  final int db = _durationMs(b);
  final bool aUnknown = da <= 0;
  final bool bUnknown = db <= 0;
  if (aUnknown && bUnknown) {
    return _textKey(a, 'title').compareTo(_textKey(b, 'title'));
  }
  if (aUnknown) return 1; // 缺失置底
  if (bUnknown) return -1;
  final int cmp = db.compareTo(da); // 降序
  if (cmp != 0) return cmp;
  return _textKey(a, 'title').compareTo(_textKey(b, 'title'));
}

/// 对扫描结果排序：返回新列表，不修改入参。
///
/// 「默认」= 扫描原序；其余模式为稳定排序 —— 经原索引兜底，同键记录
/// 保持扫描原相对顺序（Dart List.sort 非稳定，这里显式补稳定语义）。
List<Map<String, Object?>> sortLocalAudio(
  List<Map<String, Object?>> files,
  LocalSortMode mode,
) {
  if (mode == LocalSortMode.defaultOrder) {
    return List<Map<String, Object?>>.of(files);
  }
  final List<int> order = <int>[for (int i = 0; i < files.length; i++) i];
  order.sort((int a, int b) {
    final int cmp = compareLocalAudio(mode, files[a], files[b]);
    return cmp != 0 ? cmp : a.compareTo(b);
  });
  return <Map<String, Object?>>[for (final int i in order) files[i]];
}
