/// 桌面端播放页 · 黑胶唱片（YesPlayMusic 播放页同款布局元素）：
///
///  - 黑色盘面 + 同心圆唱纹 + 中央方形封面（圆形裁切）+ 主轴孔，
///    播放中匀速旋转（8s/圈）、暂停即停（保留角度，不回跳）；
///  - 唱针（tonearm）：CustomPaint 绘制「轴心圆盘 + 细长杆 + 配重 +
///    针头」，锚定在唱片右上角；播放时针头压向唱片外缘（+25° 夹角）、
///    暂停时抬起（-15°），角度过渡 300ms（TweenAnimationBuilder 平滑）；
///  - 唱针不随唱片旋转（Stack 分层：盘面在下、唱针在上）。
///
/// 仅桌面端（Windows/Linux/macOS）播放页使用。
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/cover_image.dart';
import '../../../../library/domain/track.dart';
import '../../../providers/player_providers.dart';

/// 唱片匀速转速：8 秒一圈（YesPlayMusic 同款节奏）
const double kVinylRevolutionSeconds = 8.0;

/// 唱针抬/放过渡时长（对齐 YesPlayMusic 300ms）
const Duration kTonearmTransition = Duration(milliseconds: 300);

/// 唱针角度（弧度，正值 = 针头向盘面压下）：
///  - 播放中：+25° —— 针头压向唱片外缘唱纹区；
///  - 暂停：-15° —— 唱针抬起、离开盘面。
double tonearmAngleRad(bool playing) =>
    playing ? 25 * math.pi / 180 : -15 * math.pi / 180;

/// 黑胶唱片（含唱针）。尺寸随父容器自适应（约占页面高度一半）。
class DesktopVinyl extends ConsumerStatefulWidget {
  const DesktopVinyl({super.key});

  @override
  ConsumerState<DesktopVinyl> createState() => _DesktopVinylState();
}

