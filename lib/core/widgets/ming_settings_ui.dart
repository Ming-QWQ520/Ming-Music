/// MingMusic 设置页组件体系（第三十六批：完全仿照 hobo 项目
/// `lib/ui/widgets/common.dart` + `press_scale.dart`，iOS 分组列表风）：
///
///  - [MingPage]：页面骨架（浮动毛玻璃顶栏 + 内容，滚动内容自行留白）；
///  - [MingSection]：一组设置项（超椭圆分组卡 + 0.5dp 发丝分隔线）；
///  - [MingRow]：一行「标题 + 副标题 + 尾部开关/箭头」；
///  - [MingCard]：可点圆角卡（按住缩放反馈）；
///  - [showMingChoices]：浮动对话框选项卡（选择器统一入口）；
///  - [showMingConfirm]：确认弹窗。
///
/// 全部基于 hobo 同源 prism_ui 组件（PrismScaffold / PressSurface /
/// SurfaceLevel / AppShape / AppTextStyle / GlyphIcon），观感与 hobo
/// 设置页逐像素对齐。
library;

import 'dart:async';
import 'dart:ui' show ImageFilter;

// prism 的 AlertDialog / TextButton（iOS 风格）与 Material 同名 ——
// hobo 的组件体系用 prism 版（AlertDialog.title 是 String），此处 hide 掉
// Material 版同名组件。
import 'package:flutter/material.dart'
    hide
        AlertDialog,
        TextButton,
        TextField,
        IconButton,
        ColorScheme,
        AppBar;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../features/settings/providers/settings_providers.dart';

// ---------------------------------------------------------------- 顶栏

/// 顶栏的毛玻璃底：内容从下面滚过时透出模糊的影子，而不是被整块底色盖住
/// （hobo HoboBlurBar 同款）。
class MingBlurBar extends ConsumerWidget {
  const MingBlurBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = context.colorScheme;
    final Color tint = SurfaceLevel.page.colorOf(scheme);
    // 「模糊效果」（hobo blurEffects 语义）关掉时退回实色。
    if (!ref.watch(glassEnabledProvider)) {
      return ColoredBox(color: tint, child: child);
    }
    // sigma 12 在高分屏上仍有柔和毛玻璃感，同时显著降低逐帧回读模糊开销；
    // 外层隔离 RepaintBoundary，减少顶栏与滚动列表之间的重绘扩散。
    return RepaintBoundary(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: ColoredBox(
            color: tint.withValues(
              alpha: scheme.brightness == Brightness.dark ? 0.72 : 0.76,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// 可滑出隐藏的顶栏壳：完全移出视口后自动 [Offstage]，把内部 [BackdropFilter]
/// 从合成树中撤掉，避免隐藏期间仍参与每帧光栅合成（hobo HoboSlideHidden 同款）。
class MingSlideHidden extends StatefulWidget {
  const MingSlideHidden({
    super.key,
    required this.hidden,
    required this.child,
    this.offset = const Offset(0, -1),
    this.duration = const Duration(milliseconds: 220),
    this.curve = Curves.easeOutCubic,
  });

  final bool hidden;
  final Widget child;
  final Offset offset;
  final Duration duration;
  final Curve curve;

  @override
  State<MingSlideHidden> createState() => _MingSlideHiddenState();
}

class _MingSlideHiddenState extends State<MingSlideHidden> {
  late bool _offstage = widget.hidden;

  @override
  void didUpdateWidget(covariant MingSlideHidden oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.hidden && _offstage) {
      _offstage = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Offstage(
      offstage: _offstage,
      child: AnimatedSlide(
        offset: widget.hidden ? widget.offset : Offset.zero,
        duration: widget.duration,
        curve: widget.curve,
        onEnd: () {
          if (widget.hidden && !_offstage && mounted) {
            setState(() => _offstage = true);
          }
        },
        child: widget.child,
      ),
    );
  }
}

/// prism 的页内顶栏。`PrismScaffold.bar` 要的是 [PreferredSizeWidget]，
/// 而 prism 的 [AppBar] 只是普通组件，这里补上首选高度（hobo HoboAppBar 同款）。
class MingAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MingAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.titleTextStyle,
    this.toolbarHeight,
    this.titleSpacing,
    this.centerTitle = false,
    this.hidden = false,
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget> actions;
  final TextStyle? titleTextStyle;
  final double? toolbarHeight;
  final double? titleSpacing;
  final bool centerTitle;

  /// 滚动内容时整条顶栏向上滑走。
  final bool hidden;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? pageToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return MingSlideHidden(
      hidden: hidden,
      // 毛玻璃：列表滚到顶栏下面时只透出模糊的一层，和底栏是同一套观感。
      child: MingBlurBar(
        child: AppBar(
          leading: leading,
          title: title,
          actions: actions,
          centerTitle: centerTitle,
          titleTextStyle: titleTextStyle,
          toolbarHeight: toolbarHeight,
          titleSpacing: titleSpacing,
          // 不裁掉自己，向上滑出的部分才不会被 ClipRect 截断。
          clipBehavior: Clip.none,
        ),
      ),
    );
  }
}

/// 页面骨架：浮动标题栏 + 内容。内容自己处理顶部留白（见 [pageTopInset]）
/// （hobo HoboPage 同款）。
class MingPage extends StatelessWidget {
  const MingPage({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.leading,
    this.titleTextStyle,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.hidden = false,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? leading;
  final TextStyle? titleTextStyle;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;

  /// 滚动内容时整条顶栏向上滑走。
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return PrismScaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      bar: MingAppBar(
        leading: leading,
        title: Text(title),
        titleTextStyle:
            titleTextStyle ??
            AppTextStyle.title3
                .of(context, emphasized: true)
                .copyWith(color: context.colorScheme.onSurface),
        actions: actions,
        hidden: hidden,
      ),
      body: body,
    );
  }
}

/// 返回按钮：和 prism 的页内导航一致的细箭头。
class MingBackButton extends StatelessWidget {
  const MingBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      tooltip: '返回',
      icon: const GlyphIcon(Glyphs.chevronBack, size: 26),
    );
  }
}

