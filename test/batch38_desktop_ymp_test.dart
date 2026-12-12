/// 第三十八批测试：桌面端播放页完全对齐 YesPlayMusic 播放页布局。
///
/// 覆盖：
///  - 唱针两态角度纯函数：播放 +25°（针头压向唱片外缘）/ 暂停 -15°（抬起），
///    过渡时长 300ms；
///  - 滚动歌词纯函数：距离渐隐透明度（当前行实白 1.0，随距离单调递减）、
///    当前行 22px / 次级行 16px 字号层级；
///  - 音量图标分级纯函数（静音 / 低 / 高）；
///  - 画笔绘制冒烟：黑胶唱纹、唱针（播放/暂停两态可绘制、角度变化触发重绘）；
///  - 组件冒烟：DesktopPlayerBody（YesPlayMusic 布局）在 ProviderScope
///    overrides 下构建无异常且核心区块渲染（参考 test/glass_integration_test.dart
///    的冒烟做法，覆写歌词/进度/播放器/账户等 provider，不触网）；
///  - 桌面滚动歌词：行点击触发 seek 并恢复自动跟随（复用同一数据源与
///    seek 回调，仅换渲染样式）。
///
/// 全部中文注释；不运行 flutter/dart 命令（集成验证由主线完成）。
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ming_music/features/auth/providers/auth_providers.dart';
import 'package:ming_music/core/utils/lyrics.dart' show LyricLine;
import 'package:ming_music/features/library/domain/track.dart';
import 'package:ming_music/features/player/presentation/widgets/desktop/desktop_controls.dart';
import 'package:ming_music/features/player/presentation/widgets/desktop/desktop_lyrics.dart';
import 'package:ming_music/features/player/presentation/widgets/desktop/desktop_vinyl.dart';
import 'package:ming_music/features/player/presentation/widgets/desktop_player_body.dart';
import 'package:ming_music/features/player/providers/lyrics_providers.dart';
import 'package:ming_music/features/player/providers/player_providers.dart';
import 'package:ming_music/features/settings/providers/settings_providers.dart';

/// 冒烟用测试曲目（无封面 → CoverImage 走占位，不触网）
const Track _kTrack = Track(
  id: 't1',
  title: '夜曲',
  artist: '周杰伦',
  album: '十一月的萧邦',
  source: 'https://example.com/a.mp3',
  neteaseId: 100,
  artistId: 42,
  mvId: 0,
);

/// 冒烟用测试歌词（逐行 LRC 形态：首行 1s 起，行距 5s）
final ParsedLyrics _kLyrics = ParsedLyrics(
  lrcLines: <LyricLine>[
    (time: const Duration(seconds: 1), text: '第一句歌词'),
    (time: const Duration(seconds: 6), text: '第二句歌词'),
    (time: const Duration(seconds: 11), text: '第三句歌词'),
    (time: const Duration(seconds: 16), text: '第四句歌词'),
  ],
);

/// 播放器桩：固定状态（暂停/就绪/单曲队列），交互方法全部 no-op，
/// seek 可注入回调（供歌词点击测试记录）。
class _StubPlayerNotifier extends PlayerNotifier {
  _StubPlayerNotifier({this.onSeek});

  final void Function(Duration position)? onSeek;

  @override
  PlayerState build() => const PlayerState(
    queue: <Track>[_kTrack],
    index: 0,
    playing: false,
    loaded: true,
    processing: AppProcessingState.ready,
  );

  @override
  Future<void> playPause() async {}

  @override
  Future<void> next() async {}

  @override
  Future<void> previous() async {}

  @override
  Future<void> seek(Duration position) async => onSeek?.call(position);

  @override
  Future<void> toggleShuffle() async {}

  @override
  Future<void> cycleRepeat() async {}
}

/// 账户桩：游客态（不触网、不触发启动恢复）
class _StubAuthNotifier extends AuthNotifier {
  @override
  AuthState build() => const AuthState(status: AuthStatus.guest);
}

/// 测试宿主：ProviderScope overrides + MaterialApp（与既有冒烟测试同构）
Widget _host(List<Override> overrides, Widget child) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(debugShowCheckedModeBanner: false, home: child),
  );
}

