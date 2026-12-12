/// 第三十八批测试：编辑歌单资料（名称 / 封面 / 描述）。
///
/// 覆盖可单测的纯逻辑（UI 部分由集成验证，不在本批测试范围）：
///  - imageMime（歌单封面上传 multipart Content-Type 映射表，与
///    NeteaseApi._imageMime 同一实现，经顶层公开入口断言）：jpg/jpeg/
///    png/webp/gif 各自命中、扩展名大小写不敏感、无扩展名与未知扩展名
///    回退 image/jpeg、image_picker 临时文件路径（含 Windows 反斜杠）；
///  - playlistEditHasChanges（编辑抽屉保存流程的变更检测）：名称、描述、
///    封面任一变化即触发保存；全部一致不触发；空名称与原名不同也视为
///    变化（空名拦截由 UI 层负责，本函数只判差异）。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:ming_music/core/api/netease_api.dart';
import 'package:ming_music/features/discover/presentation/playlist_detail_page.dart'
    show playlistEditHasChanges;

void main() {
  group('imageMime（封面上传 Content-Type 映射表）', () {
    test('jpg / jpeg 返回 image/jpeg', () {
      expect(imageMime('cover.jpg'), 'image/jpeg');
      expect(imageMime('cover.jpeg'), 'image/jpeg');
    });

    test('png / webp / gif 各自命中', () {
      expect(imageMime('cover.png'), 'image/png');
      expect(imageMime('cover.webp'), 'image/webp');
      expect(imageMime('cover.gif'), 'image/gif');
    });

    test('扩展名大小写不敏感', () {
      expect(imageMime('COVER.JPG'), 'image/jpeg');
      expect(imageMime('cover.PNG'), 'image/png');
      expect(imageMime('cover.WebP'), 'image/webp');
      expect(imageMime('cover.GIF'), 'image/gif');
    });

    test('无扩展名与未知扩展名回退 image/jpeg', () {
      expect(imageMime('cover'), 'image/jpeg');
      expect(imageMime('cover.bmp'), 'image/jpeg');
      expect(imageMime(''), 'image/jpeg');
    });

    test('多段路径按真实扩展名（末段）判定', () {
      expect(imageMime('cover.jpg.png'), 'image/png');
      expect(imageMime('a/b/c/cover.webp'), 'image/webp');
    });

    test('image_picker 临时文件路径（Android / Windows 两种形态）', () {
      expect(imageMime('/data/user/0/cache/9f2a1.jpg'), 'image/jpeg');
      expect(
        imageMime(r'C:\Users\ming\AppData\Local\Temp\pick.png'),
        'image/png',
      );
    });
  });

  group('playlistEditHasChanges（编辑抽屉变更检测）', () {
    test('名称、描述、封面均未变化时不触发保存', () {
      expect(
        playlistEditHasChanges(
          oldName: '我的歌单',
          newName: '我的歌单',
          oldDesc: '简介',
          newDesc: '简介',
          hasNewCover: false,
        ),
        isFalse,
      );
    });

    test('仅名称变化即触发保存', () {
      expect(
        playlistEditHasChanges(
          oldName: '旧名',
          newName: '新名',
          oldDesc: '',
          newDesc: '',
          hasNewCover: false,
        ),
        isTrue,
      );
    });

    test('仅描述变化即触发保存（新增 / 清空两种方向）', () {
      expect(
        playlistEditHasChanges(
          oldName: '同名',
          newName: '同名',
          oldDesc: '',
          newDesc: '新简介',
          hasNewCover: false,
        ),
        isTrue,
      );
      expect(
        playlistEditHasChanges(
          oldName: '同名',
          newName: '同名',
          oldDesc: '原简介',
          newDesc: '',
          hasNewCover: false,
        ),
        isTrue,
      );
    });

    test('仅封面变化即触发保存（名称描述原样）', () {
      expect(
        playlistEditHasChanges(
          oldName: '同名',
          newName: '同名',
          oldDesc: '同简介',
          newDesc: '同简介',
          hasNewCover: true,
        ),
        isTrue,
      );
    });

    test('名称与描述同时变化', () {
      expect(
        playlistEditHasChanges(
          oldName: '旧名',
          newName: '新名',
          oldDesc: '旧简介',
          newDesc: '新简介',
          hasNewCover: false,
        ),
        isTrue,
      );
    });

    test('空名称与原名不同即视为变化（空名拦截在 UI 层，本函数只判差异）', () {
      expect(
        playlistEditHasChanges(
          oldName: '旧名',
          newName: '',
          oldDesc: '',
          newDesc: '',
          hasNewCover: false,
        ),
        isTrue,
      );
      // 原名本就为空且未改：无变化
      expect(
        playlistEditHasChanges(
          oldName: '',
          newName: '',
          oldDesc: '',
          newDesc: '',
          hasNewCover: false,
        ),
        isFalse,
      );
    });
  });
}
