// 磁盘缓存水合（SWR）：新盘条目不再打源、盘上过期条目先给旧值再后台刷新。

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ming_music/windows/cache/requests.dart';
import 'package:ming_music/windows/music/source.dart';
import 'package:ming_music/windows/state.dart';

import '../support/raw_source.dart';

void _cleanSupport() {
  final support = Directory(AppState.supportDir());
  if (!support.existsSync()) return;
  for (final e in support.listSync(followLinks: false)) {
    e.deleteSync(recursive: true);
  }
}

Future<void> _waitFor(FutureOr<bool> Function() test) async {
  for (var i = 0; i < 80; i++) {
    if (await test()) return;
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
  expect(await test(), isTrue);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(_cleanSupport);
  tearDown(_cleanSupport);

  test(
    'getData hydrates a fresh disk entry without another source call',
    () async {
      final source = RawTestSource(
        id: 'cachehydration',
        ops: {Op.home},
        handler: (op, _) async => {
          'sections': [
            {'title': 'home ${1 + 0}'},
          ],
        },
      );
      final app = AppState();
      addTearDown(app.dispose);
      app.sources.add(source);
      final req = DataReq.home('cachehydration');

      final first = await app.getData(req);
      expect(first.sections.single.title, 'home 1');
      await app.cache.flush();

      app.cache.dropMemory();
      final second = await app.getData(req);

      expect(second.sections.single.title, 'home 1');
      expect(source.countOf(Op.home), 1);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'getData falls back to stale disk data when revalidation fails',
    () async {
      var homeCalls = 0;
      var offline = false;
      final source = RawTestSource(
        id: 'cachehydration',
        ops: {Op.home},
        handler: (op, _) async {
          homeCalls++;
          if (offline) {
            throw SourceError(SourceErrorKind.failed, 'offline');
          }
          return {
            'sections': [
              {'title': 'home $homeCalls'},
            ],
          };
        },
      );
      final app = AppState();
      addTearDown(app.dispose);
      app.sources.add(source);
      final req = DataReq.home('cachehydration');

      final first = await app.getData(req);
      expect(first.sections.single.title, 'home 1');
      await app.cache.flush();

      final cacheFile = Directory(app.cache.dir)
          .listSync(recursive: true)
          .whereType<File>()
          .singleWhere((f) => f.path.endsWith('.json'));
      final stored = jsonDecode(cacheFile.readAsStringSync()) as Map;
      stored['at'] = DateTime.now()
          .subtract(const Duration(minutes: 6))
          .millisecondsSinceEpoch;
      cacheFile.writeAsStringSync(jsonEncode(stored), flush: true);

      offline = true;
      app.cache.dropMemory();
      final stale = await app.getData(req);

      expect(stale.sections.single.title, 'home 1');
      await _waitFor(() async => homeCalls == 2);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}
