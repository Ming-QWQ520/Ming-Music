import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers/test_app.dart';

void main() {
  test('a profile reads how far an outline reaches each way', () {
    final box = liquidGlassProfile(
      Path()..addRect(const Rect.fromLTWH(0, 0, 40, 20)),
      const Offset(20, 10),
    );
    expect(box[0], moreOrLessEquals(20, epsilon: 1e-6));
    expect(box[16], moreOrLessEquals(10, epsilon: 1e-6));
    expect(box[32], moreOrLessEquals(20, epsilon: 1e-6));
    expect(box[48], moreOrLessEquals(10, epsilon: 1e-6));
    expect(box[8], moreOrLessEquals(10 * math.sqrt2, epsilon: 1e-6));

    final round = liquidGlassProfile(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 30)),
      Offset.zero,
    );
    expect(round, everyElement(moreOrLessEquals(30, epsilon: 0.05)));
  });

  test('corner curves lie on the superellipse the engine clips to', () {
    for (final (size, radius) in [
      (const Size(338, 62), 31.0),
      (const Size(84, 54), 27.0),
      (const Size(44, 44), 22.0),
      (const Size(270, 160), 34.0),
      (const Size(60, 200), 30.0),
    ]) {
      final corners = BorderRadius.circular(radius);
      final path = Path()
        ..addRSuperellipse(corners.toRSuperellipse(Offset.zero & size));
      final outline = [
        for (final metric in path.computeMetrics())
          for (var at = 0.0; at < metric.length; at += 0.02)
            metric.getTangentForOffset(at)!.position,
      ];
      double offPath(Offset point) =>
          outline.map((on) => (on - point).distance).reduce(math.min);

      final curves = liquidGlassCornerCurves(size, corners);
      final half = size.center(Offset.zero);
      final shift = half.dx - half.dy;
      final octants = [
        (
          a: half.dx,
          curve: curves.sublist(0, 4),
          center: Offset(curves[8], curves[9]),
          place: (Offset w) => half - Offset(w.dx, w.dy - shift),
        ),
        (
          a: half.dy,
          curve: curves.sublist(4, 8),
          center: Offset(curves[10], curves[11]),
          place: (Offset w) => half - Offset(w.dy + shift, w.dx),
        ),
      ];
      for (final (:a, :curve, :center, :place) in octants) {
        final [n, jx, jy, arc] = curve;
        for (var x = 0.0; x <= jx; x += jx / 16) {
          final y = math.pow(1 - math.pow(x / a, n), 1 / n) * a;
          expect(offPath(place(Offset(x, y))), lessThan(0.06));
        }
        final from = (Offset(jx, jy) - center).direction;
        for (var step = 0; step <= 8; step++) {
          final turn = from - (from - math.pi / 4) * step / 8;
          final point = center + Offset.fromDirection(turn, arc);
          expect(offPath(place(point)), lessThan(0.06));
        }
      }
    }
    expect(
      liquidGlassCornerCurves(const Size(40, 20), BorderRadius.zero),
      everyElement(0),
    );
  });

  testWidgets('a pane shaped by a clipper keeps to its path', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      HostApp(
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: const SizedBox.square(
              dimension: 40,
              child: LiquidGlass(
                style: LiquidGlassStyle(tint: Color(0xFF2196F3)),
                clipper: _Diamond(),
              ),
            ),
          ),
        ),
      ),
    );
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = boundary.toImageSync();
    addTearDown(image.dispose);

    await tester.runAsync(() async {
      final bytes = (await image.toByteData())!;
      int alphaAt(int x, int y) =>
          bytes.getUint8((y * image.width + x) * 4 + 3);
      expect(alphaAt(5, 5), 0);
      expect(alphaAt(34, 34), 0);
      expect(alphaAt(20, 20), greaterThan(0));
      expect(alphaAt(20, 3), greaterThan(0));
    });
  });

  testWidgets('a snapshot taken without panes holds only what stands on them', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      HostApp(
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: const SizedBox.square(
              dimension: 40,
              child: LiquidGlass(
                style: LiquidGlassStyle(tint: Color(0xFF2196F3)),
              ),
            ),
          ),
        ),
      ),
    );
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bare = LiquidGlass.withoutPanes(boundary.toImageSync);
    final glass = boundary.toImageSync();
    addTearDown(bare.dispose);
    addTearDown(glass.dispose);

    Future<int> centerAlpha(ui.Image image) async {
      final bytes = (await image.toByteData())!;
      return bytes.getUint8(
        ((image.height ~/ 2) * image.width + image.width ~/ 2) * 4 + 3,
      );
    }

    await tester.runAsync(() async {
      expect(await centerAlpha(bare), 0);
      expect(await centerAlpha(glass), greaterThan(0));
    });
  });

  test('crystal liquid glass presets scale frost and refraction cleanly', () {
    final light = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0066FF),
      brightness: Brightness.light,
    );
    final dark = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0066FF),
      brightness: Brightness.dark,
    );

    final clear = LiquidGlassStyle.crystalBar(
      light,
      frost: 0,
      refraction: 1,
    );
    expect(clear.blur, 0);
    expect(clear.tint.a, 0);
    expect(clear.bevel, 24);
    expect(clear.refraction, 40);
    expect(clear.deepRefraction, isTrue);
    expect(clear.diagonalRim, greaterThan(0));
    expect(clear.hairline, 0);

    final frosted = LiquidGlassStyle.crystalBar(
      dark,
      frost: 1,
      refraction: 0.5,
    );
    expect(frosted.blur, 24);
    expect(frosted.tint.a, moreOrLessEquals(0.9, epsilon: 1e-4));
    expect(frosted.bevel, 12);
    expect(frosted.refraction, 20);

    final safe = LiquidGlassStyle.crystalBar(
      light,
      frost: double.nan,
      refraction: 2.5,
    );
    expect(safe.blur, 0);
    expect(safe.bevel, 24);
    expect(safe.refraction, 40);

    final lens = LiquidGlassStyle.crystalLens(light, refraction: 1);
    expect(lens.keepDispersion, isTrue);
    expect(lens.dispersion, greaterThan(0));
  });

  testWidgets('NavigationDock supports crystal glass style and fade wrapper', (
    tester,
  ) async {
    var selected = 0;
    await tester.pumpWidget(
      HostApp(
        home: LiquidGlassScope(
          enabled: true,
          quality: LiquidGlassQuality.standard,
          child: LiquidGlassHost(
            enabled: true,
            child: Stack(
              children: [
                const Positioned.fill(child: ColoredBox(color: Color(0xFFFFFFFF))),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: AnimatedLiquidGlassFade(
                    opacity: 1,
                    duration: const Duration(milliseconds: 160),
                    child: NavigationDock(
                      destinations: const [
                        NavigationDockDestination(
                          glyph: Glyphs.check,
                          label: '首页',
                        ),
                        NavigationDockDestination(
                          glyph: Glyphs.eye,
                          label: '发现',
                        ),
                      ],
                      selectedIndex: selected,
                      onSelected: (index) => selected = index,
                      glassStyle: const NavigationDockGlassStyle.crystal(
                        frost: 0.2,
                        refraction: 0.9,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('首页'), findsOneWidget);
    expect(find.text('发现'), findsOneWidget);
    await tester.tap(find.text('发现'));
    await tester.pumpAndSettle();
    expect(selected, 1);
  });
}

class _Diamond extends CustomClipper<Path> {
  const _Diamond();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width / 2, 0)
    ..lineTo(size.width, size.height / 2)
    ..lineTo(size.width / 2, size.height)
    ..lineTo(0, size.height / 2)
    ..close();

  @override
  bool shouldReclip(_Diamond oldClipper) => false;
}
