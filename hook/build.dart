// 把 Windows 端的原生 C 封装层编译成动态库，作为本包的原生资源打进应用。
// Dart 侧用 @Native 按资源 id 'package:ming_music/windows/native' 找到它。
//
// 同时恢复 YesPlayMusic 原版的 QuickJS 插件引擎（native/quickjs，
// quickjs-ng 合并源码 + native/qjs_shim.c 封装层），单独成库，资源 id
// 'package:ming_music/qjs'（第四十五批：插件机制回归，适配 YesPlayMusic
// 插件生态；不定义 QJS_BUILD_LIBC：插件拿不到 std/os 模块，无文件与进程能力）。

import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:logging/logging.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;
    final os = input.config.code.targetOS;
    final logger = Logger('')
      ..level = Level.WARNING
      ..onRecord.listen((r) => stderr.writeln(r.message));
    await CBuilder.library(
      name: 'ming_native',
      assetName: 'windows/native',
      sources: [
        // 热重启时清 mpv 回调，见文件头注释。
        'native/mpv_guard.c',
        // Spectrum visualizer: CoreAudio / WASAPI capture, see the file header.
        'native/audio_tap.c',
        'native/spectrum.c',
        // Main window geometry; the runners include the header, this only
        // exports test entry points (test/app/window_placement_test.dart).
        'native/window_placement.c',
      ],
      includes: ['native'],
      // MSVC 只认 c11/c17，没有 gnu11
      std: os == OS.windows ? 'c11' : 'gnu11',
      defines: {
        '_GNU_SOURCE': null,
        if (os == OS.windows) ...{
          'WIN32_LEAN_AND_MEAN': null,
          '_WIN32_WINNT': '0x0601',
        },
      },
      libraries: [
        if (os == OS.linux || os == OS.android) 'm',
        // WASAPI loopback in audio_tap.c (COM)
        if (os == OS.windows) 'ole32',
      ],
      frameworks: [
        'Foundation',
        if (os == OS.macOS) ...['AudioToolbox', 'AudioUnit'],
      ],
      // MSVC：audio_tap.c（WASAPI 采集）用 <stdatomic.h>/_Atomic，
      // /std:c11 下必须显式打开 C11 原子操作；源码注释是 UTF-8 中文，
      // 按 UTF-8 读免得在中文系统上报 C4819。
      //（第四十四批：第四十一批移除 QuickJS 时误删了 /experimental:c11atomics，
      //  Windows CI 实证 cl exit 2；旧工程同源文件带此标志构建成功——回补）
      flags: os == OS.windows
          ? ['/experimental:c11atomics', '/utf-8']
          : ['-fvisibility=hidden', '-Wno-everything'],
    ).run(input: input, output: output, logger: logger);

    // QuickJS 插件引擎（YesPlayMusic 原版机制）：单独成库 'ming_qjs'，
    // Dart 侧按资源 id 'package:ming_music/qjs' 装载。
    await CBuilder.library(
      name: 'ming_qjs',
      assetName: 'qjs',
      sources: [
        'native/qjs_shim.c',
        'native/quickjs/quickjs-amalgam.c',
      ],
      includes: ['native'],
      // MSVC 只认 c11/c17，没有 gnu11
      std: os == OS.windows ? 'c11' : 'gnu11',
      // 不定义 QJS_BUILD_LIBC：插件拿不到 std/os 模块，没有文件和进程能力
      // （与上游 YesPlayMusic 同一安全策略）。
      defines: {
        '_GNU_SOURCE': null,
        // 和 quickjs-ng 自己的 CMakeLists.txt 一致
        if (os == OS.windows) ...{
          'WIN32_LEAN_AND_MEAN': null,
          '_WIN32_WINNT': '0x0601',
        },
      },
      libraries: [if (os == OS.linux || os == OS.android) 'm'],
      frameworks: ['Foundation', if (os == OS.macOS) 'CoreFoundation'],
      // MSVC：quickjs-ng 用 <stdatomic.h>/_Atomic，/std:c11 下必须显式打开
      // C11 原子操作；源码注释按 UTF-8 读免得在中文系统上报 C4819。
      flags: os == OS.windows
          ? ['/experimental:c11atomics', '/utf-8']
          : ['-fvisibility=hidden', '-Wno-everything'],
    ).run(input: input, output: output, logger: logger);
  });
}
