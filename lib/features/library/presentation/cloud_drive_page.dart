/// 音乐云盘：列表 / 播放 / 删除 / 上传本地音乐。
///
/// 第十五批需求：数据源接全局 [cloudDriveProvider]（登录后由 app.dart
/// 自动预热）—— 打开即显示已同步的歌曲，无需每次进页重新拉取；
/// 上传/删除后 invalidate 触发重新同步。
library;

import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/api/netease_api.dart' show ApiException;
import '../../../core/api/netease_models.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/audio_file_picker.dart';
import '../../../core/utils/duration_utils.dart';
import '../../../core/utils/platform_actions.dart';
import '../../../core/widgets/sheet_host.dart';
import '../../auth/presentation/login_sheet.dart';
import '../../auth/providers/auth_providers.dart';
import '../../discover/data/netease_providers.dart';
import '../../discover/presentation/widgets/song_actions_sheet.dart';
import '../../library/domain/track.dart';
import '../../player/providers/player_providers.dart';

import '../../../core/widgets/app_notify.dart';

class CloudDrivePage extends ConsumerStatefulWidget {
  const CloudDrivePage({super.key});

  @override
  ConsumerState<CloudDrivePage> createState() => _CloudDrivePageState();
}

class _CloudDrivePageState extends ConsumerState<CloudDrivePage> {
  int? _deletingId;

  /// 上传后本地补拉（invalidate 共享 provider 即重新同步）
  Future<void> _refresh() async {
    ref.invalidate(cloudDriveProvider);
  }

  void _playAt(List<CloudSong> songs, int index) {
    if (songs.isEmpty) return;
    ref
        .read(playerProvider.notifier)
        .playSongs(
          <Track>[for (final CloudSong c in songs) c.song.toTrack()],
          startIndex: index,
          queueTitle: '音乐云盘',
        );
  }

