import 'package:flutter/widgets.dart';

/// The text the components of this package show of their own. The app loads it
/// from its ARB strings through a delegate it registers on the app.
abstract class UiLocalizations {
  static UiLocalizations of(BuildContext context) {
    final localizations = Localizations.of<UiLocalizations>(
      context,
      UiLocalizations,
    );
    if (localizations != null) return localizations;
    // 宿主未注册 delegate 时的回退实现（绝不抛异常）：
    // AOT 包 assert 剥离后旧实现 `localizations!` 直接空指针崩溃 ——
    // 实证：showFloatingDialog 在无 delegate 的宿主里一开就崩。
    // 语言跟随宿主 Localizations（zh 中文，其余英文）。
    final Locale? locale = Localizations.maybeLocaleOf(context);
    return (locale?.languageCode == 'zh')
        ? const _ZhUiLocalizations()
        : const _EnUiLocalizations();
  }

  String get back;

  String get cancel;

  String get clearSearch;

  String get close;

  String get copy;

  String get cut;

  String get dialog;

  String get hidePassword;

  String get more;

  String get noSearchResults;

  String get paste;

  String get reset;

  String get select;

  String get search;

  String get selectAll;

  String get showLess;

  String get showMore;

  String get showPassword;

  String get sort;

  String get submit;
}

/// 回退实现（中文）：宿主未注册 UiLocalizations delegate 时使用，
/// 覆盖组件自身会展示的全部文案。
class _ZhUiLocalizations implements UiLocalizations {
  const _ZhUiLocalizations();

  @override
  String get back => '返回';
  @override
  String get cancel => '取消';
  @override
  String get clearSearch => '清除搜索';
  @override
  String get close => '关闭';
  @override
  String get copy => '复制';
  @override
  String get cut => '剪切';
  @override
  String get dialog => '对话框';
  @override
  String get hidePassword => '隐藏密码';
  @override
  String get more => '更多';
  @override
  String get noSearchResults => '无搜索结果';
  @override
  String get paste => '粘贴';
  @override
  String get reset => '重置';
  @override
  String get select => '选择';
  @override
  String get search => '搜索';
  @override
  String get selectAll => '全选';
  @override
  String get showLess => '收起';
  @override
  String get showMore => '展开';
  @override
  String get showPassword => '显示密码';
  @override
  String get sort => '排序';
  @override
  String get submit => '提交';
}

/// 回退实现（英文）
class _EnUiLocalizations implements UiLocalizations {
  const _EnUiLocalizations();

  @override
  String get back => 'Back';
  @override
  String get cancel => 'Cancel';
  @override
  String get clearSearch => 'Clear search';
  @override
  String get close => 'Close';
  @override
  String get copy => 'Copy';
  @override
  String get cut => 'Cut';
  @override
  String get dialog => 'Dialog';
  @override
  String get hidePassword => 'Hide password';
  @override
  String get more => 'More';
  @override
  String get noSearchResults => 'No search results';
  @override
  String get paste => 'Paste';
  @override
  String get reset => 'Reset';
  @override
  String get select => 'Select';
  @override
  String get search => 'Search';
  @override
  String get selectAll => 'Select all';
  @override
  String get showLess => 'Show less';
  @override
  String get showMore => 'Show more';
  @override
  String get showPassword => 'Show password';
  @override
  String get sort => 'Sort';
  @override
  String get submit => 'Submit';
}