class _DesktopVinylState extends ConsumerState<DesktopVinyl>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  double _angle = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    // 初始状态按当前播放态启动
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(playerProvider).playing) {
        _start();
      }
    });
  }

  void _start() {
    _lastTick = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  void _stop() {
    _ticker.stop();
    _lastTick = Duration.zero;
  }

  void _onTick(Duration elapsed) {
    final Duration delta = elapsed - _lastTick;
    _lastTick = elapsed;
    if (delta.inMicroseconds <= 0) return;
    setState(() {
      // 匀速旋转：每秒 2π / 8 弧度
      _angle +=
          delta.inMicroseconds / 1e6 * (2 * math.pi / kVinylRevolutionSeconds);
      // 限制角度增长避免浮点精度问题
      if (_angle > 2 * math.pi * 1024) _angle %= 2 * math.pi;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 播放态变化 → 启停旋转（ref.listen 在重建外触发，不依赖重建时机）
    ref.listen<bool>(
      playerProvider.select((PlayerState s) => s.playing),
      (bool? prev, bool next) => next ? _start() : _stop(),
    );
    final Track? track = ref.watch(
      playerProvider.select((PlayerState s) => s.currentTrack),
    );
    final bool playing = ref.watch(
      playerProvider.select((PlayerState s) => s.playing),
    );

    return Center(
      child: LayoutBuilder(
        builder: (BuildContext ctx, BoxConstraints cons) {
          final double side = (math.min(cons.maxWidth, cons.maxHeight) * 0.78)
              .clamp(220.0, 420.0);
          final double coverSide = side * 0.58;
          final double armRegion = side * 0.78;

          return Center(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: <Widget>[
                // ---- 盘面（旋转层）----
                Transform.rotate(
                  angle: _angle,
                  child: Container(
                    width: side,
                    height: side,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: <Color>[
                          const Color(0xFF2A2A2C),
                          const Color(0xFF161617),
                          const Color(0xFF0B0B0C),
                        ],
                        stops: const <double>[0.0, 0.55, 1.0],
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 40,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        // 唱纹（同心圆环）
                        CustomPaint(
                          size: Size.square(side),
                          painter: const VinylGroovePainter(),
                        ),
                        // 中央封面
                        ClipOval(
                          child: SizedBox(
                            width: coverSide,
                            height: coverSide,
                            child: CoverImage(
                              src: track?.cover,
                              size: coverSide,
                              radius: 0,
                              coverSize: CoverSize.large,
                              keepOldWhileLoading: true,
                            ),
                          ),
                        ),
                        // 主轴孔
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF101012),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                              width: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // ---- 唱针（不随盘旋转，锚定右上角，允许略出界）----
                Positioned(
                  top: 0,
                  right: -side * 0.04,
                  width: armRegion,
                  height: armRegion,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: tonearmAngleRad(playing)),
                    duration: kTonearmTransition,
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext ctx, double angle, _) => CustomPaint(
                      size: Size.square(armRegion),
                      painter: VinylTonearmPainter(angle: angle),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 黑胶唱纹：多圈同心圆细线（白色低透明度，模拟盘面反光纹路）
class VinylGroovePainter extends CustomPainter {
  const VinylGroovePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.05);
    // 6 圈唱纹，从封面外缘到盘缘均布
    for (int i = 0; i < 6; i++) {
      final double rr = r * (0.62 + 0.055 * i);
      canvas.drawCircle(c, rr, p);
    }
    // 外缘一圈稍亮
    p.color = Colors.white.withValues(alpha: 0.09);
    canvas.drawCircle(c, r * 0.985, p);
  }

  @override
  bool shouldRepaint(covariant VinylGroovePainter oldDelegate) => false;
}

/// 唱针画笔（YesPlayMusic 同款布局元素）：
///
/// 绘制「轴心圆盘 + 细长杆 + 配重 + 针头」四件套。杆沿本地 +Y 方向
///（指向盘面），整体绕轴心旋转 [angle]：
///  - angle = 0：杆竖直向下；
///  - angle = +25°（播放）：杆顺时针摆，针头落进盘面右上唱纹区；
///  - angle = -15°（暂停）：杆逆时针摆，针头抬离盘面（略出区域右缘）。
class VinylTonearmPainter extends CustomPainter {
  const VinylTonearmPainter({required this.angle});

  /// 当前摆角（弧度），见 [tonearmAngleRad]
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    // 轴心位置：区域右上角
    final Offset pivot = Offset(size.width * 0.90, size.height * 0.07);
    final double armLen = size.height * 0.72;
    final double rodW = size.height * 0.032;

    // ---- 影子（低透明黑，杆/配重/针头共用）----
    final Paint shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.40)
      ..strokeWidth = rodW
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    // ---- 杆（随角度旋转的图层）----
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(angle);

    // 配重（轴心后方的小短块）
    final RRect weight = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: const Offset(0, -6),
        width: rodW * 2.0,
        height: size.height * 0.10,
      ),
      Radius.circular(rodW),
    );
    canvas.drawRRect(weight.shift(const Offset(2, 4)), shadow);
    canvas.drawRRect(weight, Paint()..color = const Color(0xFF3A3A3E));

    // 主杆（影子 → 实体 → 高光）
    canvas.drawLine(const Offset(2, 3), Offset(2, armLen + 3), shadow);
    final Paint rod = Paint()
      ..color = const Color(0xFFD9D9DE)
      ..strokeWidth = rodW
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, Offset(0, armLen), rod);
    canvas.drawLine(
      Offset(-rodW * 0.18, rodW),
      Offset(-rodW * 0.18, armLen - rodW),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..strokeWidth = rodW * 0.22,
    );

    // 针头（杆末端微倾的 cartridge + 针尖）
    canvas.save();
    canvas.translate(0, armLen);
    canvas.rotate(-0.18);
    final RRect head = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, size.height * 0.05),
        width: rodW * 2.2,
        height: size.height * 0.09,
      ),
      Radius.circular(rodW * 0.5),
    );
    canvas.drawRRect(head.shift(const Offset(2, 3)), shadow);
    canvas.drawRRect(head, Paint()..color = const Color(0xFF2E2E32));
    canvas.drawLine(
      Offset(-rodW * 0.5, size.height * 0.10),
      Offset(-rodW * 0.9, size.height * 0.14),
      Paint()
        ..color = const Color(0xFFEDEDF0)
        ..strokeWidth = rodW * 0.28
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    canvas.restore();

    // ---- 轴心圆盘（不随角度旋转，绘制在最上层）----
    final double baseR = size.height * 0.055;
    final Paint base = Paint()
      ..shader = RadialGradient(
        colors: <Color>[const Color(0xFFE6E6EA), const Color(0xFF9C9CA3)],
      ).createShader(Rect.fromCircle(center: pivot, radius: baseR));
    canvas.drawCircle(pivot.translate(2, 4), baseR, shadow);
    canvas.drawCircle(pivot, baseR, base);
    canvas.drawCircle(
      pivot,
      baseR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      pivot,
      baseR * 0.3,
      Paint()..color = const Color(0xFF2A2A2E),
    );
  }

  @override
  bool shouldRepaint(covariant VinylTonearmPainter oldDelegate) =>
      oldDelegate.angle != angle;

  @override
  bool operator ==(Object other) =>
      other is VinylTonearmPainter && other.angle == angle;

  @override
  int get hashCode => angle.hashCode;
}