  Future<void> _delete(CloudSong item) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('删除云盘歌曲'),
        content: Text('确定从云盘删除「${item.song.name}」吗？'),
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
    if (ok != true) return;
    setState(() => _deletingId = item.song.id);
    try {
      await ref.read(neteaseRepositoryProvider).cloudDelete(item.song.id);
      if (!mounted) return;
      AppNotify.show('已删除');
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      setState(() => _deletingId = null);
      AppNotify.show('删除失败：$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('音乐云盘'),
        actions: <Widget>[
          // 需求：音乐云盘增加上传本地音乐功能
          IconButton(
            tooltip: '上传本地音乐',
            icon: const Icon(Icons.cloud_upload_outlined, size: 22),
            onPressed: auth.loggedIn ? _showLocalAudioPicker : null,
          ),
          IconButton(
            tooltip: '刷新',
            icon: const Icon(Icons.refresh_rounded, size: 22),
            onPressed: _refresh,
          ),
        ],
      ),
      body: !auth.loggedIn
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(
                    Icons.cloud_outlined,
                    size: 48,
                    color: Colors.white24,
                  ),
                  const SizedBox(height: 12),
                  const Text('登录后可查看音乐云盘'),
                  const SizedBox(height: 14),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppConstants.brandColor,
                    ),
                    onPressed: () => showLoginSheet(context),
                    child: const Text('去登录'),
                  ),
                ],
              ),
            )
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    // 第十五批需求：消费全局云盘快照（登录后已预热，打开即显示）
    final AsyncValue<CloudDriveSnapshot> snap = ref.watch(cloudDriveProvider);
    return snap.when(
      loading: () => const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.6),
        ),
      ),
      error: (Object e, StackTrace _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              '加载失败：$e',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _refresh, child: const Text('重试')),
          ],
        ),
      ),
      data: (CloudDriveSnapshot data) => _buildList(data.$1, data.$2),
    );
  }

  Widget _buildList(List<CloudSong> songs, CloudDriveInfo info) {
    if (songs.isEmpty) {
      return Center(
        child: Text(
          '云盘暂无歌曲\n在网页端或客户端上传后即可在此播放',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 13.5,
            height: 1.6,
          ),
        ),
      );
    }
    return Column(
      children: <Widget>[
        // 需求：云盘顶部显示总歌曲数与总容量
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.cloud_rounded,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '共 ${info.count} 首 · 已用 ${_sizeTotal(info.size)}'
                  '${info.maxSize > 0 ? ' / ${_sizeTotal(info.maxSize)}' : ''}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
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
              Text(
                '播放全部 (${songs.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppConstants.brandColor,
            onRefresh: _refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              // 第十六批：底部留白防 Mini 条遮挡末尾行
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 96,
              ),
              itemCount: songs.length,
              itemBuilder: (BuildContext context, int index) {
                final CloudSong item = songs[index];
                final Song s = item.song;
                return ListTile(
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.cloud_done_outlined, size: 22),
                  ),
                  title: Text(
                    s.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15),
                  ),
                  subtitle: Text(
                    '${s.artists} · ${_sizeText(item.fileSize)}'
                    ' · ${Duration(milliseconds: s.durationMs ?? 0).clock}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  trailing: _deletingId == s.id
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          tooltip: '删除',
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          onPressed: () => _delete(item),
                        ),
                  onTap: () => _playAt(songs, index),
                  onLongPress: () => showSongActionsSheet(context, s.toTrack()),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  static String _sizeText(int bytes) {
    if (bytes <= 0) return '未知大小';
    final double mb = bytes / 1024 / 1024;
    if (mb >= 1) return '${mb.toStringAsFixed(1)}MB';
    return '${(bytes / 1024).round()}KB';
  }

  // ---------------------------------------------------------------- 上传

  /// 需求：上传本地音乐 —— 拉起本地音频选择列表，选中后直接上传至云盘。
  ///
  /// 第三十八批：新增「从文件管理器选择」入口（file_picker，Android 走
  /// SAF 不依赖媒体库权限）—— 即使未授权 / 未扫描到本地音乐，也照常
  /// 打开弹层保留该入口；文件名取尾适配复用 [AudioFilePicker.baseName]。
  Future<void> _showLocalAudioPicker() async {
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
    final List<Map<String, Object?>> files = granted
        ? await PlatformActions.localAudioFiles()
        : const <Map<String, Object?>>[];
    if (!mounted) return;
    await showMingSheet<void>(
      context,
      isScrollControlled: true,
      barrierLabel: '选择要上传的本地音乐',
      builder: (BuildContext ctx) => _LocalAudioPickerSheet(
        files: files,
        scanDenied: !granted,
        onPick: (Map<String, Object?> file) => _uploadFile(file),
        onPickExternalPath: (String path) => _uploadExternalPath(path),
      ),
    );
  }

  Future<void> _uploadFile(Map<String, Object?> file) async {
    final String path = '${file['path'] ?? ''}';
    final String name = path.isEmpty
        ? '${file['title'] ?? '未命名'}.mp3'
        : AudioFilePicker.baseName(path);
    await _upload(path, name);
  }

  /// 第三十八批：「从文件管理器选择」的上传入口（任意音频文件）。
  Future<void> _uploadExternalPath(String path) async {
    final String name = AudioFilePicker.baseName(path);
    await _upload(path, name);
  }

  /// 共用上传流程：进度弹窗（禁中途误触关闭）→ cloudUpload → 刷新云盘列表。
  Future<void> _upload(String path, String name) async {
    if (path.isEmpty || !name.contains('.')) {
      if (!mounted) return;
      AppNotify.show('文件不可用，已跳过');
      return;
    }
    // 上传进度弹窗（文件体积大时耗时较长，禁止中途误触关闭）
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) => PopScope<void>(
        canPop: false,
        child: AlertDialog(
          title: const Text('正在上传'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 18),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.6),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    try {
      await ref.read(neteaseRepositoryProvider).cloudUpload(path, name);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop(); // 关进度弹窗
      AppNotify.show('已上传「$name」到云盘');
      await _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      AppNotify.show('上传失败：${e.message}');
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      AppNotify.show('上传失败：$e');
    }
  }

  /// 容量展示（GB/MB 自适应；需求：云盘显示总容量）
  static String _sizeTotal(int bytes) {
    if (bytes <= 0) return '0B';
    final double gb = bytes / 1024 / 1024 / 1024;
    if (gb >= 1) return '${gb.toStringAsFixed(gb >= 10 ? 0 : 1)}GB';
    final double mb = bytes / 1024 / 1024;
    if (mb >= 1) return '${mb.toStringAsFixed(0)}MB';
    return '${(bytes / 1024).round()}KB';
  }
}

