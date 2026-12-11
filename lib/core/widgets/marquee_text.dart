/// 单行跑马灯文本（需求：往返滚动）——
///
/// 行为（需求：滚动至最右侧停留 3s 后向左滚动回起点，停留 3s 后
/// 再向右滚动，一直重复）：
///  - 文本未溢出：静态显示；
///  - 溢出：向左平移至文本尽头（露出结尾）→ 停留 [endPause] →
///    平滑滚回起点 → 再停留 [endPause] → 循环往复（乒乓式，
///    不再旧版的「瞬间回跳」）；滚动时长与溢出宽度成正比
///    （约 40ms/px，不低于 1.6s）。
///
/// 参考 kgka_Music_hl `_MarqueeSingleLine` 的溢出测量思路。
library;

import 'package:flutter/material.dart';

class MarqueeText extends StatefulWidget {
  const MarqueeText(
    this.text, {
    super.key,
    this.style,
    this.maxLines = 1,
    this.overflowIndent = 24,
    this.velocity = 40,
    this.endPause = const Duration(seconds: 3),
    this.textAlign = TextAlign.start,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;

  /// 尾部渐隐遮罩宽度（右侧淡出，避免文字生硬截断）
  final double overflowIndent;

  /// 滚动速度（px/s）
  final double velocity;

  /// 滚到尽头/起点后的停留时长
  final Duration endPause;

  /// 文本对齐（未溢出时生效；溢出滚动时恒为左对齐往返）
  final TextAlign textAlign;

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

/// 乒乓位移分数：0 = 起点，1 = 尽头。
/// [sScroll] = 单程滚动段占比，[sPause] = 单个停留段占比（两段滚动 +
/// 两段停留恰好转满一圈：2·sScroll + 2·sPause = 1）：
///  [0, sScroll)                     0→1 向尽头滚；
///  [sScroll, sScroll+sPause)        1   尽头停留；
///  [sScroll+sPause, 2·sScroll+sPause) 1→0 滚回起点；
///  其余                              0   起点停留（循环回 0 前恒为 0）。
/// 第十八批修复：旧实现只传滚动占比并假定四段等长（s=0.25 才能转满一圈），
/// 滚动段比停留段短时回程段恰好在 t=1.0 收尾 —— 起点停留被整段吞掉，
/// 观感「只在末尾停顿、首部不停顿」。
@visibleForTesting
double marqueePong(double t, double sScroll, double sPause) {
  if (t < sScroll) return t / sScroll;
  if (t < sScroll + sPause) return 1;
  if (t < 2 * sScroll + sPause) {
    return 1 - (t - sScroll - sPause) / sScroll;
  }
  return 0;
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this);

  /// 溢出宽度（>0 才滚动）
  double _overflow = 0;

  Duration _scrollDuration(double overflow) {
    final double ms = (overflow / widget.velocity) * 1000;
    return Duration(milliseconds: ms.clamp(1600.0, 12000.0).round());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(MarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.style != widget.style) {
      _overflow = 0;
      _measure();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// 文本排版测量溢出宽度，配置控制器时长
  void _measure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final RenderBox? box = context.findRenderObject() as RenderBox?;
      final double width = box?.size.width ?? 0;
      if (width <= 0) return;

      final TextPainter painter = TextPainter(
        text: TextSpan(text: widget.text, style: widget.style),
        textDirection: TextDirection.ltr,
        maxLines: widget.maxLines,
      )..layout(maxWidth: double.infinity);
      final double textWidth = painter.width;
      painter.dispose();

      final double overflow = (textWidth - width).clamp(0.0, double.infinity);
      if ((overflow - _overflow).abs() < 0.5) return;
      setState(() => _overflow = overflow);

      if (overflow > 0) {
        // 乒乓总时长 = 去 + 停 + 回 + 停（2·scroll + 2·pause，恰好转满一圈）
        final Duration half = _scrollDuration(overflow) + widget.endPause;
        _ctrl.duration = half * 2;
        if (!_ctrl.isAnimating) _ctrl.repeat();
      } else {
        _ctrl.stop();
        _ctrl.value = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle style =
        (widget.style ?? DefaultTextStyle.of(context).style);
    final bool scrollable = _overflow > 0;

    final Widget content = Text(
      widget.text,
      maxLines: widget.maxLines,
      textAlign: widget.textAlign,
      overflow: scrollable ? TextOverflow.visible : TextOverflow.ellipsis,
      softWrap: false,
      style: style,
    );

    if (!scrollable) return content;

    return ClipRect(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (BuildContext ctx, Widget? child) {
          final Duration total = _ctrl.duration ?? const Duration(seconds: 8);
          final double totalMs = total.inMilliseconds
              .clamp(1, 1 << 31)
              .toDouble();
          final double sScroll = scroll(total).inMilliseconds / totalMs;
          final double sPause = widget.endPause.inMilliseconds / totalMs;
          final double p = marqueePong(_ctrl.value, sScroll, sPause);
          return Transform.translate(
            offset: Offset(-_overflow * p, 0),
            child: child,
          );
        },
        child: content,
      ),
    );
  }

  /// 单程滚动时长（总时长 - 两个停留段）
  Duration scroll(Duration total) => total - widget.endPause * 2;
}
