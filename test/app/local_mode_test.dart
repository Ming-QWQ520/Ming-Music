import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ming_music/windows/data.dart';
import 'package:ming_music/windows/music/models.dart' as m;
import 'package:ming_music/windows/music/source.dart';
import 'package:ming_music/windows/state.dart';
import 'package:path/path.dart' as p;

class _Remote extends Source {
  _Remote(String id, this.ops) : info = m.SourceInfo(id: id, name: id);

  @override
  final m.SourceInfo info;

  @override
  final Set<String> ops;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('全新安装默认音乐源为网易云（第四十五批需求）', () {
    // 清掉同套件内 setSource 写入的 prefs，模拟首启
    final prefs = File(p.join(AppState.supportDir(), 'prefs.json'));
    if (prefs.existsSync()) prefs.deleteSync();
    final fresh = AppState();
    addTearDown(fresh.dispose);
    expect(fresh.chosenSource, 'netease');
    // 源未注册时启动呈 pending（真实应用 main 同步 initSources 后立即就绪）
    expect(fresh.pendingSource, isTrue);
    expect(fresh.effectiveSourceId, 'netease');
  });

  late AppState app;
  setUp(() {
    app = AppState();
    app.sources.add(_Remote('remote', {Op.home, Op.browse}));
    app.sources.add(_Remote('homeOnly', {Op.home}));
    app.sources.add(_Remote('bare', {}));
    app.sourcesLoaded = true;
  });
  tearDown(() => app.dispose());

  test('本地模式：没有首页和发现，⌘1～4 只对应音乐库和搜索', () {
    app.setSource('local');
    expect(app.localMode, isTrue);
    expect(app.visibleTabs, [2, 3]);
    app.goTab(0);
    expect(app.path, '/library/albums');
    app.goTab(1);
    expect(app.path, '/library/albums');
  });

  test('换成本地时停在首页：换到音乐库', () {
    app.setSource('remote');
    expect(app.localMode, isFalse);
    expect(app.visibleTabs, [0, 1, 2, 3]);
    app.goTab(0);
    expect(app.path, '/home');
    app.setSource('local');
    expect(app.path, '/library/albums');
  });

  test('插件不提供 browse：没有发现，换过去回到首页', () {
    app.setSource('remote');
    app.goTab(1);
    expect(app.path, '/discover');
    app.setSource('homeOnly');
    expect(app.hasHome, isTrue);
    expect(app.hasDiscover, isFalse);
    expect(app.visibleTabs, [0, 2, 3]);
    expect(app.path, '/home');
    app.goTab(1);
    expect(app.path, '/library/albums');
  });

  test('换源时回到新源的起始页，清掉历史', () {
    app.setSource('remote');
    expect(app.path, '/home');
    app.go('/album/x');
    app.setSource('bare');
    expect(app.path, '/library/albums');
    expect(app.canBack, isFalse);
    expect(app.canForward, isFalse);
  });

  test('在设置里换源：留在设置，后退回到起始页', () {
    app.setSource('bare');
    app.go('/settings');
    app.setSource('remote');
    expect(app.path, '/settings');
    app.back();
    expect(app.path, '/home');
    expect(app.canBack, isFalse);
  });

  test('插件两个都不提供：和本地模式一样', () {
    app.setSource('bare');
    expect(app.visibleTabs, [2, 3]);
  });

  test('插件还没加载完：先当作有首页和发现', () {
    app.sourcesLoaded = false;
    app.setSource('notLoaded');
    expect(app.pendingSource, isTrue);
    expect(app.effectiveSourceId, 'notLoaded');
    expect(app.localMode, isFalse);
    expect(app.hasHome, isTrue);
    expect(app.hasDiscover, isTrue);
    expect(app.library, isNull);
  });

  test('纯本地模式启动：sourcesLoaded 为 false 时不进入 pendingPluginSource', () {
    app.setSource('local');
    app.sourcesLoaded = false;
    expect(app.pendingSource, isFalse);
    expect(app.effectiveSourceId, 'local');
    expect(app.localMode, isTrue);
  });

  test('插件加载完成前手动切回本地：立即退出 pending 状态', () {
    app.sourcesLoaded = false;
    app.setSource('notLoaded');
    expect(app.pendingSource, isTrue);
    app.setSource('local');
    expect(app.pendingSource, isFalse);
    expect(app.chosenSource, 'local');
    expect(app.effectiveSourceId, 'local');
    expect(app.localMode, isTrue);
  });

  test('插件缺失：pluginsLoaded 为 true 后回退本地', () {
    app.sourcesLoaded = false;
    app.setSource('missing');
    expect(app.pendingSource, isTrue);
    expect(app.effectiveSourceId, 'missing');

    // 测试名即语义：pluginsLoaded 也置 true 后离开 pending（第四十五批
    // 恢复插件机制后 pendingSource 需等 sourcesLoaded && pluginsLoaded）
    app.sourcesLoaded = true;
    app.pluginsLoaded = true;
    expect(app.pendingSource, isFalse);
    expect(app.effectiveSourceId, 'local');
    expect(app.localMode, isTrue);
  });

  test('换源时清空播放队列，关掉正在播放', () async {
    app.setSource('remote');
    app.playList([
      Track.of(
        const m.Track(id: '1', name: 'A', source: 'nosrc', duration: 1000),
      ),
    ]);
    app.openNowPlaying();
    expect(app.queue, isNotEmpty);
    app.setSource('homeOnly');
    expect(app.queue, isEmpty);
    expect(app.npOpen, isFalse);
    expect(app.queueFrom, '');
    // Wait for _sync to fail fetching the URL, then dispose
    await Future<void>.delayed(const Duration(milliseconds: 350));
  });
}
