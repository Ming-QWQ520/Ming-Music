/// 本地音乐（MediaStore 音频库扫描 + 本地播放）。
///
/// 第三十八批：页面对齐 kgka_Music_hl「本地音乐」页设计（参考仓库
/// lib/ui/pages/local_songs_page.dart / playlist_detail_page 实测提炼）：
///  - 头部：AppBar 大标题「本地音乐」（my_music_page 同款 22/w900）；
///    「播放全部」行可点击（kgka _Actions：播放圆标 + 数量，点击从 0 起
///    装载整表进队列）+ 右侧排序入口（kgka：sort 图标 + 当前模式标签）；
///  - 排序：showMingSheet 底部弹层四模式（默认/标题/歌手/时长，kgka
///    「排序方式」弹层同构），比较器纯函数见 domain/local_audio_sort.dart；
///  - 列表项：46px 圆角音符封面位（本地文件无封面）+ 标题 + 歌手·专辑
///    副行 + 右侧时长；点击从该曲起装载整表播放；长按弹操作 sheet
///   （下一首播放 / 删除本地文件[仅桌面]）；
///  - 重新扫描：AppBar action（扫描中转圈，对齐 kgka AppBar 扫描态）；
///  - 空态：居中图标 + 说明 + 重新扫描按钮（kgka _buildEmptyState 同构）。
///
/// 「加入歌单」说明：网易云歌单接口需要网易云曲目 id，本地文件无 id，
/// showAddToPlaylistSheet 会以「该歌曲暂不支持添加到歌单」拒绝，故本地
/// 长按菜单不接入该项（保留 下一首播放 + 删除本地文件）。
///
/// 第十五批需求保留：授权同意并扫描成功后，将歌曲总数持久化
///（localMusicCountProvider），我的页「本地音乐」tile 副标题同步显示。
library;

import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/duration_utils.dart' show DurationX;
import '../../../core/utils/platform_actions.dart';
import '../../../core/widgets/app_notify.dart';
import '../../../core/widgets/sheet_host.dart' show GlassSheet, showMingSheet;
import '../data/local_music_count.dart' show localMusicCountProvider;
import '../domain/local_audio_sort.dart';
import '../domain/track.dart';
import '../../player/providers/player_providers.dart';

class LocalMusicPage extends ConsumerStatefulWidget {
  const LocalMusicPage({super.key});

  @override
  ConsumerState<LocalMusicPage> createState() => _LocalMusicPageState();
}

class _LocalMusicPageState extends ConsumerState<LocalMusicPage> {
  List<Map<String, Object?>>? _files;
  bool _denied = false;

  /// 第三十八批：当前排序模式（默认 = 扫描原序）
  LocalSortMode _sortMode = LocalSortMode.defaultOrder;

