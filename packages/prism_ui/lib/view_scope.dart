import 'package:flutter/widgets.dart';

/// 移动端判定阈值（宿主未安装 ViewScope 时的回退判定，与常见平板分界一致）
const double kViewScopeMobileBreakpoint = 600;

enum ViewScopeAspect { size, isMobile, windowControls }

class ViewScope extends InheritedModel<ViewScopeAspect> {
  const ViewScope({
    super.key,
    required this.size,
    required this.isMobile,
    this.windowControls = Size.zero,
    required super.child,
  });

  final Size size;
  final bool isMobile;

  /// Caption controls the window draws over a page's top trailing corner.
  final Size windowControls;

  static ViewScope? _maybeOf(BuildContext context, ViewScopeAspect aspect) =>
      InheritedModel.inheritFrom<ViewScope>(context, aspect: aspect);

  /// 宿主未安装 ViewScope 时的回退作用域：由 MediaQuery 派生，
  /// **绝不抛异常**（AOT 包 assert 被剥离，旧实现 `scope!` 直接空指针
  /// 崩溃 —— 实证：宿主用 MaterialApp 而非 PrismApp 时 prism AppBar
  /// 全部崩溃，设置页无法进入）。构造一个永不挂载的取值用实例。
  static ViewScope _fallbackOf(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    return ViewScope(
      size: size,
      isMobile: size.shortestSide < kViewScopeMobileBreakpoint,
      child: const SizedBox.shrink(),
    );
  }

  static ViewScope _of(BuildContext context, ViewScopeAspect aspect) {
    final ViewScope? scope = _maybeOf(context, aspect);
    if (scope != null) return scope;
    return _fallbackOf(context);
  }

  static Size sizeOf(BuildContext context) {
    final ViewScope? scope = _maybeOf(context, ViewScopeAspect.size);
    return scope?.size ?? MediaQuery.sizeOf(context);
  }

  static bool isMobileOf(BuildContext context, {bool listen = true}) {
    if (listen) {
      return _of(context, ViewScopeAspect.isMobile).isMobile;
    }
    final ViewScope? scope =
        context.getInheritedWidgetOfExactType<ViewScope>();
    if (scope != null) return scope.isMobile;
    return MediaQuery.sizeOf(context).shortestSide <
        kViewScopeMobileBreakpoint;
  }

  static Size windowControlsOf(BuildContext context) {
    final ViewScope? scope = _maybeOf(context, ViewScopeAspect.windowControls);
    return scope?.windowControls ?? Size.zero;
  }

  @override
  bool updateShouldNotify(ViewScope oldWidget) =>
      size != oldWidget.size ||
      isMobile != oldWidget.isMobile ||
      windowControls != oldWidget.windowControls;

  @override
  bool updateShouldNotifyDependent(
    ViewScope oldWidget,
    Set<ViewScopeAspect> dependencies,
  ) => dependencies.any(
    (aspect) => switch (aspect) {
      ViewScopeAspect.size => size != oldWidget.size,
      ViewScopeAspect.isMobile => isMobile != oldWidget.isMobile,
      ViewScopeAspect.windowControls =>
        windowControls != oldWidget.windowControls,
    },
  );
}
