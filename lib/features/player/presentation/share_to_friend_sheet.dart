/// 分享给好友面板（需求第二十九批）：
///
/// 播放页设置面板「分享」改弹本面板（样式对齐用户提供的参考图，
/// **最顶部为好友区**），替代旧的系统分享直达：
///  1. 好友区（顶部）：关注列表头像横向排列，点头像即以网易云私信
///     （POST /send/text，复用 MessageRepository.sendText）把歌曲分享
///     给该好友 —— 未登录引导登录，加载/空态友好兜底；
///  2. 更多分享区（底部）：系统分享 / 复制链接（分享文本与旧版一致：
///     「歌名 - 歌手 歌曲链接」）。
///
/// 数据源对齐好友页（Zephyr-Music social.ts 同源）：
///  GET /user/follows?uid=&limit=50 → follow[]。
library;

import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/netease_api.dart' show apiPayload;
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/platform_actions.dart';
import '../../../core/widgets/app_notify.dart';
import '../../../core/widgets/sheet_host.dart';
import '../../auth/presentation/login_sheet.dart' show showLoginSheet;
import '../../auth/providers/auth_providers.dart' show authProvider;
import '../../discover/data/netease_providers.dart' show neteaseApiProvider;
import '../../library/domain/track.dart';
import '../../listen/presentation/friends_page.dart' show FriendUser;
import '../../social/providers/message_providers.dart'
    show messageRepositoryProvider;

/// 弹出「分享给好友」面板
Future<void> showShareToFriendSheet(BuildContext context, Track track) {
  return showMingSheet<void>(
    context,
    isScrollControlled: true,
    barrierLabel: '分享给好友',
    builder: (BuildContext ctx) => _ShareToFriendSheet(track: track),
  );
}

class _ShareToFriendSheet extends ConsumerStatefulWidget {
  const _ShareToFriendSheet({required this.track});

  final Track track;

  @override
  ConsumerState<_ShareToFriendSheet> createState() =>
      _ShareToFriendSheetState();
}

class _ShareToFriendSheetState extends ConsumerState<_ShareToFriendSheet> {
  List<FriendUser> _friends = const <FriendUser>[];
  bool _loading = false;
  String _error = '';
  final Set<int> _sending = <int>{};

