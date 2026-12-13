// 音乐源共享 UI 助手（设置页来源列表 / 侧栏头像菜单）。
//
// 原实现在插件系统里（plugin_ui.dart）；插件系统移除后，内置源
// （本地音乐 + 网易云）直接用同一套列表与图标协议。

import 'package:flutter/widgets.dart';

import '../l10n/l10n.dart';
import '../music/source.dart' show Op;
import '../state.dart';
import '../theme.dart';
import '../ui.dart' show Ico, showToast;

const warnColor = Color(0xFFF5B14C);

/// 设置弹层里的小节标签。
Widget sectionLabel(String s) => tx(s, 13, w: w600, c: P.faint);
const errorColor = Color(0xFFFF8589);

/// 可选的音乐源：网易云在前（默认源），其余按注册顺序，本地音乐最后。
/// 只有提供曲库或搜索能力的源才可选中。
List<({String id, String name})> musicSources(AppState app) => [
  (id: 'netease', name: L.pluginSourceNetease),
  for (final s in app.sources.all)
    if (s.id != 'local' && s.id != 'netease' &&
        (s.can(Op.search) || s.can(Op.library)))
      (id: s.id, name: s.info.name),
  (id: 'local', name: L.sourceLocal),
];

/// 「扫描中…」，读到文件后带数量。
String scanningLabel(AppState app) => app.scanProgress > 0
    ? L.sourceScanningCount(app.scanProgress)
    : L.sourceScanning;

/// 源名称下的小字（状态行）。
({String text, Color? color}) sourceLine(AppState app, String id) {
  if (id == 'local') {
    if (app.scanning) return (text: scanningLabel(app), color: null);
    if (app.musicFolders.isEmpty) return (text: L.sourceNoFolders, color: null);
    return (text: L.countAlbums(app.libraryAlbums.length), color: null);
  }
  final account = app.accounts[id];
  if (account != null) {
    return (text: L.pluginSignedInAs(account.name), color: null);
  }
  final s = app.sources[id];
  if (s == null) return (text: '', color: null);
  if (s.can(Op.signIn)) return (text: L.stateNotSignedIn, color: null);
  return (text: s.info.name, color: null);
}

void useSource(AppState app, String id, String name) {
  if (app.effectiveSourceId == id) return;
  app.setSource(id);
  showToast(L.sourceSwitchedTo(name));
}

/// 源图标：本地音乐用音符图标，内置源用随包资产 `assets/sources/<id>.png`
/// （资产缺失时回退到首字符圆标）。
class SourceIcon extends StatelessWidget {
  const SourceIcon({
    super.key,
    required this.id,
    required this.name,
    this.size = 40,
    this.round = false,
  });

  final String id;
  final String name;
  final double size;
  final bool round;

  @override
  Widget build(BuildContext context) {
    if (id == 'local') {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: squircle(round ? size / 2 : size * 0.28, color: P.raised),
        child: Ico('music', size: size >= 36 ? 20 : 16),
      );
    }
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: round ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: round ? null : BorderRadius.circular(size * 0.28),
        color: P.raised,
      ),
      child: Image.asset(
        'assets/sources/$id.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, e, st) => Center(
          child: tx(
            name.isEmpty ? '?' : name.substring(0, 1),
            size * 0.4,
            w: w700,
            c: P.muted,
          ),
        ),
      ),
    );
  }
}
