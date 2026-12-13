/// 歌词设置抽屉（需求第三十六批；第四十二批补齐）：
///
/// 播放页底部功能条「设置」键弹出 —— 一个抽屉包含播放页自定义面板中
/// **歌词的全部设置**，并优化 UI 位置与排版：
///  - 顶部：标题 + 恢复默认（仅重置歌词相关字段，resetLyrics）+ 关闭；
///  - 分组卡片式排版（排版 / 效果 / 逐字颜色 / 歌词页），行内
///    「标签左 + 控件右」，滑杆满宽带数值徽标；
///  - 设置项与播放页自定义「歌词」页完全同源（同一 provider，
///    两处修改实时互通）：
///    排版：字号 / 行间距 / 对齐 / 显示翻译副行 / 时刻保持居中；
///    效果：非活跃行淡出 / 非活跃行模糊 / 高亮已播放歌词；
///    逐字颜色：已唱颜色 / 未唱颜色；
///    歌词页：顶部信息条开关 / 封面歌词（关闭/一行/两行）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/sheet_host.dart';
import '../domain/np_settings.dart';
import '../providers/np_settings_providers.dart';
import 'np_settings_sheet.dart' show showNpSettingsSheet;
import 'player_more_sheet.dart' show showPlayerMoreSheet;

/// 弹出歌词设置抽屉（底部弹出）
Future<void> showLyricSettingsSheet(BuildContext context) {
  return showMingSheet<void>(
    context,
    isScrollControlled: true,
    barrierLabel: '歌词设置',
    builder: (BuildContext ctx) => const LyricSettingsSheet(),
  );
}

class LyricSettingsSheet extends ConsumerWidget {
  const LyricSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassSheet(
      borderRadius: 24,
      maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      child: Column(
        children: <Widget>[
          // 顶栏：标题 + 恢复默认 + 关闭
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              children: <Widget>[
                const Text(
                  '歌词设置',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    // 需求：仅重置歌词相关设置（不再连带重置显示模式/
                    // 背景与播放条形状等播放页其它自定义项）
                    ref.read(npSettingsProvider.notifier).resetLyrics();
                  },
                  child: const Text(
                    '恢复默认',
                    style: TextStyle(color: Colors.white38, fontSize: 12.5),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Colors.white60,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white10),
          const Expanded(child: _LyricSettingsList()),
        ],
      ),
    );
  }
}