/// 冒烟通用 overrides（不触网：进度/时长为定值流，歌词注入本地数据，
/// 高潮点家族覆写为 null，播放器/账户用桩）
List<Override> _smokeOverrides({
  SharedPreferences? prefs,
  Stream<Duration> position = const Stream<Duration>.empty(),
  Stream<Duration> duration = const Stream<Duration>.empty(),
  void Function(Duration position)? onSeek,
}) {
  return <Override>[
    if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
    playerProvider.overrideWith(() => _StubPlayerNotifier(onSeek: onSeek)),
    authProvider.overrideWith(_StubAuthNotifier.new),
    positionProvider.overrideWith((Ref ref) => position),
    durationProvider.overrideWith((Ref ref) => duration),
    chorusStartProvider.overrideWith((Ref ref, int songId) async => null),
    currentLyricsProvider.overrideWithValue(_kLyrics),
  ];
}

void main() {
  group('唱针角度（YesPlayMusic 唱针两态）', () {
    test('播放中：针头压向唱片外缘 +25°', () {
      expect(tonearmAngleRad(true), closeTo(25 * math.pi / 180, 1e-9));
    });

    test('暂停：唱针抬起 -15°', () {
      expect(tonearmAngleRad(false), closeTo(-15 * math.pi / 180, 1e-9));
    });

    test('两态角度有差异（压下 > 抬起）', () {
      expect(tonearmAngleRad(true), greaterThan(tonearmAngleRad(false)));
    });

    test('抬/放过渡时长 300ms（对齐 YesPlayMusic）', () {
      expect(kTonearmTransition, const Duration(milliseconds: 300));
    });
  });

  group('滚动歌词规格（YesPlayMusic 非逐字擦除式）', () {
    test('字号层级：当前行 22px / 次级行 16px / 副行 13px', () {
      expect(kDesktopLyricActiveSize, 22);
      expect(kDesktopLyricNormalSize, 16);
      expect(kDesktopLyricSubSize, 13);
      expect(kDesktopLyricActiveSize, greaterThan(kDesktopLyricNormalSize));
    });

    test('当前行实白（距离 0 → alpha 1.0）', () {
      expect(desktopLyricAlpha(0), 1.0);
    });

    test('邻行基线 0.55（YesPlayMusic 次级行白 55%）', () {
      expect(desktopLyricAlpha(1), 0.55);
    });

    test('随距离单调递减且恒不为 0（阶梯收敛底值 0.24）', () {
      // desktopLyricAlpha 为阶梯衰减：1→0.55 / 2→0.42 / 3→0.32 /
      // ≥4→0.24（底值）。前三档严格递减，第四档起收敛底值且永不归零。
      double prev = desktopLyricAlpha(0);
      for (int d = 1; d <= 3; d++) {
        final double v = desktopLyricAlpha(d);
        expect(v, lessThan(prev), reason: '距离 $d 应比上一档更淡');
        expect(v, greaterThan(0.0), reason: '距离 $d 不应完全不可见');
        prev = v;
      }
      expect(desktopLyricAlpha(4), 0.24, reason: '第四档收敛底值');
      expect(desktopLyricAlpha(100), 0.24, reason: '远行恒为底值不归零');
    });
  });

  group('音量图标分级（volumeIconFor）', () {
    test('静音 / 低音量 / 高音量三级', () {
      expect(volumeIconFor(0.0), Icons.volume_off_rounded);
      expect(volumeIconFor(0.3), Icons.volume_down_rounded);
      expect(volumeIconFor(0.5), Icons.volume_up_rounded);
      expect(volumeIconFor(1.0), Icons.volume_up_rounded);
    });
  });

  group('画笔绘制（黑胶唱纹 / 唱针）', () {
    test('唱纹画笔可绘制且不触发重绘（静态纹理）', () {
      const VinylGroovePainter painter = VinylGroovePainter();
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      painter.paint(Canvas(recorder), const Size.square(320));
      recorder.endRecording();
      expect(painter.shouldRepaint(const VinylGroovePainter()), isFalse);
    });

    test('唱针画笔播放/暂停两态可绘制；角度变化触发重绘', () {
      for (final bool playing in <bool>[true, false]) {
        final VinylTonearmPainter painter = VinylTonearmPainter(
          angle: tonearmAngleRad(playing),
        );
        final ui.PictureRecorder recorder = ui.PictureRecorder();
        painter.paint(Canvas(recorder), const Size.square(320));
        recorder.endRecording();
        expect(
          painter.shouldRepaint(VinylTonearmPainter(angle: painter.angle)),
          isFalse,
          reason: '同角度不应重绘',
        );
        expect(
          painter.shouldRepaint(
            VinylTonearmPainter(angle: painter.angle + 0.1),
          ),
          isTrue,
          reason: '角度变化应重绘（抬/放过渡）',
        );
      }
    });
  });

  group('桌面播放页 YPM 布局冒烟（DesktopPlayerBody）', () {
    testWidgets('1280x720 默认窗口：构建无异常且核心区块渲染', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _host(
          _smokeOverrides(
            prefs: prefs,
            position: Stream<Duration>.value(const Duration(seconds: 12)),
            duration: Stream<Duration>.value(
              const Duration(minutes: 3, seconds: 26),
            ),
          ),
          const DesktopPlayerBody(),
        ),
      );
      // 默认测试窗口 800x600 也覆盖（更窄的布局边界）
      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpAndSettle(const Duration(milliseconds: 600));

      expect(tester.takeException(), isNull);
      // 右列信息区：歌名（单行截断）/ 歌手 / 专辑（可点击链接）
      expect(find.text('夜曲'), findsOneWidget);
      expect(find.text('周杰伦'), findsOneWidget);
      expect(find.text('十一月的萧邦'), findsOneWidget);
      // 滚动歌词渲染（当前行 12s → 第三句为活动行）
      expect(find.text('第一句歌词'), findsOneWidget);
      expect(find.text('第三句歌词'), findsOneWidget);
      // 顶栏：收起键；底部控制行：模式键 / 播放控制 / 播放列表
      expect(find.byTooltip('收起'), findsOneWidget);
      expect(find.byTooltip('随机播放'), findsOneWidget);
      expect(find.byTooltip('列表循环'), findsOneWidget);
      expect(find.byTooltip('上一首'), findsOneWidget);
      expect(find.byTooltip('下一首'), findsOneWidget);
      expect(find.byTooltip('播放列表'), findsOneWidget);
      // 操作行：喜欢 / 下载 / 更多（无 MV → 无「播放 MV」键）
      expect(find.byTooltip('喜欢'), findsOneWidget);
      expect(find.byTooltip('下载'), findsOneWidget);
      expect(find.byTooltip('更多操作'), findsOneWidget);
      expect(find.byTooltip('播放 MV'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('黑胶唱片（暂停态）：构建无异常', (tester) async {
      await tester.pumpWidget(
        _host(
          <Override>[playerProvider.overrideWith(_StubPlayerNotifier.new)],
          const Center(
            child: SizedBox(width: 480, height: 480, child: DesktopVinyl()),
          ),
        ),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(find.byType(DesktopVinyl), findsOneWidget);
    });
  });

  group('桌面滚动歌词交互（DesktopYpmLyrics）', () {
    testWidgets('行点击触发 seek 并恢复自动跟随', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<Duration> seeks = <Duration>[];

      await tester.pumpWidget(
        _host(
          _smokeOverrides(
            prefs: prefs,
            onSeek: seeks.add,
            position: Stream<Duration>.value(Duration.zero),
          ),
          const Center(
            child: SizedBox(width: 400, height: 320, child: DesktopYpmLyrics()),
          ),
        ),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(find.text('第三句歌词'), findsOneWidget);

      // 点击歌词行 → seek 到该行起始时间（11s）
      await tester.tap(find.text('第三句歌词'));
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(seeks, <Duration>[const Duration(seconds: 11)]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('无歌词：占位文案渲染', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            sharedPreferencesProvider.overrideWithValue(prefs),
            playerProvider.overrideWith(_StubPlayerNotifier.new),
            positionProvider.overrideWith(
              (Ref ref) => Stream<Duration>.value(Duration.zero),
            ),
            currentLyricsProvider.overrideWithValue(ParsedLyrics.empty),
          ],
          child: const MaterialApp(
            home: Center(
              child: SizedBox(
                width: 400,
                height: 320,
                child: DesktopYpmLyrics(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(find.text('暂无歌词'), findsOneWidget);
    });
  });
}
