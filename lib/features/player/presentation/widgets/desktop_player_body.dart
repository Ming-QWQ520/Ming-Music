/// Windows/桌面端播放页（第三十八批：完全对齐 YesPlayMusic 播放页布局，
/// 仅参考其布局与视觉设计，Flutter 从零实现）：
///
///  - 背景：封面大图高斯模糊 + 深色遮罩由 full_player_page 外层
///    PlayerBackground 统一渲染，本组件内叠加 10% 黑纱罩压暗，
///    贴近 YesPlayMusic 的暗部观感；
///  - 顶栏：左侧收起键（向下箭头），右侧极简（分享）；
///  - 中部左右分栏：左「黑胶唱片」（盘面匀速旋转 + 唱针抬放，见
///    desktop/desktop_vinyl.dart），右「歌名 → 歌手·专辑（可点击）→
///    操作行（喜欢/下载/MV/更多）→ 滚动歌词」（见 desktop/desktop_lyrics.dart）；
///  - 底部：进度条（两端 m:ss，已播段高亮）+ 控制行 —— 模式键与音量
///    在两端、播放控制在中央（见 desktop/desktop_controls.dart）。
///
/// 仅桌面端（Windows/Linux/macOS）使用；移动端保持原播放页布局。
/// 公开接口不变：`const DesktopPlayerBody()` 可 const 构造。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/platform_actions.dart';
import '../../../../core/widgets/app_notify.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../library/data/download_service.dart';
import '../../../library/domain/track.dart';
import '../../providers/player_providers.dart';
import '../player_more_sheet.dart';
import 'desktop/desktop_controls.dart';
import 'desktop/desktop_lyrics.dart';
import 'desktop/desktop_vinyl.dart';

