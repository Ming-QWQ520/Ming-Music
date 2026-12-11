/// 底栏液态玻璃设置页（第三十六批：完全仿照 hobo 项目
/// `dock_glass_settings_page.dart`）：
///
///  - 上半部：可滚动预览卡列表（文字对比卡 / 色带卡 / 深色对照卡等），
///    底部固定一枚真实 [NavigationDock] 预览 —— 磨砂/折射滑杆拖动时
///    实时生效，可上下滚动卡片观察边缘折射与按压色散；
///  - 下半部：控制面板 —— 风格胶囊（Prism 磨砂 / 清透液态玻璃）、
///    三档预设（纯透强折射 / 轻雾清透 / 柔雾玻璃）、
///    磨砂效果与玻璃折射滑杆（0–100%，步进 5%）；
///  - 顶栏右侧「恢复默认」（hobo 同款：回 prism 磨砂 + 默认数值）。
library;

// 与 ming_settings_ui.dart 同一套冲突消解：Switch/Slider/FilledButton 等
// 用 prism 的 iOS 风格版本（hobo 同款），Colors/Theme/ThemeMode 用 Material 版。
import 'package:flutter/material.dart'
    hide
        AlertDialog,
        AppBar,
        ColorScheme,
        FilledButton,
        IconButton,
        OutlinedButton,
        Slider,
        Switch,
        TextButton,
        TextField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' hide Colors, Theme, ThemeMode;

import '../../../core/widgets/app_glyphs.dart';
import '../../../core/widgets/ming_settings_ui.dart';
import '../domain/settings_models.dart';
import '../providers/settings_providers.dart';

class DockGlassSettingsPage extends ConsumerStatefulWidget {
  const DockGlassSettingsPage({super.key});

  @override
  ConsumerState<DockGlassSettingsPage> createState() =>
      _DockGlassSettingsPageState();
}

class _DockGlassSettingsPageState extends ConsumerState<DockGlassSettingsPage> {
  int _previewTab = 0;

  bool get _isModified {
    final DockGlassPreset style = ref.read(dockGlassStyleProvider);
    final double frost = ref.read(dockFrostAmountProvider);
    final double refraction = ref.read(dockRefractionAmountProvider);
    return style != DockGlassPreset.prism ||
        (frost - kDefaultDockFrostAmount).abs() >= 0.005 ||
        (refraction - kDefaultDockRefractionAmount).abs() >= 0.005;
  }

  void _reset() {
    ref.read(dockGlassStyleProvider.notifier).set(DockGlassPreset.prism);
    ref
        .read(dockFrostAmountProvider.notifier)
        .set(kDefaultDockFrostAmount);
    ref
        .read(dockRefractionAmountProvider.notifier)
        .set(kDefaultDockRefractionAmount);
  }

  void _selectStyle(DockGlassPreset next) {
    ref.read(dockGlassStyleProvider.notifier).set(next);
  }

  void _applyCrystalPreset(double frost, double refraction) {
    ref.read(dockGlassStyleProvider.notifier).set(DockGlassPreset.crystal);
    ref.read(dockFrostAmountProvider.notifier).set(frost);
    ref.read(dockRefractionAmountProvider.notifier).set(refraction);
  }