/// 副标题小按钮（顶栏右侧的「恢复默认」这类）。
class MingBarAction extends StatelessWidget {
  const MingBarAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        label,
        style: AppTextStyle.footnote
            .of(context, emphasized: true)
            .copyWith(color: context.colorScheme.primary),
      ),
    );
  }
}

// ---------------------------------------------------------------- 留白

/// 页面内容顶部留白：浮动标题栏的高度。
double pageTopInset(BuildContext context) => context.appBarInset + 8;

/// 滚动内容底部留白：避开悬浮底栏与系统手势条。
double pageBottomInset(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom + 24;

// ---------------------------------------------------------------- 卡片与行

/// 卡片的圆角，和 prism 的列表卡一致。
const double mingCardRadius = AppCorner.lg;

/// 卡片按下时缩到 98.5%：整卡够大，缩太多会显得在抖。
const mingCardPressScale = 0.985;

/// 按下即缩小的容器（hobo PressScale 同款）：只挂 [Listener] 不进手势
/// 竞技场，滚动区域里延迟触发，快速滑动列表不会看到卡片一缩一缩。
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    this.scale = 0.97,
    this.enabled = true,
    this.holdDelay,
    required this.child,
  });

  /// 按下时缩到多小。
  final double scale;
  final bool enabled;

  /// 按下后等多久才开始缩。null 表示自动：在可滚动区域里延迟 60ms。
  final Duration? holdDelay;

  final Widget child;

  /// 可滚动区域里按下后等这么久才缩，比一般手指开始滑动的时刻稍晚一点。
  static const inScrollHold = Duration(milliseconds: 60);

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  static const _down = Duration(milliseconds: 90);
  static const _up = Duration(milliseconds: 140);

  /// 比 kTouchSlop（18）更早：手指一动就回弹，不等手势竞技场判负。
  static const _cancelSlop = 10.0;

  AnimationController? _press;
  CurvedAnimation? _curve;

  int? _pointer;
  Offset? _origin;
  Timer? _hold;
  ScrollPosition? _scroll;
  double _pixels = 0;
  double _downPixels = 0;

  AnimationController _ensureController() {
    final AnimationController? existing = _press;
    if (existing != null) return existing;
    final AnimationController controller = AnimationController(
      vsync: this,
      duration: _down,
      reverseDuration: _up,
    );
    _press = controller;
    _curve = CurvedAnimation(parent: controller, curve: Curves.easeOutCubic);
    if (mounted) setState(() {});
    return controller;
  }

  void _attachScroll(ScrollPosition? scroll) {
    if (identical(_scroll, scroll)) return;
    _scroll?.removeListener(_onScroll);
    _scroll = scroll;
    _pixels = scroll?.pixels ?? 0;
    scroll?.addListener(_onScroll);
  }

  void _detachScroll() {
    _scroll?.removeListener(_onScroll);
    _scroll = null;
  }

  @override
  void dispose() {
    _hold?.cancel();
    _detachScroll();
    _curve?.dispose();
    _press?.dispose();
    super.dispose();
  }

  bool get _active => widget.enabled && !context.disableAnimations;

  Duration _delayFor(ScrollPosition? scroll) =>
      widget.holdDelay ??
      (scroll == null ? Duration.zero : PressScale.inScrollHold);

  /// 位置真的动了才叫滚动：看偏移量而非 isScrollingNotifier。
  void _onScroll() {
    final double pixels = _scroll?.pixels ?? 0;
    if ((pixels - _pixels).abs() <= 0.5) return;
    _pixels = pixels;
    _release();
  }

  bool get _scrolledSinceDown {
    final ScrollPosition? scroll = _scroll;
    return scroll != null && (scroll.pixels - _downPixels).abs() > 0.5;
  }

  void _onDown(PointerDownEvent event) {
    if (!_active || _pointer != null) return;
    final ScrollPosition? scroll = Scrollable.maybeOf(context)?.position;
    _pointer = event.pointer;
    _origin = event.position;
    _downPixels = scroll?.pixels ?? 0;
    _attachScroll(scroll);
    final Duration delay = _delayFor(scroll);
    if (delay <= Duration.zero) {
      _ensureController().forward();
      return;
    }
    _hold = Timer(delay, () {
      _hold = null;
      if (!mounted || _pointer == null || _scrolledSinceDown) return;
      _ensureController().forward();
    });
  }

  void _onMove(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    final Offset? origin = _origin;
    if (origin == null) return;
    if ((event.position - origin).distance > _cancelSlop) _release();
  }

  void _release() {
    _hold?.cancel();
    _hold = null;
    _detachScroll();
    final bool pressed = _pointer != null;
    _pointer = null;
    _origin = null;
    if (pressed) _press?.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final CurvedAnimation? curve = _curve;
    return Listener(
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedBuilder(
        animation: curve ?? kAlwaysDismissedAnimation,
        builder: (BuildContext context, Widget? child) {
          final double value = curve?.value ?? 0.0;
          return Transform.scale(
            scale: 1 - (1 - widget.scale) * value,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// 一张圆角卡片，可点。卡片内边距默认 16（hobo HoboCard 同款）。
class MingCard extends StatelessWidget {
  const MingCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onPressed,
    this.onLongPress,
    this.fill,
    this.radius = mingCardRadius,
    this.border,
    this.pressScale = mingCardPressScale,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Color? fill;
  final double radius;
  final BorderSide? border;
  final double pressScale;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final Widget card = PressSurface(
      fill: fill ?? context.surfaceLevel.next.colorOf(scheme),
      shape: border == null
          ? AppShape.all(radius)
          : AppShape.all(radius).copyWith(side: border),
      padding: padding,
      onPressed: onPressed,
      child: child,
    );
    final bool pressable = onPressed != null || onLongPress != null;
    final Widget scaled =
        pressable && pressScale != 1
        ? PressScale(scale: pressScale, child: card)
        : card;
    if (onLongPress == null) return scaled;
    return GestureDetector(
      onLongPress: () {
        Feedback.forLongPress(context);
        onLongPress!();
      },
      behavior: HitTestBehavior.opaque,
      child: scaled,
    );
  }
}

/// 一行「标题 + 副标题 + 右侧箭头/开关」的设置项（hobo HoboRow 同款）。
///
/// **别同时给 [trailing] 一个开关、又给整行 [onPressed]**：整行的按压面会在
/// 按下时先接住点击，里面的开关永远收不到。需要两者都行时，把整行包一层
/// `GestureDetector`（行本身不传 [onPressed]），开关就能自己吃掉自己那一块。
class MingRow extends StatelessWidget {
  const MingRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onPressed,
    this.showChevron = false,
    this.danger = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final bool showChevron;
  final bool danger;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final Color color =
        danger ? context.colorScheme.error : context.colorScheme.onSurface;
    return PressSurface(
      fill: const Color(0x00000000),
      shape: AppShape.none,
      padding: padding,
      onPressed: onPressed,
      child: Row(
        children: <Widget>[
          if (leading != null) ...<Widget>[
            IconTheme.merge(
              data: IconThemeData(
                color:
                    danger
                        ? context.colorScheme.error
                        : context.colorScheme.primary,
                size: 22,
              ),
              child: leading!,
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyle.body.of(context).copyWith(color: color),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTextStyle.footnote.of(context).copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[const SizedBox(width: 12), trailing!],
          if (showChevron)
            GlyphIcon(
              Glyphs.chevronForward,
              size: 18,
              color: context.colorScheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}

/// 一组设置项：卡片 + 分隔线（hobo HoboSection 同款，超椭圆裁剪）。
class MingSection extends StatelessWidget {
  const MingSection({
    super.key,
    required this.title,
    required this.children,
    this.footer,
  });

  final String? title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const _MingHairline());
      rows.add(children[i]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 18, 16, 8),
            child: Text(
              title!,
              style: AppTextStyle.footnote
                  .of(context, emphasized: true)
                  .copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: ShapeDecoration(
            color: context.surfaceLevel.next.colorOf(context.colorScheme),
            shape: AppShape.all(mingCardRadius),
          ),
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.circular(mingCardRadius),
            child: Column(children: rows),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 8, 28, 0),
            child: Text(
              footer!,
              style: AppTextStyle.caption1
                  .of(context)
                  .copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

/// 0.5dp 的分隔线：prism 的 Divider 没有 color 参数，这里自己画一条。
class _MingHairline extends StatelessWidget {
  const _MingHairline();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.5,
      margin: const EdgeInsets.only(left: 16),
      color: context.colorScheme.outlineVariant.withValues(alpha: 0.4),
    );
  }
}

// ---------------------------------------------------------------- 空态/弹窗

/// 空态 / 错误态（hobo HoboEmpty 同款）。
class MingEmpty extends StatelessWidget {
  const MingEmpty({
    super.key,
    required this.title,
    this.message,
    this.action,
    this.icon,
  });

  final String title;
  final String? message;
  final Widget? action;
  final Glyph? icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null)
              GlyphIcon(
                icon!,
                size: 44,
                color: context.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.5,
                ),
              ),
            if (icon != null) const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyle.headline
                  .of(context)
                  .copyWith(color: context.colorScheme.onSurface),
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTextStyle.footnote.of(context).copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...<Widget>[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}

/// 一个选项（hobo HoboChoice 同款）。
class MingChoice<T> {
  const MingChoice({
    required this.value,
    required this.label,
    this.subtitle,
    this.leading,
    this.selected = false,
  });

  final T value;
  final String label;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
}

/// 选择一项：浮动对话框里的选项卡。返回选中的值，取消返回 null
/// （hobo showHoboChoices 同款，刻意用 showFloatingDialog 而非 showSheet）。
Future<T?> showMingChoices<T>(
  BuildContext context, {
  required String title,
  required List<MingChoice<T>> choices,
  String cancelText = '取消',
}) {
  return showFloatingDialog<T>(
    context: context,
    child: _MingChoiceCard<T>(title: title, choices: choices, cancelText: cancelText),
  );
}

class _MingChoiceCard<T> extends StatelessWidget {
  const _MingChoiceCard({
    required this.title,
    required this.choices,
    required this.cancelText,
  });

  final String title;
  final List<MingChoice<T>> choices;
  final String cancelText;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: title,
      showRim: false,
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(cancelText),
        ),
      ],
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.5,
          minWidth: 240,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final MingChoice<T> choice in choices)
                MingRow(
                  title: choice.label,
                  subtitle: choice.subtitle,
                  leading: choice.leading,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 10,
                  ),
                  trailing:
                      choice.selected
                          ? GlyphIcon(
                            Glyphs.check,
                            size: 18,
                            color: context.colorScheme.primary,
                          )
                          : null,
                  onPressed: () => Navigator.of(context).pop(choice.value),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 确认弹窗（hobo showHoboConfirm 同款）。
Future<bool?> showMingConfirm(
  BuildContext context, {
  required String title,
  String? message,
  String confirmText = '确定',
  String cancelText = '取消',
  bool destructive = false,
}) {
  return showFloatingDialog<bool>(
    context: context,
    child: AlertDialog(
      title: title,
      showRim: false,
      destructive: destructive,
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelText),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmText),
        ),
      ],
      child:
          message == null
              ? null
              : Text(
                message,
                style: AppTextStyle.subheadline.of(context).copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
    ),
  );
}