class _LyricSettingsList extends ConsumerWidget {
  const _LyricSettingsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final NpPlayerSettings cfg = ref.watch(npSettingsProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: <Widget>[
        // ---------------------------------------------------------- 排版
        _SectionCard(
          title: '排版',
          children: <Widget>[
            _SliderTile(
              label: '字号',
              value: (cfg.lyricFontSize - 12) / 28,
              display: '${cfg.lyricFontSize.round()}px',
              onChanged: (double v) => ref
                  .read(npSettingsProvider.notifier)
                  .setLyricFontSize(12 + v * 28),
            ),
            _SliderTile(
              label: '行间距',
              value: (cfg.lyricLineGap - 8) / 40,
              display: '${cfg.lyricLineGap.round()}px',
              onChanged: (double v) => ref
                  .read(npSettingsProvider.notifier)
                  .setLyricLineGap(8 + v * 40),
            ),
            _PickerTile<NpLyricAlign>(
              label: '对齐',
              groups: const <(NpLyricAlign, String)>[
                (NpLyricAlign.left, '左对齐'),
                (NpLyricAlign.center, '居中'),
              ],
              value: cfg.lyricAlign,
              onChanged: (NpLyricAlign v) =>
                  ref.read(npSettingsProvider.notifier).setLyricAlign(v),
            ),
            _SwitchTile(
              label: '显示翻译副行',
              value: cfg.showTranslation,
              onChanged: (bool v) =>
                  ref.read(npSettingsProvider.notifier).setShowTranslation(v),
            ),
            _SwitchTile(
              label: '时刻保持居中',
              value: cfg.lyricAlwaysCenter,
              onChanged: (bool v) =>
                  ref.read(npSettingsProvider.notifier).setLyricAlwaysCenter(v),
            ),
          ],
        ),
        // ---------------------------------------------------------- 效果
        _SectionCard(
          title: '效果',
          children: <Widget>[
            _SliderTile(
              label: '非活跃行淡出',
              value: cfg.lyricFade,
              display: '${(cfg.lyricFade * 100).round()}%',
              onChanged: (double v) =>
                  ref.read(npSettingsProvider.notifier).setLyricFade(v),
            ),
            _SliderTile(
              label: '非活跃行模糊',
              value: cfg.lyricBlur / 1.5,
              display: '${cfg.lyricBlur.toStringAsFixed(1)}px',
              onChanged: (double v) =>
                  ref.read(npSettingsProvider.notifier).setLyricBlur(v * 1.5),
            ),
            _SwitchTile(
              label: '高亮已播放歌词',
              value: cfg.highlightPlayed,
              onChanged: (bool v) =>
                  ref.read(npSettingsProvider.notifier).setHighlightPlayed(v),
            ),
          ],
        ),
        // ------------------------------------------------------ 逐字颜色
        _SectionCard(
          title: '逐字颜色',
          children: <Widget>[
            _ColorTile(
              label: '已唱颜色',
              value: cfg.yrcPlayed,
              defaultValue: const Color(0xFFFFFFFF),
              onChanged: (Color c) => ref
                  .read(npSettingsProvider.notifier)
                  .setYrcColors(c, cfg.yrcUnplayed),
            ),
            _ColorTile(
              label: '未唱颜色',
              value: cfg.yrcUnplayed,
              defaultValue: const Color(0x66FFFFFF),
              onChanged: (Color c) => ref
                  .read(npSettingsProvider.notifier)
                  .setYrcColors(cfg.yrcPlayed, c),
            ),
          ],
        ),
        // -------------------------------------------------------- 歌词页
        _SectionCard(
          title: '歌词页',
          children: <Widget>[
            _SwitchTile(
              // 需求（第三十八批）：歌词页顶部歌曲信息条可开关显示
              label: '顶部歌曲信息条',
              value: cfg.showLyricsHeader,
              onChanged: (bool v) =>
                  ref.read(npSettingsProvider.notifier).setShowLyricsHeader(v),
            ),
            // 需求（第四十二批）：补齐「封面歌词」——播放页自定义「封面」页
            // 中的歌词预览设置同样属于歌词设置，抽屉内一并可调
            _PickerTile<NpCoverLyricsMode>(
              label: '封面歌词',
              groups: const <(NpCoverLyricsMode, String)>[
                (NpCoverLyricsMode.none, '关闭'),
                (NpCoverLyricsMode.one, '一行'),
                (NpCoverLyricsMode.two, '两行'),
              ],
              value: cfg.coverLyrics,
              onChanged: (NpCoverLyricsMode v) => ref
                  .read(npSettingsProvider.notifier)
                  .setCoverLyrics(v),
            ),
          ],
        ),
        // ---------------------------------------------------------- 更多
        // 需求：歌词设置抽屉直开歌词全部设置；播放页自定义与更多操作
        // 仍可由此进入（入口不丢失）
        _SectionCard(
          title: '更多',
          children: <Widget>[
            _NavTile(
              label: '播放页自定义',
              onTap: () => _pushNested(context, showNpSettingsSheet),
            ),
            _NavTile(
              label: '更多操作',
              onTap: () => _pushNested(context, showPlayerMoreSheet),
            ),
          ],
        ),
      ],
    );
  }

  /// 先收起本抽屉再打开目标面板（避免双层遮罩叠放）
  void _pushNested(BuildContext context, void Function(BuildContext) open) {
    Navigator.of(context).pop();
    open(context);
  }
}

