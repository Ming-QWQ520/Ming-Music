/// 应用统一入口（开发通用入口：`flutter run` / `flutter build windows`）。
///
/// ⚠️ 避坑指南 5（极度重要）：
/// AudioHandler 必须在最顶层初始化并注入 ProviderScope——
/// 全 App 唯一的音频会话在此创建，任何页面的销毁都不影响音频流。
///
/// ⚠️ 灰屏修复（2026-10）：
/// 历史版本 main() 中任何一环 await 卡死/抛异常都会导致 runApp 永远
/// 不执行 —— 用户看到的是 Activity 启动背景的纯灰屏。现全链路改为
/// 「独立容错 + 超时上限」：任何初始化失败都只降级对应功能，绝不阻塞
/// 首帧；通知权限申请移至首帧之后（部分 ROM 的权限弹窗曾把启动卡住
/// 38 秒）；全程诊断打点落盘（设置 → 运行诊断 可查看）。
///
/// 第四十五批补：Android **发版构建**改用 `lib/main_android.dart`
/// （-t 指定，不 import lib/windows —— 规避 Android gen_snapshot 对
/// @Native 注解 dart:ffi 类型的 AOT 崩溃，详见该文件头注释）。
/// 本文件仍是开发与 Windows 构建的默认入口，行为不变。
library;

import 'dart:io';

import 'mobile_entry.dart';
import 'windows/main.dart' as windows_app;

/// 统一入口：按平台分发。
///
/// - Windows：运行 Windows 端（lib/windows，YesPlayMusic 源码移植的
///   桌面播放器，品牌 MingMusic，直接对接 musicapi.mingqwq.top）；
/// - Android（及其余平台）：运行 MingMusic 移动端（MD3 液态玻璃 UI）。
Future<void> main() async {
  if (!Platform.isWindows) {
    return mobileMain();
  }
  return windows_app.windowsMain();
}