// ---------------------------------------------------------------- 上传选择弹层

/// 本地音频选择列表（上传到云盘）：MediaStore 扫描结果，选中即上传。
///
/// 第三十八批：列表第一项为「从文件管理器选择…」入口（file_picker，
/// 桌面 / Android SAF 均可用，不依赖媒体库扫描授权）。
class _LocalAudioPickerSheet extends StatelessWidget {
  const _LocalAudioPickerSheet({
    required this.files,
    required this.onPick,
    required this.scanDenied,
    required this.onPickExternalPath,
  });

  final List<Map<String, Object?>> files;
  final ValueChanged<Map<String, Object?>> onPick;

  /// 未授予媒体库权限（仅影响扫描列表，「从文件管理器选择」仍可用）
  final bool scanDenied;
  final ValueChanged<String> onPickExternalPath;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.68,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Row(
                children: <Widget>[
                  const Text(
                    '选择要上传的本地音乐',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white60,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  scanDenied
                      ? '未授予「音频」权限，可从文件管理器选择文件上传'
                      : files.isEmpty
                      ? '未扫描到本地音乐，可从文件管理器选择文件上传'
                      : '上传需要登录态，大文件耗时较长，请保持网络畅通',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                // 第十六批：底部留白防 Mini 条遮挡末尾行
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom + 96,
                ),
                // 第三十八批：第 0 行固定为「从文件管理器选择」入口
                itemCount: files.length.clamp(0, 500) + 1,
                separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
                itemBuilder: (BuildContext ctx, int index) {
                  // 第三十八批：第 0 行 = 「从文件管理器选择」入口
                  if (index == 0) {
                    return ListTile(
                      dense: true,
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.folder_open_outlined,
                          size: 20,
                          color: Colors.white70,
                        ),
                      ),
                      title: const Text(
                        '从文件管理器选择…',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '支持任意音频文件，无需媒体库权限',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 12,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.upload_rounded,
                        size: 18,
                        color: Colors.white38,
                      ),
                      onTap: () async {
                        Navigator.of(context).pop();
                        // 第三十八批：拉起系统文件管理器（file_picker），
                        // 选中后走与本地扫描相同的上传流程
                        final String? path =
                            await AudioFilePicker.pickAudioPath();
                        if (path != null) onPickExternalPath(path);
                      },
                    );
                  }
                  final Map<String, Object?> f = files[index - 1];
                  final String title = '${f['title'] ?? '未知曲目'}';
                  final String artist = '${f['artist'] ?? '未知歌手'}';
                  final int? size = (f['size'] as num?)?.toInt();
                  return ListTile(
                    dense: true,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.music_note_rounded,
                        size: 20,
                        color: Colors.white70,
                      ),
                    ),
                    title: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    subtitle: Text(
                      artist +
                          (size != null && size > 0
                              ? ' · ${_fmtSize(size)}'
                              : ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.45),
                        fontSize: 12,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.upload_rounded,
                      size: 18,
                      color: Colors.white38,
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      onPick(f);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _fmtSize(int bytes) {
    final double mb = bytes / 1024 / 1024;
    if (mb >= 1) return '${mb.toStringAsFixed(1)}MB';
    return '${(bytes / 1024).round()}KB';
  }
}