  @override
  Widget build(BuildContext context) {
    final bool glassEnabled = ref.watch(glassEnabledProvider);
    final DockGlassPreset style = ref.watch(dockGlassStyleProvider);
    final double frost = ref.watch(dockFrostAmountProvider);
    final double refraction = ref.watch(dockRefractionAmountProvider);

    // hobo 同语义：清透液态玻璃只在玻璃总开关开启时呈现完整效果
    final bool isCrystal = glassEnabled && style == DockGlassPreset.crystal;
    final NavigationDockGlassStyle previewGlassStyle =
        style == DockGlassPreset.crystal
        ? NavigationDockGlassStyle.crystal(frost: frost, refraction: refraction)
        : const NavigationDockGlassStyle.prism();

    return MingPage(
      title: '底栏液态玻璃',
      leading: const MingBackButton(),
      actions: <Widget>[
        if (_isModified)
          MingBarAction(label: '恢复默认', onPressed: _reset),
      ],
      body: Column(
        children: <Widget>[
          Expanded(
            child: ClipRect(
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: ListView(
                      key: const ValueKey('dock-glass-preview-list'),
                      padding: EdgeInsets.fromLTRB(
                        16,
                        pageTopInset(context),
                        16,
                        40,
                      ),
                      children: const <Widget>[
                        _PreviewHint(),
                        SizedBox(height: 10),
                        _TextContrastPreviewCard(),
                        SizedBox(height: 12),
                        _SecondaryArticlePreviewCard(),
                        SizedBox(height: 12),
                        _SpectrumPreviewCard(),
                        SizedBox(height: 12),
                        _ColorRibbonPreviewCard(),
                        SizedBox(height: 12),
                        _DarkContrastPreviewCard(),
                        SizedBox(height: 12),
                        _ClosingTextPreviewCard(),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: MediaQuery.paddingOf(context).bottom,
                    child: NavigationDock(
                      key: const ValueKey('dock-glass-preview-dock'),
                      destinations: const <NavigationDockDestination>[
                        NavigationDockDestination(
                          glyph: MingGlyphs.discover,
                          label: '发现',
                        ),
                        NavigationDockDestination(
                          glyph: MingGlyphs.profile,
                          label: '我的',
                        ),
                      ],
                      selectedIndex: _previewTab,
                      onSelected: (int index) =>
                          setState(() => _previewTab = index),
                      tintSelection: isCrystal,
                      glassStyle: previewGlassStyle,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _ControlPanel(
            glassEnabled: glassEnabled,
            style: style,
            frost: frost,
            refraction: refraction,
            onGlassEnabledChanged: (bool v) =>
                ref.read(glassModeProvider.notifier).setEnabled(v),
            onStyleChanged: _selectStyle,
            onPresetSelected: _applyCrystalPreset,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- 预览卡片

class _PreviewHint extends StatelessWidget {
  const _PreviewHint();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        '实时预览 · 可上下滚动卡片，并按住或拖动下方底栏体验折射与色散',
        style: AppTextStyle.footnote
            .of(context, emphasized: true)
            .copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _TextContrastPreviewCard extends StatelessWidget {
  const _TextContrastPreviewCard();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return MingCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '如何在高通透液态玻璃与清晰阅读之间取得平衡？',
            style: AppTextStyle.headline
                .of(context)
                .copyWith(color: scheme.onSurface, height: 1.35),
          ),
          const SizedBox(height: 8),
          const Row(
            children: <Widget>[
              _PreviewTag(label: '液态玻璃'),
              SizedBox(width: 6),
              _PreviewTag(label: '光学折射', color: Color(0xFF00897B)),
              SizedBox(width: 6),
              _PreviewTag(label: '音乐播放', color: Color(0xFFE65100)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '将磨砂设为 0% 时，底栏如同纯透明水晶镜片，背后每一行内容都会'
            '清晰透出并在边缘产生强烈曲率弯折；若经常在文字密集页面浏览，'
            '可将磨砂轻拉到 15%–30% 获得更柔和的对比度。',
            style: AppTextStyle.body
                .of(context)
                .copyWith(fontSize: 15, height: 1.5, color: scheme.onSurface),
          ),
          const SizedBox(height: 10),
          Text(
            'MingMusic · 每日推荐 · 3 分钟前',
            style: AppTextStyle.caption1
                .of(context)
                .copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _PreviewTag extends StatelessWidget {
  const _PreviewTag({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color fg = color ?? context.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: ShapeDecoration(
        color: fg.withValues(alpha: 0.12),
        shape: AppShape.xs,
      ),
      child: Text(
        label,
        style: AppTextStyle.caption2
            .of(context, emphasized: true)
            .copyWith(color: fg),
      ),
    );
  }
}

class _SecondaryArticlePreviewCard extends StatelessWidget {
  const _SecondaryArticlePreviewCard();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return MingCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '物理弹簧与边缘折射预览',
            style: AppTextStyle.headline
                .of(context)
                .copyWith(color: scheme.onSurface, height: 1.3),
          ),
          const SizedBox(height: 6),
          Text(
            '向上滑动即可把下方的彩虹渐变、6 色色带与深色对比卡依次移到底栏'
            '背后；左右滑动底栏或滑块时已禁用页面侧滑返回。',
            style: AppTextStyle.body.of(context).copyWith(
              fontSize: 14,
              height: 1.45,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpectrumPreviewCard extends StatelessWidget {
  const _SpectrumPreviewCard();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    return MingCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 112,
            width: double.infinity,
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dark
                    ? const <Color>[
                        Color(0xFF0A4D8C),
                        Color(0xFF1A7F7A),
                        Color(0xFFD96B27),
                      ]
                    : const <Color>[
                        Color(0xFF1D74F5),
                        Color(0xFF12B886),
                        Color(0xFFFF7A45),
                      ],
              ),
              shape: AppShape.all(AppCorner.md),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: ShapeDecoration(
                        color: Colors.white.withValues(alpha: 0.24),
                        shape: AppShape.full,
                      ),
                      child: const Text(
                        'LIQUID GLASS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      '01 · 02 · 03',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const Text(
                  '把这张彩色卡片滑到底栏背后，观察胶囊边缘的光线弯折与按压色散',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '清透液态玻璃支持独立调节磨砂程度与折射强度，按压拖动滑块时还会'
            '呈现悬浮水滴色散与局部图标放大。',
            style: AppTextStyle.subheadline.of(context).copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorRibbonPreviewCard extends StatelessWidget {
  const _ColorRibbonPreviewCard();

  static const List<Color> _swatches = <Color>[
    Color(0xFF2563EB),
    Color(0xFF06B6D4),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFFA855F7),
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return MingCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '高对比色带对照',
            style: AppTextStyle.subheadline
                .of(context, emphasized: true)
                .copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (int i = 0; i < _swatches.length; i++) ...<Widget>[
                Expanded(
                  child: Container(
                    height: 54,
                    decoration: ShapeDecoration(
                      color: _swatches[i],
                      shape: AppShape.all(AppCorner.sm),
                    ),
                  ),
                ),
                if (i < _swatches.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DarkContrastPreviewCard extends StatelessWidget {
  const _DarkContrastPreviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF141824),
            Color(0xFF1E293B),
            Color(0xFF0F172A),
          ],
        ),
        shape: AppShape.all(AppCorner.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: ShapeDecoration(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.22),
                  shape: AppShape.full,
                ),
                child: const Text(
                  '深色背景对照',
                  style: TextStyle(
                    color: Color(0xFF7DD3FC),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: ShapeDecoration(
                  color: const Color(0xFFF472B6).withValues(alpha: 0.22),
                  shape: AppShape.full,
                ),
                child: const Text(
                  '高光与色散',
                  style: TextStyle(
                    color: Color(0xFFF9A8D4),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '深色图片与夜景封面穿过玻璃底栏时的对比度预览',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '观察底栏 45° 斜角白高光以及按压拖动时水滴胶囊边缘的彩色折射。',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClosingTextPreviewCard extends StatelessWidget {
  const _ClosingTextPreviewCard();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return MingCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '密集文字底栏穿透测试 · 0123456789',
            style: AppTextStyle.headline
                .of(context)
                .copyWith(color: scheme.onSurface, height: 1.35),
          ),
          const SizedBox(height: 8),
          Text(
            '可以随时拖动下方「磨砂效果」与「玻璃折射」滑块，对比 0% 纯透明'
            '水晶质感与 20%–55% 轻雾质感在文字密集页面上的阅读舒适度。',
            style: AppTextStyle.body
                .of(context)
                .copyWith(fontSize: 15, height: 1.5, color: scheme.onSurface),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- 控制面板

class _ControlPanel extends ConsumerWidget {
  const _ControlPanel({
    required this.glassEnabled,
    required this.style,
    required this.frost,
    required this.refraction,
    required this.onGlassEnabledChanged,
    required this.onStyleChanged,
    required this.onPresetSelected,
  });

  final bool glassEnabled;
  final DockGlassPreset style;
  final double frost;
  final double refraction;
  final ValueChanged<bool> onGlassEnabledChanged;
  final ValueChanged<DockGlassPreset> onStyleChanged;
  final void Function(double frost, double refraction) onPresetSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = context.colorScheme;
    final int frostPct = (frost * 100).round();
    final int refractPct = (refraction * 100).round();
    final TextScaler controlScaler = MediaQuery.textScalerOf(context).clamp(
      minScaleFactor: 0.9,
      maxScaleFactor: 1.1,
    );

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: controlScaler),
      child: Container(
        decoration: ShapeDecoration(
          color: context.surfaceLevel.next.colorOf(scheme),
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          shadows: <BoxShadow>[
            BoxShadow(
              color: scheme.shadow.withValues(
                alpha: scheme.brightness == Brightness.dark ? 0.36 : 0.08,
              ),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.paddingOf(context).bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (!glassEnabled) ...<Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: ShapeDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  shape: AppShape.all(AppCorner.md),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '模糊效果总开关已关闭，开启后底栏液态玻璃实时生效',
                        style: AppTextStyle.footnote
                            .of(context)
                            .copyWith(color: scheme.onSurface),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      key: const ValueKey('dock-glass-enable-switch'),
                      value: glassEnabled,
                      onChanged: onGlassEnabledChanged,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            // 风格胶囊（hobo HoboCapsule 同款语义）：prism 磨砂 / 清透液态玻璃
            SegmentedControl<DockGlassPreset>(
              value: style,
              onChanged: onStyleChanged,
              segments: const <(DockGlassPreset, String)>[
                (DockGlassPreset.prism, 'Prism 磨砂'),
                (DockGlassPreset.crystal, '清透液态玻璃'),
              ],
            ),
            const SizedBox(height: 14),
            if (style == DockGlassPreset.prism) ...<Widget>[
              Text(
                '当前使用 Prism 默认磨砂胶囊，在密集文字上方保持高对比度。'
                '切换到「清透液态玻璃」后可分别调节磨砂程度与边缘折射强度。',
                style: AppTextStyle.footnote.of(context).copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                key: const ValueKey('dock-glass-try-crystal'),
                onPressed: () => onStyleChanged(DockGlassPreset.crystal),
                child: const Text('切换为清透液态玻璃'),
              ),
            ] else ...<Widget>[
              Row(
                children: <Widget>[
                  _PresetChip(
                    label: '纯透强折射',
                    active: frostPct == 0 && refractPct == 100,
                    onTap: () => onPresetSelected(0.0, 1.0),
                  ),
                  const SizedBox(width: 8),
                  _PresetChip(
                    label: '轻雾清透',
                    active: frostPct == 20 && refractPct == 85,
                    onTap: () => onPresetSelected(0.20, 0.85),
                  ),
                  const SizedBox(width: 8),
                  _PresetChip(
                    label: '柔雾玻璃',
                    active: frostPct == 55 && refractPct == 60,
                    onTap: () => onPresetSelected(0.55, 0.60),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _GlassSliderRow(
                sliderKey: const ValueKey('dock-frost-slider'),
                title: '磨砂效果',
                valueText: '$frostPct%',
                leftLabel: '透明',
                rightLabel: '磨砂',
                value: frost,
                onChanged: (double v) =>
                    ref.read(dockFrostAmountProvider.notifier).set(v),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Container(
                  height: 0.5,
                  color: scheme.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              _GlassSliderRow(
                sliderKey: const ValueKey('dock-refraction-slider'),
                title: '玻璃折射',
                valueText: '$refractPct%',
                leftLabel: '无折射',
                rightLabel: '强折射',
                value: refraction,
                onChanged: (double v) =>
                    ref.read(dockRefractionAmountProvider.notifier).set(v),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Expanded(
      child: PressSurface(
        fill: active
            ? scheme.primary.withValues(alpha: 0.16)
            : scheme.onSurface.withValues(alpha: 0.06),
        shape: AppShape.full,
        onPressed: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.caption1
                .of(context, emphasized: active)
                .copyWith(
                  color: active ? scheme.primary : scheme.onSurfaceVariant,
                ),
          ),
        ),
      ),
    );
  }
}

class _GlassSliderRow extends StatelessWidget {
  const _GlassSliderRow({
    required this.sliderKey,
    required this.title,
    required this.valueText,
    required this.leftLabel,
    required this.rightLabel,
    required this.value,
    required this.onChanged,
  });

  final Key sliderKey;
  final String title;
  final String valueText;
  final String leftLabel;
  final String rightLabel;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              title,
              style: AppTextStyle.subheadline
                  .of(context, emphasized: true)
                  .copyWith(color: scheme.onSurface),
            ),
            const Spacer(),
            Text(
              valueText,
              style: AppTextStyle.footnote
                  .of(context, emphasized: true)
                  .toTabular
                  .copyWith(color: scheme.primary),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          children: <Widget>[
            SizedBox(
              width: 44,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  leftLabel,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTextStyle.caption1
                      .of(context)
                      .copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
            Expanded(
              child: Slider(
                key: sliderKey,
                value: value.clamp(0.0, 1.0),
                min: 0.0,
                max: 1.0,
                // hobo 同款：20 档（步进 5%）
                divisions: 20,
                label: valueText,
                onChanged: onChanged,
              ),
            ),
            SizedBox(
              width: 44,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  rightLabel,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTextStyle.caption1
                      .of(context)
                      .copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