/// 桌面端播放页主体（YesPlayMusic 布局）
class DesktopPlayerBody extends ConsumerWidget {
  const DesktopPlayerBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // YesPlayMusic 同款压暗纱罩：外层封面模糊之上再叠 10% 黑
          const IgnorePointer(child: ColoredBox(color: Color(0x1A000000))),
          SafeArea(
            child: Column(
              children: <Widget>[
                _DesktopTopBar(track: track),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Row(
                      children: <Widget>[
                        // 左：黑胶唱片（约页面高度一半，居左偏中）
                        const Expanded(flex: 5, child: DesktopVinyl()),
                        const SizedBox(width: 48),
                        // 右：歌名 / 歌手·专辑 / 操作行 / 滚动歌词
                        const Expanded(flex: 6, child: _DesktopInfoPane()),
                      ],
                    ),
                  ),
                ),
                // 底部：进度条行 + 控制行
                const DesktopBottomBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- 顶栏

class _DesktopTopBar extends StatelessWidget {
  const _DesktopTopBar({required this.track});

  final Track? track;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: <Widget>[
          const SizedBox(width: 16),
          DesktopHoverIconButton(
            icon: Icons.keyboard_arrow_down_rounded,
            iconSize: 26,
            tooltip: '收起',
            onTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          ),
          const Spacer(),
          // 右侧极简：仅保留分享（系统分享/剪贴板，与移动端一致）
          if (track != null)
            DesktopHoverIconButton(
              icon: Icons.ios_share_rounded,
              iconSize: 20,
              tooltip: '分享给好友',
              onTap: () => showDesktopShare(context, track!),
            ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  /// 桌面分享：系统分享/剪贴板（share_to_friend_sheet 依赖移动端布局，
  /// 桌面端直达系统分享链路）
  static void showDesktopShare(BuildContext context, Track track) {
    final int id = track.neteaseId ?? 0;
    unawaited(
      PlatformActions.shareText(
        '${track.title} - ${track.artist}'
        '${id > 0 ? ' https://music.163.com/#/song?id=$id' : ''}',
      ),
    );
  }
}

// ---------------------------------------------------------------- 右列

class _DesktopInfoPane extends ConsumerWidget {
  const _DesktopInfoPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final int? artistId = track?.artistId;
    final String album = track?.album ?? '';

    if (track == null) {
      return const Center(
        child: Text(
          '未在播放',
          style: TextStyle(color: Colors.white60, fontSize: 16),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 8),
        // 歌名（YesPlayMusic：30px 超粗字重，单行截断）
        Text(
          track.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),
        // 歌手 · 专辑（可点击跳转）
        Row(
          children: <Widget>[
            Flexible(
              child: _DesktopLinkText(
                text: track.artist,
                onTap: artistId == null || artistId <= 0
                    ? null
                    : () => context.push(
                        '/artist/$artistId?name=${Uri.encodeComponent(track.artist)}',
                      ),
              ),
            ),
            if (album.isNotEmpty && album != '单曲') ...<Widget>[
              Text(
                ' · ',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 13.5,
                ),
              ),
              Flexible(
                child: _DesktopLinkText(
                  text: album,
                  onTap: () =>
                      context.push('/search?kw=${Uri.encodeComponent(album)}'),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        // 操作行：喜欢 / 下载 / MV / 更多
        _DesktopActionsRow(track: track),
        const SizedBox(height: 8),
        // 歌词（YesPlayMusic 式滚动歌词：当前行放大高亮居中）
        const Expanded(child: DesktopYpmLyrics()),
        const SizedBox(height: 6),
      ],
    );
  }
}

/// 歌手 / 专辑可点击文本（链接色，YesPlayMusic 的链接样式）
class _DesktopLinkText extends StatelessWidget {
  const _DesktopLinkText({required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color c = Colors.white.withValues(alpha: 0.62);
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: onTap == null ? c : AppConstants.brandColor,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// 操作行：喜欢 / 下载 / MV / 更多（YesPlayMusic 同款图标排布）
class _DesktopActionsRow extends ConsumerStatefulWidget {
  const _DesktopActionsRow({required this.track});

  final Track track;

  @override
  ConsumerState<_DesktopActionsRow> createState() => _DesktopActionsRowState();
}

class _DesktopActionsRowState extends ConsumerState<_DesktopActionsRow> {
  bool _downloading = false;

  @override
  Widget build(BuildContext context) {
    final Track track = widget.track;
    final int id = track.neteaseId ?? 0;
    final bool liked =
        id > 0 &&
        ref.watch(
          authProvider.select((AuthState s) => s.likedIds.contains(id)),
        );
    final bool hasMv = (track.mvId ?? 0) > 0;

    return Row(
      children: <Widget>[
        // 喜欢
        IconButton(
          tooltip: liked ? '取消喜欢' : '喜欢',
          onPressed: id <= 0
              ? null
              : () async {
                  final String? error = await ref
                      .read(authProvider.notifier)
                      .toggleLikeSong(id);
                  if (!mounted) return;
                  AppNotify.show(error ?? '已更新喜欢状态');
                },
          icon: Icon(
            liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 20,
            color: liked ? AppConstants.brandColor : Colors.white70,
          ),
        ),
        const SizedBox(width: 4),
        // 下载
        IconButton(
          tooltip: '下载',
          onPressed: _downloading
              ? null
              : () async {
                  setState(() => _downloading = true);
                  final DownloadResult r = await downloadTrack(ref, track);
                  if (!mounted) return;
                  setState(() => _downloading = false);
                  AppNotify.show(r.ok ? '已下载到 Music/MingMusic' : '下载失败');
                },
          icon: _downloading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(
                  Icons.download_rounded,
                  size: 20,
                  color: Colors.white70,
                ),
        ),
        const SizedBox(width: 4),
        // MV
        if (hasMv)
          IconButton(
            tooltip: '播放 MV',
            onPressed: () => context.push(
              '/mv/${track.mvId}?title=${Uri.encodeComponent(track.title)}',
            ),
            icon: const Icon(
              Icons.movie_outlined,
              size: 20,
              color: Colors.white70,
            ),
          ),
        const SizedBox(width: 4),
        // 更多（歌曲百科 / 相似漫游 / 音质等完整功能）
        IconButton(
          tooltip: '更多操作',
          onPressed: () => showPlayerMoreSheet(context),
          icon: const Icon(
            Icons.more_horiz_rounded,
            size: 20,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
