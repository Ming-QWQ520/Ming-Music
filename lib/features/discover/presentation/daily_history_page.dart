/// 历史日推页（第三十六批 home.md 新功能）：
///
///  - /history/recommend/songs → 可用日期列表（横滑日期胶囊）；
///  - /history/recommend/songs/detail?date=yyyy-MM-dd → 当日推荐歌曲；
///  - 点击任意歌曲行 → 整日入队播放（queueTitle=历史日推 · 日期）。
///
/// 需登录：未登录提示登录（与每日推荐同语义）。
library;

import 'package:flutter/material.dart'
    hide
        AlertDialog,
        AppBar,
        ColorScheme,
        FilledButton,
        IconButton,
        OutlinedButton,
        Slider,
        Switch,
        TextButton,
        TextField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' hide Colors, Theme, ThemeMode;

import '../../../core/widgets/cover_image.dart';
import '../../../core/widgets/ming_settings_ui.dart';
import '../../auth/presentation/login_sheet.dart';
import '../../auth/providers/auth_providers.dart';
import '../../../core/api/netease_models.dart' show Song;
import '../../discover/data/netease_providers.dart';
import '../../library/domain/track.dart';
import '../../player/providers/player_providers.dart';

/// 历史日推可用日期（登录后可拉；失败/未登录回空列表）
final FutureProvider<List<String>> historyRecommendDatesProvider =
    FutureProvider<List<String>>(
  (Ref ref) => ref.read(neteaseRepositoryProvider).historyRecommendDates(),
);

/// 指定日期的历史日推歌曲
final FutureProviderFamily<List<Song>, String> historyRecommendSongsProvider =
    FutureProvider.family<List<Song>, String>(
  (Ref ref, String date) =>
      ref.read(neteaseRepositoryProvider).historyRecommendSongs(date),
);

class DailyHistoryPage extends ConsumerStatefulWidget {
  const DailyHistoryPage({super.key});

  @override
  ConsumerState<DailyHistoryPage> createState() => _DailyHistoryPageState();
}

class _DailyHistoryPageState extends ConsumerState<DailyHistoryPage> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final List<String>? dates = ref.read(historyRecommendDatesProvider).value;
      if (dates != null && dates.isNotEmpty && _selected == null) {
        setState(() => _selected = dates.first);
      }
    });
  }

  void _playDate(List<Song> songs, String date) {
    ref.read(playerProvider.notifier).playSongs(
      <Track>[for (final Song s in songs) s.toTrack()],
      queueTitle: '历史日推 · $date',
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool loggedIn = ref.watch(
      authProvider.select((AuthState s) => s.loggedIn),
    );
    final AsyncValue<List<String>> dates =
        ref.watch(historyRecommendDatesProvider);

    return MingPage(
      title: '历史日推',
      leading: const MingBackButton(),
      body: !loggedIn
          ? MingEmpty(
              title: '还没有登录',
              message: '登录后可以查看往期每日推荐',
              action: FilledButton(
                onPressed: () => showLoginSheet(context),
                child: const Text('去登录'),
              ),
            )
          : dates.when(
              loading: () => const Center(child: ActivityIndicator(size: 24)),
              error: (Object e, StackTrace _) => Center(
                child: MingEmpty(
                  title: '加载失败',
                  message: '$e\n下拉重试',
                ),
              ),
              data: (List<String> list) {
                if (list.isEmpty) {
                  return const Center(
                    child: MingEmpty(
                      title: '暂无历史日推',
                      message: '登录满一天后会有往期推荐数据',
                    ),
                  );
                }
                final String selected = _selected ?? list.first;
                return _HistoryBody(
                  dates: list,
                  selected: selected,
                  onSelected: (String d) => setState(() => _selected = d),
                  onPlayAll: _playDate,
                );
              },
            ),
    );
  }
}

class _HistoryBody extends ConsumerWidget {
  const _HistoryBody({
    required this.dates,
    required this.selected,
    required this.onSelected,
    required this.onPlayAll,
  });

  final List<String> dates;
  final String selected;
  final ValueChanged<String> onSelected;
  final void Function(List<Song> songs, String date) onPlayAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Song>> songs =
        ref.watch(historyRecommendSongsProvider(selected));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // 日期胶囊横滑
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            itemCount: dates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int index) {
              final String d = dates[index];
              final bool active = d == selected;
              return PressSurface(
                fill: active
                    ? context.colorScheme.primary.withValues(alpha: 0.16)
                    : context.colorScheme.onSurface.withValues(alpha: 0.06),
                shape: AppShape.full,
                onPressed: () => onSelected(d),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Text(
                    d,
                    style: AppTextStyle.footnote
                        .of(context, emphasized: active)
                        .copyWith(
                          color: active
                              ? context.colorScheme.primary
                              : context.colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: songs.when(
            loading: () => const Center(child: ActivityIndicator(size: 24)),
            error: (Object e, StackTrace _) =>
                Center(child: MingEmpty(title: '加载失败', message: '$e')),
            data: (List<Song> list) {
              if (list.isEmpty) {
                return const Center(
                  child: MingEmpty(title: '当日无推荐歌曲'),
                );
              }
              return ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  8,
                  4,
                  8,
                  MediaQuery.paddingOf(context).bottom + 24,
                ),
                itemCount: list.length + 1,
                itemBuilder: (BuildContext context, int index) {
                  // 首行：整日播放入口
                  if (index == 0) {
                    return MingRow(
                      title: '播放全部（${list.length} 首）',
                      subtitle: '历史日推 · $selected',
                      leading: const Icon(Icons.play_circle_fill_rounded),
                      showChevron: false,
                      onPressed: () => onPlayAll(list, selected),
                    );
                  }
                  final Song song = list[index - 1];
                  return _HistorySongTile(
                    song: song,
                    onTap: () => onPlayAll(list, selected),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HistorySongTile extends StatelessWidget {
  const _HistorySongTile({required this.song, required this.onTap});

  final Song song;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MingRow(
      title: song.name,
      subtitle: song.artists.isEmpty ? null : song.artists,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: CoverImage(src: song.coverUrl, size: 44),
      ),
      showChevron: false,
      onPressed: onTap,
    );
  }
}
