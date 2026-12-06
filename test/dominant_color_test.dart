/// 封面主色提取单测（第二十八批需求）：
///
///  - 用 dart:ui Picture 合成已知主色的图片 → PNG 字节 → 全链路提取
///    （instantiateImageCodec 真解码），断言主色落在预期色相带内；
///  - 像素级提取函数直测：红色块主导 / 灰阶图回落 null / 亮化保证
///    明度下限。
library;

import 'dart:typed_data';
import 'dart:ui' as ui show Image, ImageByteFormat, PictureRecorder;

import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:ming_music/features/player/services/dominant_color.dart';

Future<Uint8List> _pngOf(Color color) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 48, 48));
  canvas.drawRect(const Rect.fromLTWH(0, 0, 48, 48), Paint()..color = color);
  final ui.Image image = await recorder.endRecording().toImage(48, 48);
  final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('extractDominantColor 全链路（真解码）', () {
    test('红色封面 → 主色落在红色色相带', () async {
      final Uint8List png = await _pngOf(const Color(0xFFC62828)); // 深红
      final Color? color = await extractDominantColor(png);
      expect(color, isNotNull);
      final HSLColor hsl = HSLColor.fromColor(color!);
      // 红色位于色相环 0/360 断点，按环绕区间断言
      expect(hsl.hue < 15 || hsl.hue > 345, isTrue, reason: 'hue=${hsl.hue}');
      expect(hsl.saturation, greaterThan(0.2));
    });

    test('蓝紫封面 → 主色落在蓝紫色相带', () async {
      final Uint8List png = await _pngOf(const Color(0xFF3F51B5));
      final Color? color = await extractDominantColor(png);
      expect(color, isNotNull);
      final double hue = HSLColor.fromColor(color!).hue;
      expect(hue, greaterThan(200));
      expect(hue, lessThan(280));
    });
  });

  group('dominantColorFromRgbaForTest 像素级直测', () {
    Uint8List rgbaOf(List<int> pixels) => Uint8List.fromList(pixels);

    test('亮绿主导：取到绿色且明度收敛到可读区间', () {
      // 90% 亮绿 + 10% 白
      final List<int> px = <int>[
        for (int i = 0; i < 90; i++) ...<int>[120, 230, 90, 255],
        for (int i = 0; i < 10; i++) ...<int>[255, 255, 255, 255],
      ];
      final Color? color = dominantColorFromRgbaForTest(rgbaOf(px));
      expect(color, isNotNull);
      final HSLColor hsl = HSLColor.fromColor(color!);
      expect(hsl.hue, inExclusiveRange(80, 160));
      // 亮化后明度不越界（可读性收敛 0.40-0.68）
      expect(hsl.lightness, inExclusiveRange(0.39, 0.69));
    });

    test('过暗主色被亮化：明度提升到下限之上', () {
      final List<int> px = <int>[
        for (int i = 0; i < 100; i++) ...<int>[40, 10, 10, 255], // 极暗红
      ];
      final Color? color = dominantColorFromRgbaForTest(rgbaOf(px));
      expect(color, isNotNull);
      final HSLColor hsl = HSLColor.fromColor(color!);
      expect(hsl.lightness, greaterThanOrEqualTo(0.40));
    });

    test('纯灰阶图回落 null（无彩色主色）', () {
      final List<int> px = <int>[
        for (int i = 0; i < 100; i++) ...<int>[128, 128, 128, 255],
      ];
      final Color? color = dominantColorFromRgbaForTest(rgbaOf(px));
      expect(color, isNull);
    });

    test('空像素返回 null 不抛异常', () {
      expect(dominantColorFromRgbaForTest(Uint8List(0)), isNull);
    });
  });
}
