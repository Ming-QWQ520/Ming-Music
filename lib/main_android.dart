/// Android 发版专用入口（第四十五批补）。
///
/// `flutter build apk --release --split-per-abi -t lib/main_android.dart`
///
/// 不 import `lib/windows`（Windows 端 YesPlayMusic 源码树，含 QuickJS
/// 插件引擎的 @Native FFI 绑定）：Android gen_snapshot 对仅出现在
/// @Native 注解里的 dart:ffi 类型存在「Unexpected object (Class with
/// illegal cid, full-aot)」崩溃（SIGABRT -6，CI 实证四 ABI 全灭；同类
/// flutter/flutter#188060）。移动端运行时本就用不到 Windows 端代码，
/// 专用入口让 Android AOT 快照彻底不含该源码树 —— 崩溃源消失，APK
/// 也更小。
///
/// 开发时仍用默认入口 `lib/main.dart`（自动按平台分发两端）。
library;

import 'mobile_entry.dart';

Future<void> main() => mobileMain();
