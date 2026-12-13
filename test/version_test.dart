import 'package:flutter_test/flutter_test.dart';
import 'package:ming_music/windows/version.dart';

void main() {
  test('Windows 端 appVersion 与发行线一致（0.1.0）', () {
    // 需求：Windows 端版本号定为 0.1.0（与主工程 pubspec 0.1.0+3 对齐），
    // 更新检查走 Releases 标签比对。
    expect(appVersion, '0.1.0');
  });

  test('compareVersions', () {
    expect(compareVersions('3.0.0', '3.0.0'), 0);
    expect(compareVersions('3.0.1', '3.0.0'), greaterThan(0));
    expect(compareVersions('v3.1', '3.0.9'), greaterThan(0));
    expect(compareVersions('2.9.9', '3.0'), lessThan(0));
    expect(compareVersions('3.0.0-beta.1', '3.0.0'), 0);
  });
}
