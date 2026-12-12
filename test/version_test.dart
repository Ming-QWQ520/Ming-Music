import 'package:flutter_test/flutter_test.dart';
import 'package:ming_music/windows/version.dart';

void main() {
  test('Windows 端 appVersion 与发行线一致（统一仓库后与 pubspec 解耦）', () {
    // 统一仓库后主工程 pubspec 版本以 Android 发行版为准（0.1.0+3）；
    // Windows 端（lib/windows，YesPlayMusic 源码线）沿用产品版本 3.1.1，
    // 更新检查走 Releases 标签比对。
    expect(appVersion, '3.1.1');
  });

  test('compareVersions', () {
    expect(compareVersions('3.0.0', '3.0.0'), 0);
    expect(compareVersions('3.0.1', '3.0.0'), greaterThan(0));
    expect(compareVersions('v3.1', '3.0.9'), greaterThan(0));
    expect(compareVersions('2.9.9', '3.0'), lessThan(0));
    expect(compareVersions('3.0.0-beta.1', '3.0.0'), 0);
  });
}
