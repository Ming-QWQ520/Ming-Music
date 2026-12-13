/// 唱片架页（第四十五批需求：Android 端增加 Windows 端同款「唱片书架式
/// 图书馆」与「3D Coverflow」双视图）：
///
///  - 书架模式（对应 Windows 端 library 唱片书架）：专辑以书脊形式陈列
///    在木架上，选中的唱片从架上拉出展示大封面；底部发行年份时间轴
///    滑杆（参考效果图：中央大封面，两侧书脊，年份时间轴）；
///  - 流动模式（对应 Windows 端 CoverflowPage）：3D Coverflow 轮播 ——
///    中央封面正对观众带倒影，两侧封面透视后退渐隐，背景随中央封面
///    主色渐变（参考效果图：中央大封面 + 播放键，透视轮播）；
///  - 数据：网易云「收藏的专辑」（/album/sublist，分页拉全）；
///  - 交互：左右拖动沿架浏览（松手按速度圆整吸附），年份时间轴滑杆
///    直接定位，点击中央封面进入专辑详情，播放键入队播放整张专辑，
///    点击侧封面吸附到该专辑；
///  - 视图切换：右上角图标在 书架 / 流动 间切换。
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/netease_models.dart' show AlbumDetail, Song;
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/cover_image.dart'
    show CoverImage, CoverSize, fetchBytes;
import '../../auth/data/netease_auth_repository.dart' show NeteaseUserAlbum;
import '../../auth/providers/auth_providers.dart';
import '../../discover/data/netease_repository.dart';
import '../../discover/data/netease_providers.dart' show neteaseRepositoryProvider;
import '../../player/services/dominant_color.dart' show extractDominantColor;
import '../../player/providers/player_providers.dart';
import '../../library/domain/track.dart';

// ───────────────────────────── 数据层 ─────────────────────────────

/// 收藏的专辑（唱片架数据源）：未登录 → 空表
final FutureProvider<List<NeteaseUserAlbum>> recordShelfAlbumsProvider =
    FutureProvider<List<NeteaseUserAlbum>>((Ref ref) async {
      final bool loggedIn = ref.watch(
        authProvider.select((AuthState s) => s.loggedIn),
      );
      if (!loggedIn) return const <NeteaseUserAlbum>[];
      final int uid = ref.watch(
        authProvider.select((AuthState s) => s.profile?.userId ?? 0),
      );
      if (uid <= 0) return const <NeteaseUserAlbum>[];
      return ref.read(neteaseAuthRepositoryProvider).userAlbums(uid);
    });

/// 当前浏览位置（小数页码，跨模式共享，供中央主色等派生使用）
final StateProvider<double> recordShelfIndexProvider = StateProvider<double>(
  (Ref ref) => 0,
);

/// 视图模式：true = 3D 流动（Coverflow），false = 唱片书架
final StateProvider<bool> recordShelfFlowModeProvider = StateProvider<bool>(
  (Ref ref) => false,
);

/// 封面主色缓存（URL → Color，唱片架流动模式背景用）
final Map<String, Color> _albumColorCache = <String, Color>{};

Future<Uint8List?> _coverBytes(String url) =>
    fetchBytes(url, CoverSize.original);

/// 指定专辑封面的主色（提取失败 → null，调用方回退中性暗色）
Future<Color?> _albumColor(String url) async {
  if (url.isEmpty || !url.startsWith('http')) return null;
  final Color? cached = _albumColorCache[url];
  if (cached != null) return cached;
  final Uint8List? bytes = await _coverBytes(url);
  if (bytes == null) return null;
  final Color? color = await extractDominantColor(bytes);
  if (color != null) _albumColorCache[url] = color;
  return color;
}

/// 唱片架中央专辑主色（流动模式背景渐变；select 圆整防拖动逐帧重取色）
final AutoDisposeFutureProvider<Color?> recordCenterColorProvider =
    FutureProvider.autoDispose<Color?>((Ref ref) async {
      final List<NeteaseUserAlbum> albums =
          ref.watch(recordShelfAlbumsProvider).valueOrNull ??
          const <NeteaseUserAlbum>[];
      // 只跟圆整后的位置（拖动过程中颜色不闪换）
      final int index = ref.watch(
        recordShelfIndexProvider.select((double v) => v.round()),
      ).clamp(0, math.max(0, albums.length - 1));
      if (albums.isEmpty) return null;
      return _albumColor(albums[index].coverUrl);
    });