  /// 分享文本（与旧版系统分享一致）
  String get _shareText {
    final int? id = widget.track.neteaseId;
    return '${widget.track.title} - ${widget.track.artist}'
        '${id != null && id > 0 ? ' https://music.163.com/#/song?id=$id' : ''}';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_loadFriends());
    });
  }

  /// 登录态检查后拉取关注列表（好友区数据源）
  Future<void> _loadFriends() async {
    final auth = ref.read(authProvider);
    final int uid = auth.profile?.userId ?? 0;
    if (!auth.loggedIn || uid <= 0) {
      if (!mounted) return;
      setState(() {
        _friends = const <FriendUser>[];
        _error = '';
        _loading = false;
      });
      return;
    }
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final Map<String, Object?> res = await ref.read(neteaseApiProvider).get(
        '/user/follows',
        <String, String>{'uid': '$uid', 'limit': '50', 'offset': '0'},
      );
      final Map<String, Object?> data = apiPayload(res);
      final Object? follow = data['follow'];
      final List<FriendUser> list = <FriendUser>[
        if (follow is List<Object?>)
          for (final Object? item in follow)
            if (item is Map<String, Object?>) FriendUser.fromJson(item),
      ];
      if (!mounted) return;
      setState(() {
        _friends = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '好友加载失败：$e';
        _loading = false;
      });
    }
  }

  /// 分享给好友：网易云私信发送（成功提示 + 关闭面板）
  Future<void> _sendTo(FriendUser user) async {
    if (_sending.contains(user.userId)) return;
    setState(() => _sending.add(user.userId));
    try {
      final String? err = await ref
          .read(messageRepositoryProvider)
          .sendText(user.userId, _shareText);
      if (!mounted) return;
      if (err == null) {
        AppNotify.show(
            '已分享给 ${user.nickname.isEmpty ? '用户${user.userId}' : user.nickname}');
        Navigator.of(context).pop();
      } else {
        AppNotify.show(err);
      }
    } catch (e) {
      if (mounted) AppNotify.show('分享失败：$e');
    } finally {
      if (mounted) {
        setState(() => _sending.remove(user.userId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final auth = ref.watch(authProvider);
    final bool loggedIn = auth.loggedIn && (auth.profile?.userId ?? 0) > 0;

    return GlassSheet(
      maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // 拖拽条
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 6, bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // 标题 + 分享内容预览
          const Text(
            '分享',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.track.title} - ${widget.track.artist}',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),

          // ---------------- 好友区（最顶部） ----------------
          const _SectionLabel('好友'),
          const SizedBox(height: 10),
          if (!loggedIn)
            _StateBox(
              icon: Icons.person_outline_rounded,
              text: '登录后可分享给好友',
              actionLabel: '去登录',
              onAction: () {
                Navigator.of(context).pop();
                showLoginSheet(context);
              },
            )
          else if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 26),
              child: Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            )
          else if (_error.isNotEmpty)
            _StateBox(
              icon: Icons.cloud_off_rounded,
              text: _error,
              actionLabel: '重试',
              onAction: _loadFriends,
            )
          else if (_friends.isEmpty)
            const _StateBox(
              icon: Icons.people_outline_rounded,
              text: '还没有关注的好友，去发现页认识一些音乐同好吧',
            )
          else
            // 头像横向排列（点击头像即私信分享）
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                itemCount: _friends.length,
                separatorBuilder: (BuildContext _, int __) =>
                    const SizedBox(width: 14),
                itemBuilder: (BuildContext context, int index) {
                  final FriendUser user = _friends[index];
                  final bool busy = _sending.contains(user.userId);
                  return _FriendAvatar(
                    user: user,
                    busy: busy,
                    onTap: () => unawaited(_sendTo(user)),
                  );
                },
              ),
            ),
          const SizedBox(height: 12),
          Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
          const SizedBox(height: 12),

          // ---------------- 更多分享区 ----------------
          const _SectionLabel('更多分享'),
          const SizedBox(height: 6),
          _ShareRow(
            icon: Icons.ios_share_rounded,
            label: '系统分享',
            onTap: () async {
              Navigator.of(context).pop();
              await PlatformActions.shareText(_shareText);
            },
          ),
          _ShareRow(
            icon: Icons.copy_rounded,
            label: '复制链接',
            onTap: () async {
              final int? id = widget.track.neteaseId;
              await Clipboard.setData(ClipboardData(
                  text: id != null && id > 0
                      ? 'https://music.163.com/#/song?id=$id'
                      : _shareText));
              AppNotify.success('链接已复制');
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

/// 区块标签（好友 / 更多分享）
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// 状态占位（未登录 / 加载失败 / 空列表）
class _StateBox extends StatelessWidget {
  const _StateBox({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 30, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 12.5, color: theme.colorScheme.onSurfaceVariant),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppConstants.brandColor,
                side: BorderSide(
                    color: AppConstants.brandColor.withValues(alpha: 0.6)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              ),
              child: Text(actionLabel!, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ],
      ),
    );
  }
}

/// 好友头像项（横向排列，点击私信分享）
class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({
    required this.user,
    required this.busy,
    required this.onTap,
  });

  final FriendUser user;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String name =
        user.nickname.isEmpty ? '用户${user.userId}' : user.nickname;
    return InkWell(
      onTap: busy ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 58,
        child: Column(
          children: <Widget>[
            Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                      width: 1,
                    ),
                  ),
                  child: ClipOval(
                    child: user.avatarUrl.isEmpty
                        ? Container(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.16),
                            child: Icon(Icons.person_rounded,
                                size: 22,
                                color: theme.colorScheme.onSurfaceVariant),
                          )
                        : _FriendAvatarImage(url: user.avatarUrl),
                  ),
                ),
                if (busy)
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// 好友头像图片（netease CDN 加载失败/空值兜底占位）
class _FriendAvatarImage extends StatefulWidget {
  const _FriendAvatarImage({required this.url});

  final String url;

  @override
  State<_FriendAvatarImage> createState() => _FriendAvatarImageState();
}

class _FriendAvatarImageState extends State<_FriendAvatarImage> {
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Icon(Icons.person_rounded,
          size: 22, color: Theme.of(context).colorScheme.onSurfaceVariant);
    }
    return Image.network(
      // 与 UserAvatar 同源：网易 CDN 加浏览器 UA 参数规避 403
      '${widget.url}${widget.url.contains('?') ? '&' : '?'}param=96y96',
      fit: BoxFit.cover,
      errorBuilder: (BuildContext _, Object __, StackTrace? ___) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_failed) setState(() => _failed = true);
        });
        return Icon(Icons.person_rounded,
            size: 22, color: Theme.of(context).colorScheme.onSurfaceVariant);
      },
    );
  }
}

/// 更多分享行（系统分享 / 复制链接）
class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      dense: true,
      leading: Icon(icon, size: 22, color: AppConstants.brandColor),
      title: Text(label, style: const TextStyle(fontSize: 14.5)),
      trailing: Icon(Icons.chevron_right_rounded,
          size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
