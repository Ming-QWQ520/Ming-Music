/// 封面主色提取（第二十八批需求：图片取主色作为播放页背景颜色与
/// 进度条颜色，可在设置中开关）：
///
///  - 纯 Dart 实现，不引入第三方依赖：封面字节 → `dart:ui` 解码为
///    48×48 小图 → RGBA 采样 → 4bit/通道量化分桶 → 以「出现次数 ×
///    饱和度权重」打分，过滤近灰/近黑/近白桶后取最高分桶；
///  - 主色再经亮化处理（保证与播放页暗色底、白色前景/时间标签的可读
///    对比度）后交给背景叠层与进度条使用；
///  - 结果按 URL 缓存（封面不变不重复解码）；解码失败/无封面返回
///    null，调用方回落白系。
library;

import 'dart:typed_data';
import 'dart:ui'
    as ui
    show Codec, FrameInfo, Image, ImageByteFormat, instantiateImageCodec;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/cover_image.dart' show CoverSize, fetchBytes;
import '../../library/domain/track.dart';
import '../providers/player_providers.dart' show PlayerState, playerProvider;

/// 结果缓存（URL → 主色），App 生命周期内有效
final Map<String, Color> _cache = <String, Color>{};

/// 当前歌曲封面的主色（未开启功能/无封面/解码失败 → null，调用方回落）
final FutureProvider<Color?> dominantColorProvider = FutureProvider<Color?>((
  Ref ref,
) async {
  final Track? track = ref.watch(
    playerProvider.select((PlayerState s) => s.currentTrack),
  );
  final String? cover = track?.cover;
  if (cover == null || cover.isEmpty || !cover.startsWith('http')) {
    return null;
  }
  final Color? cached = _cache[cover];
  if (cached != null) return cached;
  try {
    final Uint8List? bytes = await fetchBytes(cover, CoverSize.large);
    if (bytes == null) return null;
    final Color? color = await extractDominantColor(bytes);
    if (color != null) _cache[cover] = color;
    return color;
  } catch (_) {
    // 取色失败静默：进度条/背景回落白系
    return null;
  }
});

/// 从图片字节提取主色（亮化后返回；无法解码返回 null）
Future<Color?> extractDominantColor(Uint8List bytes) async {
  try {
    final ui.Image image = await _decodeSmall(bytes);
    final Color? color = _dominantFromPixels(await _pixelsOf(image));
    image.dispose();
    return color;
  } catch (_) {
    return null;
  }
}

Future<ui.Image> _decodeSmall(Uint8List bytes) async {
  final ui.Codec codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: 48,
    targetHeight: 48,
  );
  final ui.FrameInfo frame = await codec.getNextFrame();
  return frame.image;
}

Future<Uint8List> _pixelsOf(ui.Image image) async {
  final ByteData? data = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  if (data == null) throw StateError('rgba read failed');
  return data.buffer.asUint8List();
}

/// RGBA 像素 → 主色（可见性：纯 Dart 单测覆盖）
Color? _dominantFromPixels(Uint8List rgba) {
  if (rgba.isEmpty) return null;

  // 4bit/通道量化：4096 桶，key = (r>>4)<<8 | (g>>4)<<4 | (b>>4)
  final List<int> count = List<int>.filled(4096, 0);
  final List<int> rSum = List<int>.filled(4096, 0);
  final List<int> gSum = List<int>.filled(4096, 0);
  final List<int> bSum = List<int>.filled(4096, 0);

  for (int i = 0; i + 3 < rgba.length; i += 4) {
    final int a = rgba[i + 3];
    if (a < 96) continue; // 忽略近透明像素
    final int r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
    final int key = (r >> 4) << 8 | (g >> 4) << 4 | (b >> 4);
    count[key]++;
    rSum[key] += r;
    gSum[key] += g;
    bSum[key] += b;
  }

  // 两档阈值选桶：严格档（过滤近灰/近黑/近白）优先，保证取到既占面积
  // 又鲜艳的桶；整图过暗/过灰时（深色专辑封面常见）退到宽松档兜底，
  // 只要有色相就给主色，随后统一亮化；纯黑/纯灰阶两档全空 → 回落白系
  int? bestKey = _pickBucket(
    count,
    rSum,
    gSum,
    bSum,
    minSaturation: 0.15,
    minLightness: 0.12,
    maxLightness: 0.88,
  );
  bestKey ??= _pickBucket(
    count,
    rSum,
    gSum,
    bSum,
    minSaturation: 0.05,
    minLightness: 0.04,
    maxLightness: 0.96,
  );

  if (bestKey == null) return null; // 无任何彩色信息 → 回落白系

  final int key = bestKey;
  final double r = rSum[key] / count[key];
  final double g = gSum[key] / count[key];
  final double b = bSum[key] / count[key];
  return _ensureReadable(Color.fromARGB(255, r.round(), g.round(), b.round()));
}

/// 按「像素数 × 饱和度权重」在通过过滤的桶里选最高分
int? _pickBucket(
  List<int> count,
  List<int> rSum,
  List<int> gSum,
  List<int> bSum, {
  required double minSaturation,
  required double minLightness,
  required double maxLightness,
}) {
  double bestScore = -1;
  int? bestKey;
  for (int key = 0; key < count.length; key++) {
    final int n = count[key];
    if (n == 0) continue;
    final double r = rSum[key] / n;
    final double g = gSum[key] / n;
    final double b = bSum[key] / n;

    final HSLColor hsl = HSLColor.fromColor(
      Color.fromARGB(255, r.round(), g.round(), b.round()),
    );
    if (hsl.saturation < minSaturation) continue;
    if (hsl.lightness < minLightness || hsl.lightness > maxLightness) {
      continue;
    }

    final double score = n * (0.25 + hsl.saturation);
    if (score > bestScore) {
      bestScore = score;
      bestKey = key;
    }
  }
  return bestKey;
}

/// 亮化到适合暗色底展示的区间：明度收敛到 0.48~0.62、饱和度下限 0.30，
/// 保证进度条主色与白 25% 底条、播放页暗色背景都有对比
Color _ensureReadable(Color color) {
  final HSLColor hsl = HSLColor.fromColor(color);
  double light = hsl.lightness;
  if (light < 0.48) light = 0.48 + (0.48 - light) * 0.55;
  if (light > 0.62) light = 0.62 + (light - 0.62) * 0.4;
  light = light.clamp(0.40, 0.68);
  double sat = hsl.saturation < 0.30 ? 0.30 : hsl.saturation;
  sat = sat.clamp(0.0, 0.85);
  return hsl.withLightness(light).withSaturation(sat).toColor();
}

/// 供单测直接断言像素级提取逻辑（绕过缓存/编解码）
@visibleForTesting
Color? dominantColorFromRgbaForTest(Uint8List rgba) =>
    _dominantFromPixels(rgba);