  /// 删除本地文件仅桌面端开放（Android MediaStore 无法直接删文件）
  bool get _canDeleteLocalFile =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  /// 是否正在扫描（_files 尚未返回且未处于授权拒绝态）
  bool get _scanning => _files == null && !_denied;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Android 13+ 读音频 = READ_MEDIA_AUDIO；12- = READ_EXTERNAL_STORAGE；
    // Windows/Linux/macOS 桌面端无需运行时权限，直接扫描。
    bool granted = false;
    if (!kIsWeb && Platform.isAndroid) {
      try {
        final PermissionStatus s = await Permission.audio.request();
        granted = s.isGranted;
        if (!granted) {
          final PermissionStatus s2 = await Permission.storage.request();
          granted = s2.isGranted;
        }
      } catch (_) {
        granted = false;
      }
    } else {
      granted = true;
    }
    if (!granted) {
      if (mounted) setState(() => _denied = true);
      return;
    }
    final List<Map<String, Object?>> files =
        await PlatformActions.localAudioFiles();
    if (!mounted) return;
    setState(() {
      _files = files;
      _denied = false;
    });
    // 第十五批需求：授权同意 + 扫描成功 → 持久化总数供我的页显示
    ref.read(localMusicCountProvider.notifier).set(files.length);
  }

  /// 重新扫描（AppBar 刷新按钮 / 空态按钮共用）
  void _rescan() {
    setState(() => _files = null);
    _load();
  }

  List<Track> _asTracks(List<Map<String, Object?>> files) => <Track>[
    for (final Map<String, Object?> f in files)
      Track(
        // Android MediaStore 记录带 id；桌面扫描无 id，用路径保唯一
        //（Track 相等性按 id 判定，桌面全表共用 id 会破坏「下一首播放」）
        id: 'local_${f['id'] ?? f['path'] ?? ''}',
        title: '${f['title'] ?? '未知曲目'}',
        artist: '${f['artist'] ?? '未知歌手'}',
        album: '${f['album'] ?? '本地音乐'}',
        source: '${f['path'] ?? ''}',
        durationMs: (f['duration'] as num?)?.toInt(),
        isNetwork: false,
        isCustom: false,
      ),
  ];

  /// 点击列表项 / 播放全部：从 [index] 起装载整表进队列
  void _playAt(List<Map<String, Object?>> sortedFiles, int index) {
    if (sortedFiles.isEmpty) return;
    ref
        .read(playerProvider.notifier)
        .playSongs(
          _asTracks(sortedFiles),
          startIndex: index,
          queueTitle: '本地音乐',
        );
  }

  /// 排序方式弹层（kgka playlist_detail「排序方式」同构，showMingSheet 承载）
  Future<void> _showSortSheet() async {
    final LocalSortMode? selected = await showMingSheet<LocalSortMode>(
      context,
      builder: (BuildContext ctx) => _SortModeSheet(current: _sortMode),
    );
    if (selected == null || !mounted || selected == _sortMode) return;
    setState(() => _sortMode = selected);
  }

  /// 长按列表项：歌曲操作 sheet（showMingSheet）
  Future<void> _showSongActions(Map<String, Object?> file) async {
    final Track track = _asTracks(<Map<String, Object?>>[file]).first;
    await showMingSheet<void>(
      context,
      isScrollControlled: true,
      barrierLabel: '本地歌曲操作',
      builder: (BuildContext ctx) => _LocalSongActionsSheet(
        track: track,
        canDeleteLocal: _canDeleteLocalFile,
        onPlayNext: () async {
          Navigator.of(ctx).pop();
          // 「下一首播放」：插入当前曲目之后，不打断正在播放的歌曲
          final String? error = await ref
              .read(playerProvider.notifier)
              .insertNext(track);
          AppNotify.show(error ?? '已添加到下一首播放');
        },
        onDeleteLocal: _canDeleteLocalFile
            ? () {
                Navigator.of(ctx).pop();
                _deleteLocalFile(file);
              }
            : null,
      ),
    );
  }

  /// 删除本地文件（仅桌面端入口）：确认框 → File delete → 列表与计数同步
  Future<void> _deleteLocalFile(Map<String, Object?> file) async {
    final String path = '${file['path'] ?? ''}';
    final String title = '${file['title'] ?? '未知曲目'}';
    if (path.isEmpty) {
      AppNotify.show('文件路径不可用');
      return;
    }
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('删除本地文件'),
        content: Text('将从磁盘永久删除「$title」，此操作不可恢复。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppConstants.brandColor,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final File f = File(path);
      if (f.existsSync()) f.deleteSync();
      // 从列表移除（按路径匹配）并同步我的页计数
      final List<Map<String, Object?>> rest = <Map<String, Object?>>[
        for (final Map<String, Object?> e
            in _files ?? const <Map<String, Object?>>[])
          if ('${e['path'] ?? ''}' != path) e,
      ];
      setState(() => _files = rest);
      ref.read(localMusicCountProvider.notifier).set(rest.length);
      AppNotify.success('已删除本地文件');
    } on FileSystemException catch (e) {
      // 预期类型：文件被占用/无写权限等文件系统错误
      AppNotify.error('删除失败：${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text(
          '本地音乐',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        actions: <Widget>[
          // 对齐 kgka：扫描中在 AppBar 显示转圈，否则给刷新入口
          if (_scanning)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              tooltip: '重新扫描',
              icon: const Icon(Icons.refresh_rounded, size: 22),
              onPressed: _rescan,
            ),
        ],
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_denied) {
      // 授权拒绝态（kgka 空态同构：大图标 + 标题 + 说明 + 动作按钮）
      return _EmptyState(
        icon: Icons.folder_off_rounded,
        title: '需要「音频」权限',
        subtitle: '授予「音频」权限后，即可扫描并播放设备上的本地音乐',
        actions: <Widget>[
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppConstants.brandColor,
            ),
            onPressed: _load,
            child: const Text('重试授权'),
          ),
          TextButton(onPressed: openAppSettings, child: const Text('前往系统设置')),
        ],
      );
    }
    final List<Map<String, Object?>>? files = _files;
    if (files == null) {
      return const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.6),
        ),
      );
    }
    if (files.isEmpty) {
      // 空态（需求）：未找到本地音乐 + 说明（Android 需要音频权限）+ 重新扫描
      return _EmptyState(
        icon: Icons.library_music_outlined,
        title: '未找到本地音乐',
        subtitle: 'Android 端需要授予「音频」权限\n桌面端请确认音乐目录中存在音频文件',
        actions: <Widget>[
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppConstants.brandColor,
            ),
            onPressed: _rescan,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('重新扫描'),
          ),
        ],
      );
    }
    final List<Map<String, Object?>> sorted = sortLocalAudio(files, _sortMode);
    return Column(
      children: <Widget>[
        // 头部：播放全部（可点击，含图标 + 数量）+ 右侧排序入口
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _playAt(sorted, 0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Row(
                      children: <Widget>[
                        CircleAvatar(
                          radius: 17,
                          backgroundColor: AppConstants.brandColor,
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          '播放全部',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '共 ${sorted.length} 首',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // 对齐 kgka _Actions：sort 图标 + 当前模式标签（品牌红）
              TextButton.icon(
                onPressed: _showSortSheet,
                style: TextButton.styleFrom(
                  foregroundColor: AppConstants.brandColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.sort_rounded, size: 16),
                label: Text(
                  localSortModeLabel(_sortMode),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            // 第十六批：底部留白防 Mini 条遮挡末尾行
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 96,
            ),
            itemCount: sorted.length,
            itemBuilder: (BuildContext context, int index) {
              final Map<String, Object?> f = sorted[index];
              return ListTile(
                leading: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.6,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.music_note_rounded, size: 22),
                ),
                title: Text(
                  '${f['title'] ?? '未知曲目'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15),
                ),
                subtitle: Text(
                  '${f['artist'] ?? '未知歌手'} · ${f['album'] ?? '本地音乐'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: Text(
                  Duration(
                    milliseconds: (f['duration'] as num?)?.toInt() ?? 0,
                  ).clock,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                onTap: () => _playAt(sorted, index),
                onLongPress: () => _showSongActions(f),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// 排序方式弹层（kgka「排序方式」同构：标题 + 选项列表 + 当前项高亮勾选）。
class _SortModeSheet extends StatelessWidget {
  const _SortModeSheet({required this.current});

  final LocalSortMode current;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return GlassSheet(
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(height: 10),
            Text(
              '排序方式',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            for (final LocalSortMode mode in LocalSortMode.values)
              ListTile(
                visualDensity: VisualDensity.compact,
                title: Text(
                  localSortModeLabel(mode),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: mode == current
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: mode == current
                        ? AppConstants.brandColor
                        : theme.colorScheme.onSurface,
                  ),
                ),
                trailing: mode == current
                    ? const Icon(
                        Icons.check_rounded,
                        color: AppConstants.brandColor,
                        size: 20,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(mode),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// 本地歌曲操作 sheet（长按；对齐 song_actions_sheet 结构：横铺头部 + 行）。
class _LocalSongActionsSheet extends StatelessWidget {
  const _LocalSongActionsSheet({
    required this.track,
    required this.onPlayNext,
    required this.canDeleteLocal,
    this.onDeleteLocal,
  });

  final Track track;
  final VoidCallback onPlayNext;
  final bool canDeleteLocal;
  final VoidCallback? onDeleteLocal;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 360),
      decoration: const BoxDecoration(
        color: AppConstants.darkSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // 横铺头部：音符封面位 + 歌名（下方歌手·专辑）
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.music_note_rounded,
                      size: 22,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          track.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Colors.white10),
            _ActionRow(
              icon: Icons.queue_music_rounded,
              label: '下一首播放',
              onTap: onPlayNext,
            ),
            if (canDeleteLocal)
              _ActionRow(
                icon: Icons.delete_outline_rounded,
                label: '删除本地文件',
                color: const Color(0xFFFF6B6B),
                onTap: onDeleteLocal,
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

/// 操作行（song_actions_sheet._ActionRow 同款样式）。
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final bool disabled = onTap == null;
    return ListTile(
      visualDensity: VisualDensity.compact,
      leading: Icon(
        icon,
        size: 22,
        color: disabled
            ? (color ?? Colors.white70).withValues(alpha: 0.35)
            : color ?? Colors.white70,
      ),
      title: Text(
        label,
        style: TextStyle(fontSize: 15, color: disabled ? Colors.white38 : null),
      ),
      onTap: onTap,
    );
  }
}

/// 空态/授权态（kgka _buildEmptyState 同构：大图标 + 标题 + 说明 + 按钮）。
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: 72,
              color: colors.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.6,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            ...actions,
          ],
        ),
      ),
    );
  }
}
