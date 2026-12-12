/// 系统文件管理器音频选择（第三十八批：云盘上传增加「本地选择」项）。
///
/// file_picker 平台行为：
///  - Android：SAF 音频选择器（ACTION_GET_CONTENT type=audio/*），
///    不依赖媒体库权限（与 MediaStore 扫描的授权流程互不影响）；
///  - Windows/Linux/macOS：系统文件对话框，按音频扩展名过滤；
///  - 返回本地绝对路径，直接复用云盘现有 cloudUpload(path, name) 流程。
///
/// 封装约定：用户取消 / 选择器不可用返回 null；仅捕获预期异常类型
///（ArgumentError / MissingPluginException / PlatformException）并 toast
///「无法打开文件选择器」，绝不吞 Error。
library;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;

import '../widgets/app_notify.dart';

class AudioFilePicker {
  AudioFilePicker._();

  /// 拉起系统文件管理器选择单个音频文件。
  ///
  /// 成功返回本地绝对路径；用户取消返回 null；选择器不可用（插件缺失 /
  /// 参数被拒 / 平台通道异常）toast 提示并返回 null。
  static Future<String?> pickAudioPath() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
      );
      // null = 用户取消；空列表防御（单选模式正常不会出现）
      if (result == null || result.files.isEmpty) return null;
      final String? path = result.files.first.path;
      return (path == null || path.isEmpty) ? null : path;
    } on ArgumentError {
      _notifyUnavailable();
    } on MissingPluginException {
      _notifyUnavailable();
    } on PlatformException {
      _notifyUnavailable();
    }
    return null;
  }

  /// 文件名取尾适配：同时兼容 Windows 反斜杠与 Unix 正斜杠路径
  ///（复用云盘上传原「path.split(RegExp(r'[/\\]')).last」口径，
  /// 抽为纯函数供 UI 与测试共用）。
  static String baseName(String path) => path.split(RegExp(r'[/\\]')).last;

  static void _notifyUnavailable() {
    AppNotify.show('无法打开文件选择器');
  }
}
