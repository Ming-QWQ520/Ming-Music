import 'package:flutter/widgets.dart';

import 'navigator.dart';

/// What a two-pane host is showing on its detail side.
///
/// The pane keeps a navigator of its own, so a detail pushed from inside the
/// detail (a comment opening its replies, a post opening its author) stays on
/// the right instead of covering the list.
class DetailPaneController extends ChangeNotifier {
  WidgetBuilder? _content;
  Object? _selection;
  int _revision = 0;
  GlobalKey<NavigatorState> _navigatorKey = GlobalKey(
    debugLabel: 'detail-pane-0',
  );

  WidgetBuilder? get content => _content;

  /// Identity of what the pane shows, for a list to mark as selected.
  Object? get selection => _selection;

  bool get hasContent => _content != null;

  /// Changes with every [show], so the pane's navigator starts over instead of
  /// stacking the newly chosen item on top of the last one.
  int get revision => _revision;

  GlobalKey<NavigatorState> get navigatorKey => _navigatorKey;

  /// Shows [builder] as the pane's first page.
  void show(WidgetBuilder builder, {Object? selection}) {
    _content = builder;
    _selection = selection;
    _revision++;
    _navigatorKey = GlobalKey(debugLabel: 'detail-pane-$_revision');
    notifyListeners();
  }

  void clear() {
    if (_content == null) {
      return;
    }
    _content = null;
    _selection = null;
    _revision++;
    _navigatorKey = GlobalKey(debugLabel: 'detail-pane-$_revision');
    notifyListeners();
  }

  /// Whether [context] sits inside this pane, so a push belongs to the pane.
  bool owns(BuildContext context) {
    final navigator = Navigator.maybeOf(context);
    return navigator != null && navigator == _navigatorKey.currentState;
  }

  /// Takes one step back inside the pane: one page off its own stack, or the
  /// pane emptied. Returns false when there was nothing to step back from.
  bool handleBack() {
    final navigator = _navigatorKey.currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
      return true;
    }
    if (hasContent) {
      clear();
      return true;
    }
    return false;
  }
}

/// Hands the pane down to whatever a page's own pushes consult.
class DetailPaneScope extends InheritedNotifier<DetailPaneController> {
  const DetailPaneScope({
    super.key,
    required DetailPaneController controller,
    required super.child,
  }) : super(notifier: controller);

  static DetailPaneController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DetailPaneScope>()?.notifier;

  static DetailPaneController requireOf(BuildContext context) {
    final controller = maybeOf(context);
    assert(controller != null, 'No DetailPaneScope found above $context.');
    return controller!;
  }
}

/// The detail side: a navigator of its own, or [placeholder] while the master
/// has nothing selected.
class DetailPane extends StatelessWidget {
  const DetailPane({
    super.key,
    required this.controller,
    required this.placeholder,
  });

  final DetailPaneController controller;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final content = controller.content;
        if (content == null) {
          return placeholder;
        }
        return Navigator(
          key: controller.navigatorKey,
          onGenerateRoute: (settings) =>
              CardPageRoute<void>(settings: settings, builder: content),
        );
      },
    );
  }
}
