import 'package:flutter_test/flutter_test.dart';
import 'package:ming_music/windows/cache/requests.dart';
import 'package:ming_music/windows/library_pagination.dart';
import 'package:ming_music/windows/music/models.dart' as m;
import 'package:ming_music/windows/music/source.dart';

import '../support/raw_source.dart';

import 'package:ming_music/windows/state.dart';

class _PagedSource extends Source {
  @override
  final info = const m.SourceInfo(id: 'paged', name: 'Paged');

  @override
  final ops = {Op.liked, Op.savedAlbums};

  var failAfterFirstPage = false;

  @override
  Future<m.TrackPage> liked({int offset = 0}) async {
    if (failAfterFirstPage && offset > 0) {
      throw SourceError(SourceErrorKind.failed, 'offline');
    }
    const ids = ['1', '2', '3', '4', '5'];
    final end = (offset + 2).clamp(0, ids.length);
    final page = [
      for (var i = offset; i < end; i++)
        m.Track(id: ids[i], name: 'Song ${ids[i]}', duration: 180000),
    ];
    return m.TrackPage(tracks: page, more: end < ids.length);
  }

  @override
  Future<List<m.Album>> savedAlbums({int offset = 0}) async => const [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LibraryPagePublisher', () {
    test(
      'batches rapid pages after the first and flushes the final result',
      () {
        final published = <List<int>>[];
        var notifications = 0;
        final publisher = LibraryPagePublisher<int>(
          publish: published.add,
          notify: () => notifications++,
        );

        publisher.addAll([1, 2]);
        publisher.addAll([3]);
        publisher.addAll([4]);
        expect(published, [
          [1, 2],
        ]);
        publisher.finish(publish: true);

        expect(published, [
          [1, 2],
          [1, 2, 3, 4],
        ]);
        expect(notifications, 2);
        expect(() => published.last.add(5), throwsA(isA<UnsupportedError>()));
      },
    );

    test('publishes a trailing batch when the throttle timer fires', () async {
      final published = <List<int>>[];
      final publisher = LibraryPagePublisher<int>(
        interval: const Duration(milliseconds: 20),
        publish: published.add,
        notify: () {},
      );

      publisher.addAll([1]);
      publisher.addAll([2]);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(published, [
        [1],
        [1, 2],
      ]);
      publisher.finish(publish: true);
    });

    test('non-progressive publication swaps in only the final result', () {
      final published = <List<int>>[];
      final publisher = LibraryPagePublisher<int>(
        progressive: false,
        publish: published.add,
        notify: () {},
      );

      publisher.addAll([1]);
      publisher.addAll([2]);
      expect(published, isEmpty);
      publisher.finish(publish: true);
      expect(published, [
        [1, 2],
      ]);
    });

    test('finish without publication cancels a pending batch', () {
      final published = <List<int>>[];
      final publisher = LibraryPagePublisher<int>(
        publish: published.add,
        notify: () {},
      );

      publisher.addAll([1]);
      publisher.addAll([2]);
      publisher.finish(publish: false);
      expect(published, [
        [1],
      ]);
    });
  });

  group('AppState library pagination', () {
    late AppState app;

    tearDown(() {
      app.dispose();
    });

    test(
      'flushes all pages in order, batches notifications and clears loading',
      () async {
        app = AppState();
        app.clearQueue();
        app.sources.add(_PagedSource());
        app.setSource('paged');

        final lib = app.library!;
        final lengths = <int>[];
        app.addListener(() {
          if (lengths.isEmpty || lengths.last != lib.tracks.length) {
            lengths.add(lib.tracks.length);
          }
        });
        await pumpEventQueue();

        expect(lib.tracks.map((t) => t.ref!.id), ['1', '2', '3', '4', '5']);
        expect(lib.loading, isEmpty);
        expect(lib.errors, isEmpty);
        expect(lengths, [0, 2, 5]);
      },
    );

    test(
      'a pagination error flushes received pages and clears loading',
      () async {
        app = AppState();
        app.clearQueue();
        final source = _PagedSource()..failAfterFirstPage = true;
        app.sources.add(source);
        app.setSource('paged');

        final lib = app.library!;
        await pumpEventQueue();

        expect(lib.tracks.map((t) => t.ref!.id), ['1', '2']);
        expect(lib.errors.keys, contains('tracks'));
        expect(lib.loading, isEmpty);
      },
    );

    test(
      'raw source library pagination reaches its final page in order',
      () async {
        final liked = pagedLiked();
        final source = RawTestSource(
          id: 'paged-plugin',
          handler: (op, params) async =>
              op == Op.liked ? liked(op, params) : const <Object?>[],
        );
        app = AppState();
        app.clearQueue();
        app.sources.add(source);
        app.setSource('paged-plugin');

        final lib = app.library!;
        for (
          var i = 0;
          i < 1200 && (lib.loading.isNotEmpty || lib.tracks.length < 5);
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }

        expect(lib.tracks.map((t) => t.ref!.id), ['1', '2', '3', '4', '5']);
        expect(lib.tracks.map((t) => t.ref!.source).toSet(), {'paged-plugin'});
        expect(lib.loading, isEmpty);
        expect(lib.errors, isEmpty);
      },
    );

    test('an error after the library becomes stale does not publish trailing pages', () async {
      // 第三页一直挂起，直到被「释放」后抛错：旧库保持显示，尾批不发布。
      var released = false;
      var sawThirdPage = false;
      final source = RawTestSource(
        id: 'stale-error-plugin',
        handler: (op, params) async {
          if (op != Op.liked) return const <Object?>[];
          final offset = (params['offset'] as num?)?.toInt() ?? 0;
          if (offset >= 4) {
            sawThirdPage = true;
            while (!released) {
              await Future<void>.delayed(const Duration(milliseconds: 5));
            }
            throw SourceError(SourceErrorKind.failed, 'offline');
          }
          final end = (offset + 2).clamp(0, 5);
          return {
            'tracks': [for (var i = offset; i < end; i++) trackJson(i + 1)],
            'more': end < 5,
          };
        },
      );
      app = AppState();
      app.clearQueue();
      app.sources.add(source);
      app.setSource('stale-error-plugin');

      final lib = app.library!;
      for (var i = 0; i < 1200 && !sawThirdPage; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(sawThirdPage, isTrue);
      expect(lib.tracks.map((t) => t.ref!.id), ['1', '2']);

      app.reloadLibrary();
      released = true;
      for (var i = 0; i < 1200 && lib.loading.contains('tracks'); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      expect(lib.loading, isNot(contains('tracks')));
      expect(lib.tracks.map((t) => t.ref!.id), ['1', '2']);
    });

    test(
      'cached raw source library stays whole while the refetch is in flight',
      () async {
        final liked = pagedLiked();
        final source = RawTestSource(
          id: 'paged-plugin',
          handler: (op, params) async =>
              op == Op.liked ? liked(op, params) : const <Object?>[],
        );
        app = AppState();
        app.clearQueue();
        app.cache.put('paged-plugin@guest/library/tracks', Policies.mine, [
          {'id': 'cached', 'name': 'Cached song', 'duration': 180000},
        ]);
        app.sources.add(source);
        app.setSource('paged-plugin');

        final lib = app.library!;
        final lengths = <int>[];
        app.addListener(() {
          if (lengths.isEmpty || lengths.last != lib.tracks.length) {
            lengths.add(lib.tracks.length);
          }
        });
        for (
          var i = 0;
          i < 1200 && (lib.loading.isNotEmpty || lib.tracks.length < 5);
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }

        expect(lib.tracks.map((t) => t.ref!.id), ['1', '2', '3', '4', '5']);
        expect(lengths.indexOf(1), greaterThanOrEqualTo(0));
        expect(lengths.indexOf(1), lessThan(lengths.indexOf(5)));
        expect(lengths, isNot(anyElement([2, 3, 4].contains)));
        expect(lib.loading, isEmpty);
        expect(lib.errors, isEmpty);
      },
    );
  });
}