// ───────────────────────────── 页面 ─────────────────────────────

class RecordShelfPage extends ConsumerStatefulWidget {
  const RecordShelfPage({super.key});

  @override
  ConsumerState<RecordShelfPage> createState() => _RecordShelfPageState();
}

class _RecordShelfPageState extends ConsumerState<RecordShelfPage>
    with SingleTickerProviderStateMixin {
  /// 连续浏览位置（小数索引；拖动/滑杆/点击侧封面都驱动它）
  late final AnimationController _ctrl = AnimationController.unbounded(
    vsync: this,
  )..addListener(() {
      if (mounted) {
        setState(() {});
        ref.read(recordShelfIndexProvider.notifier).state = _ctrl.value;
      }
    });

  /// 每张唱片对应的拖动距离（逻辑像素）
  static const double _dragPx = 112.0;

  int _count = 0;
  bool _initialized = false;

  void _ensureInit(int count) {
    _count = count;
    if (_initialized || count == 0) return;
    _initialized = true;
    final double saved = ref.read(recordShelfIndexProvider);
    _ctrl.value = saved.clamp(0.0, (count - 1).toDouble());
  }

  void _fling(double velocity) {
    // 按松手速度圆整目标：0.12s 内的惯性行程
    final double projected = _ctrl.value - velocity * 0.12 / _dragPx;
    _animateTo(projected.round().toDouble());
  }

  void _animateTo(double target) {
    if (_count == 0) return;
    final double clamped = target.clamp(0.0, (_count - 1).toDouble());
    final double distance = (clamped - _ctrl.value).abs();
    _ctrl.animateTo(
      clamped,
      duration: Duration(milliseconds: (240 + distance * 60).round()),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _playAlbum(NeteaseUserAlbum album) async {
    try {
      final AlbumDetail detail = await ref
          .read(neteaseRepositoryProvider)
          .albumDetail(album.id);
      final List<Song> tracks = detail.tracks;
      if (!mounted || tracks.isEmpty) return;
      await ref
          .read(playerProvider.notifier)
          .playSongs(
            <Track>[for (final Song s in tracks) s.toTrack()],
            startIndex: 0,
            queueTitle: '专辑：${album.name}',
          );
    } catch (_) {
      // 播放失败静默（专辑下架等）；详情入口仍可用
    }
  }

  void _openAlbum(NeteaseUserAlbum album) {
    context.push('/album/${album.id}?name=${Uri.encodeComponent(album.name)}');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<NeteaseUserAlbum>> albumsAsync = ref.watch(
      recordShelfAlbumsProvider,
    );
    final bool flowMode = ref.watch(recordShelfFlowModeProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          '唱片架',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: flowMode ? '切换为唱片书架' : '切换为 3D 流动',
            icon: Icon(
              flowMode ? Icons.album_rounded : Icons.view_carousel_rounded,
              size: 23,
            ),
            onPressed: () =>
                ref.read(recordShelfFlowModeProvider.notifier).state = !flowMode,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: albumsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppConstants.brandColor),
        ),
        error: (Object e, StackTrace _) => _RetryBody(
          message: '唱片架加载失败，请检查网络后重试',
          onRetry: () => ref.invalidate(recordShelfAlbumsProvider),
        ),
        data: (List<NeteaseUserAlbum> albums) {
          if (albums.isEmpty) {
            final bool loggedIn = ref.watch(
              authProvider.select((AuthState s) => s.loggedIn),
            );
            return _EmptyBody(loggedIn: loggedIn);
          }
          _ensureInit(albums.length);
          final int index = _ctrl.value.round().clamp(0, albums.length - 1);
          final NeteaseUserAlbum current = albums[index];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (DragUpdateDetails d) {
              _ctrl.value = (_ctrl.value - d.delta.dx / _dragPx).clamp(
                0.0,
                (albums.length - 1).toDouble(),
              );
            },
            onHorizontalDragEnd: (DragEndDetails d) =>
                _fling(d.primaryVelocity ?? 0),
            child: Column(
              children: <Widget>[
                // 顶部统计条（对应效果图 Songs/Albums 分类标签风格）
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
                  child: Row(
                    children: <Widget>[
                      _CountChip(label: '专辑', count: albums.length, active: true),
                      const SizedBox(width: 8),
                      Text(
                        '收藏的专辑',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: flowMode
                      ? _CoverflowView(
                          albums: albums,
                          page: _ctrl.value,
                          onCenterTap: () => _openAlbum(current),
                          onPlay: () => _playAlbum(current),
                          onSelect: (int i) => _animateTo(i.toDouble()),
                        )
                      : _ShelfView(
                          albums: albums,
                          page: _ctrl.value,
                          onCenterTap: () => _openAlbum(current),
                          onSelect: (int i) => _animateTo(i.toDouble()),
                        ),
                ),
                // 中央信息区：专辑名 / 歌手 · 年份 / 播放键
                _AlbumInfo(
                  album: current,
                  onPlay: () => _playAlbum(current),
                ),
                // 年份时间轴滑杆（书架模式）
                if (!flowMode && albums.length > 1)
                  _TimelineSlider(
                    albums: albums,
                    page: _ctrl.value,
                    onChanged: (double v) => _ctrl.value = v,
                    onChangeEnd: (double v) => _animateTo(v.round().toDouble()),
                  )
                else
                  const SizedBox(height: 18),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ───────────────────────────── 子组件 ─────────────────────────────

/// 3D Coverflow 视图（对应 Windows 端 CoverflowPage）
class _CoverflowView extends ConsumerWidget {
  const _CoverflowView({
    required this.albums,
    required this.page,
    required this.onCenterTap,
    required this.onPlay,
    required this.onSelect,
  });

  final List<NeteaseUserAlbum> albums;
  final double page;
  final VoidCallback onCenterTap;
  final VoidCallback onPlay;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Size size = MediaQuery.sizeOf(context);
    final double cover = (size.width * 0.56).clamp(180.0, 280.0);
    final double spacing = cover * 0.62;
    final Color? tint = ref.watch(recordCenterColorProvider).valueOrNull;
    final int center = page.round().clamp(0, albums.length - 1);

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // 背景：中央封面主色纵向渐变（参考图：深色背景随专辑色调）
        AnimatedContainer(
          duration: const Duration(milliseconds: 420),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                if (tint != null)
                  tint.withValues(alpha: 0.34)
                else
                  Colors.white.withValues(alpha: 0.04),
                Colors.black.withValues(alpha: 0.85),
                Colors.black,
              ],
              stops: const <double>[0, 0.55, 1],
            ),
          ),
        ),
        // 模糊中央封面放大作背景纹理
        Positioned.fill(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
            child: Transform.scale(
              scale: 1.6,
              child: Center(
                child: CoverImage(
                  src: albums[center].coverUrl,
                  size: 320,
                  radius: 0,
                  coverSize: CoverSize.large,
                ),
              ),
            ),
          ),
        ),
        // 轮播主体
        LayoutBuilder(
          builder: (BuildContext ctx, BoxConstraints cons) {
            final double cy = cons.maxHeight * 0.42;
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: <Widget>[
                for (int i = center - 4; i <= center + 4; i++)
                  if (i >= 0 && i < albums.length)
                    Positioned(
                      left:
                          cons.maxWidth / 2 + (i - page) * spacing - cover / 2,
                      top: cy - cover / 2,
                      width: cover,
                      height: cover * 1.4,
                      child: _buildAlbum(
                        i,
                        cover,
                        spacing,
                        cy,
                      ),
                    ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildAlbum(int i, double cover, double spacing, double cy) {
    final double d = i - page;
    final double t = d.abs().clamp(0.0, 1.0);
    final bool isCenter = t < 0.5;
    // 透视：侧封面绕 Y 旋转后退 + 缩小（轮子式轮播观感）
    final double angle = math.max(0.0, t - 0.35) * 1.2 * (d < 0 ? 1 : -1);
    final double scale = 1 - 0.34 * t;
    final Matrix4 m = Matrix4.identity()
      ..setEntry(3, 2, 0.0014)
      ..rotateY(angle)
      ..scale(scale, scale, 1.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => isCenter ? onCenterTap() : onSelect(i),
      child: Opacity(
        opacity: (1 - 0.55 * t).clamp(0.0, 1.0),
        child: Transform(
          alignment: Alignment.center,
          transform: m,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // 封面 + 中央播放键（参考图：中央大封面带播放键）
              Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  CoverImage(
                    src: albums[i].coverUrl,
                    size: cover,
                    radius: 10,
                    coverSize: CoverSize.large,
                  ),
                  if (isCenter) _PlayBadge(onPlay: onPlay),
                ],
              ),
              // 倒影（中央封面）
              if (isCenter)
                SizedBox(
                  width: cover,
                  height: cover * 0.30,
                  child: Opacity(
                    opacity: 0.20,
                    child: ClipRect(
                      child: Transform.flip(
                        flipY: true,
                        child: CoverImage(
                          src: albums[i].coverUrl,
                          size: cover,
                          radius: 10,
                          coverSize: CoverSize.large,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 唱片书架视图（对应 Windows 端 library 唱片书架）
class _ShelfView extends StatelessWidget {
  const _ShelfView({
    required this.albums,
    required this.page,
    required this.onCenterTap,
    required this.onSelect,
  });

  final List<NeteaseUserAlbum> albums;
  final double page;
  final VoidCallback onCenterTap;
  final ValueChanged<int> onSelect;

  static const double _spineStep = 58.0;
  static const double _spineH = 212.0;
  static const double _coverSize = 168.0;

  @override
  Widget build(BuildContext context) {
    final int center = page.round().clamp(0, albums.length - 1);
    return LayoutBuilder(
      builder: (BuildContext ctx, BoxConstraints cons) {
        final double w = cons.maxWidth;
        final double h = cons.maxHeight;
        final double lineY = h * 0.64; // 木架前沿 y
        return SizedBox.expand(
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              // 背景微光
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Colors.white.withValues(alpha: 0.03),
                      Colors.black,
                    ],
                  ),
                ),
              ),
              // 书脊（近处两侧渐隐；选中的唱片被拉出到架上方）
              for (int i = center - 9; i <= center + 9; i++)
                if (i >= 0 && i < albums.length)
                  Positioned(
                    left:
                        w / 2 + (i - page) * _spineStep - _spineStep / 2 + 3,
                    top: lineY - _spineH + _liftOf(i),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i),
                      child: Opacity(
                        opacity: (1 - 0.42 * (i - page).abs().clamp(0.0, 1.0))
                            .clamp(0.25, 1.0),
                        child: _AlbumSpine(album: albums[i], height: _spineH),
                      ),
                    ),
                  ),
              // 木架层板
              Positioned(
                left: -12,
                right: -12,
                top: lineY,
                child: const _ShelfPlank(),
              ),
              // 拉出的唱片：中央大封面（点击进专辑详情）
              Positioned(
                left: w / 2 - _coverSize / 2,
                top: lineY - _spineH - _coverSize * 0.62,
                child: GestureDetector(
                  onTap: onCenterTap,
                  child: _PulledCover(album: albums[center]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  double _liftOf(int i) {
    // 离中心越近的唱片被轻微抬起（书架「抽出」感）
    final double t = (i - page).abs().clamp(0.0, 1.0);
    return (1 - t) * 6.0;
  }
}

/// 专辑书脊：封面窄切片 + 年份 + 竖排标题
class _AlbumSpine extends StatelessWidget {
  const _AlbumSpine({required this.album, required this.height});

  final NeteaseUserAlbum album;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: height,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(6),
          bottom: Radius.circular(2),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(6),
          bottom: Radius.circular(2),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // 封面竖向切片（书脊即封面窄条）
            CoverImage(
              src: album.coverUrl,
              size: 160,
              radius: 0,
              coverSize: CoverSize.small,
            ),
            Container(color: Colors.black.withValues(alpha: 0.30)),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 10, left: 2),
                  child: RotatedBox(
                    quarterTurns: 1,
                    child: SizedBox(
                      width: height - 20,
                      child: Text(
                        '${album.name} · ${album.artist}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Text(
                    album.year > 0 ? '${album.year}' : '',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.62),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 木架层板
class _ShelfPlank extends StatelessWidget {
  const _ShelfPlank();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 16,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF8A6247),
            Color(0xFF5C3D2A),
            Color(0xFF3E2818),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(3),
          topRight: Radius.circular(3),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
    );
  }
}

/// 拉出展示的中央大封面
class _PulledCover extends StatelessWidget {
  const _PulledCover({required this.album});

  final NeteaseUserAlbum album;

  static const double size = 168;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 28,
            offset: const Offset(0, 14),
            spreadRadius: -6,
          ),
        ],
      ),
      child: CoverImage(
        src: album.coverUrl,
        size: size,
        radius: 12,
        coverSize: CoverSize.large,
      ),
    );
  }
}

/// 中央播放键（效果图：封面上圆形播放/暂停键）
class _PlayBadge extends ConsumerWidget {
  const _PlayBadge({required this.onPlay});

  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool playing = ref.watch(
      playerProvider.select((PlayerState s) => s.playing),
    );
    return GestureDetector(
      onTap: onPlay,
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.42),
          border: Border.all(color: Colors.white54, width: 1.6),
        ),
        child: Icon(
          playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }
}

/// 中央信息区：专辑名 / 歌手 · 年份 + 播放键
class _AlbumInfo extends StatelessWidget {
  const _AlbumInfo({required this.album, required this.onPlay});

  final NeteaseUserAlbum album;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      if (album.artist.isNotEmpty) album.artist,
      if (album.year > 0) '${album.year}',
      if (album.size > 0) '${album.size}首',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  album.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Material(
            color: AppConstants.brandColor,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: onPlay,
              child: const SizedBox(
                width: 46,
                height: 46,
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 年份时间轴滑杆（书架模式）
class _TimelineSlider extends StatelessWidget {
  const _TimelineSlider({
    required this.albums,
    required this.page,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final List<NeteaseUserAlbum> albums;
  final double page;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final int max = albums.length - 1;
    // 年份分组标记（每组首个年份位置）
    final List<(double, String)> marks = <(double, String)>[];
    int lastYear = -1;
    for (int i = 0; i < albums.length; i++) {
      final int y = albums[i].year;
      if (y > 0 && y != lastYear) {
        marks.add((i.toDouble(), '$y'));
        lastYear = y;
      }
    }
    final double trackWidth = MediaQuery.sizeOf(context).width - 52 - 26 * 2;
    final int current = page.round().clamp(0, max);
    final String currentYear = albums[current].year > 0
        ? '${albums[current].year}'
        : '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 2, 26, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 18,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                for (final (double pos, String label) in marks)
                  Positioned(
                    left: (max == 0 ? 0 : pos / max) * trackWidth,
                    child: Text(
                      label,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.42),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 22,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 8,
                ),
                overlayShape: const RoundSliderOverlayShape(
                  overlayRadius: 14,
                ),
                activeTrackColor: AppConstants.brandColor,
                inactiveTrackColor: Colors.white24,
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: page.clamp(0.0, max.toDouble()),
                max: max.toDouble(),
                onChanged: onChanged,
                onChangeEnd: onChangeEnd,
              ),
            ),
          ),
          if (currentYear.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                currentYear,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 统计胶囊（参考效果图顶部 Songs 1,284 / Albums 56 标签）
class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.label,
    required this.count,
    required this.active,
  });

  final String label;
  final int count;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: active
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: active ? Colors.white38 : Colors.white10),
      ),
      child: Text(
        count >= 0 ? '$label $count' : label,
        style: TextStyle(
          color: active ? Colors.white : Colors.white54,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// 空态（未登录 / 无收藏专辑）
class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.loggedIn});

  final bool loggedIn;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.album_rounded,
            size: 64,
            color: Colors.white.withValues(alpha: 0.22),
          ),
          const SizedBox(height: 14),
          Text(
            loggedIn ? '还没有收藏的专辑' : '登录后展示你的唱片架',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            loggedIn ? '在专辑页点击收藏，专辑会陈列到这里的书架上' : '收藏的专辑将以唱片书架与 3D 流动展示',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// 重试态
class _RetryBody extends StatelessWidget {
  const _RetryBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            message,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('重试'),
          ),
        ],
      ),
    );
  }
}