// ---------------------------------------------------------------- 容器

/// 分组卡片：组标题 + 圆角卡片包裹设置行（优化排版：分组明确、行距均匀）
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8),
            child: Text(
              title,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.40),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- 行

/// 滑杆行（优化排版：标签在左，滑杆满宽居中，数值徽标在右）
class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.label,
    required this.value,
    required this.display,
    required this.onChanged,
  });

  final String label;
  final double value;
  final String display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.86),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              ),
              child: Slider(
                value: value.clamp(0.0, 1.0),
                activeColor: AppConstants.brandColor,
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              display,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 开关行
class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.86),
                fontSize: 14,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeThumbColor: AppConstants.brandColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// 跳转行：标签 + 右箭头，点击进入目标面板
class _NavTile extends StatelessWidget {
  const _NavTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 14,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }
}

/// 选择行：行内只显示「标签 + 当前值 + >」，点击弹出底部选择弹窗
///（与播放页自定义面板同交互）
class _PickerTile<T> extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.groups,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<(T, String)> groups;
  final T value;
  final ValueChanged<T> onChanged;

  String get _currentText {
    for (final (T, String) g in groups) {
      if (g.$1 == value) return g.$2;
    }
    return groups.isEmpty ? '' : groups.first.$2;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pick(context),
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 44,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 14,
                ),
              ),
            ),
            Text(
              _currentText,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 13,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }

  void _pick(BuildContext context) {
    showMingSheet<void>(
      context,
      barrierLabel: '选择$label',
      builder: (BuildContext ctx) => GlassSheet(
        borderRadius: 24,
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '选择$label',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                children: <Widget>[
                  for (final (T, String) g in groups)
                    ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      title: Text(
                        g.$2,
                        style: TextStyle(
                          color: g.$1 == value
                              ? AppConstants.brandColor
                              : Colors.white.withValues(alpha: 0.88),
                          fontWeight: g.$1 == value
                              ? FontWeight.w700
                              : FontWeight.w400,
                          fontSize: 14.5,
                        ),
                      ),
                      trailing: g.$1 == value
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppConstants.brandColor,
                              size: 20,
                            )
                          : null,
                      onTap: () {
                        onChanged(g.$1);
                        Navigator.of(ctx).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 颜色行（预设色圆点）
class _ColorTile extends StatelessWidget {
  const _ColorTile({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.defaultValue,
  });

  final String label;
  final Color value;
  final ValueChanged<Color> onChanged;

  /// 恢复默认色（已唱=纯白，未唱=半透明白）。
  final Color defaultValue;

  static const List<Color> _presets = <Color>[
    // 第四十五批：默认未唱色（半透明白）入列可直接选回；
    //「白色」与已唱色相同——未唱选它会让擦除对比度归零，
    // 逐字效果视觉上「消失」，故另配「默认」按钮一键还原。
    Color(0x66FFFFFF),
    Color(0xFFFFFFFF),
    Color(0xFFFA233B),
    Color(0xFFFFC53D),
    Color(0xFF4ADE80),
    Color(0xFF38BDF8),
    Color(0xFFB388FF),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.86),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 10,
              children: <Widget>[
                // 默认色一键还原（已唱=纯白，未唱=半透明白）
                GestureDetector(
                  onTap: () => onChanged(defaultValue),
                  child: Container(
                    height: 26,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: value == defaultValue
                            ? Colors.white
                            : Colors.white24,
                        width: value == defaultValue ? 2.4 : 1,
                      ),
                    ),
                    child: Text(
                      '默认',
                      style: TextStyle(
                        color: value == defaultValue
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.55),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                for (final Color c in _presets)
                  GestureDetector(
                    onTap: () => onChanged(c),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: c.alpha < 0xFF
                              ? Colors.white24
                              : (value == c ? Colors.white : Colors.white24),
                          width: value == c && c.alpha >= 0xFF ? 2.4 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
