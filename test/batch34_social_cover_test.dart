/// 第三十四批测试：私信恢复 + 封面滑动切歌 + 逐字溢出滚动彻底修复。
///
/// 覆盖：
///  - parseMsgField：网易 msg 字段三种形态（纯文本 / JSON 字符串 / 对象）
///    与空值（Zephyr MessageView 同源语义，第二十六批测试恢复）；
///  - ChatMessage.fromJson：我方/对方识别（一起听邀请识别已随功能移除）；
///  - Conversation.fromJson：对方识别（fromUser/toUser 取非己方）；
///  - MessageRepository 发送接口（第三十四批按官方文档补全 song/album/
///    playlist）：入参守卫分支（空消息 / 非法 ID，不发网络请求）；
///  - karaokeOverflowScrollX（擦除边缘锚定）：溢出行擦除边缘全程在窗口
///    内、音频末尾滚满后末字墨迹完整入窗、无溢出行不滚动、边缘未达锚点
///    不提前滚 —— 对应「溢出滚动时逐字动画不完整播放至最后一个字」根治。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ming_music/core/utils/karaoke_scroll.dart';
import 'package:ming_music/core/api/netease_api.dart';
import 'package:ming_music/features/social/data/message_repository.dart';

void main() {
  group('parseMsgField（Zephyr 同款解析，第二十六批测试恢复）', () {
    test('纯文本原样返回', () {
      expect(parseMsgField('最近在听什么歌'), '最近在听什么歌');
    });

    test('JSON 字符串提取 msg 字段（带歌曲/歌单的私信形态）', () {
      expect(parseMsgField('{"msg":"实际文本","type":1}'), '实际文本');
    });

    test('JSON 字符串无 msg 时回退 title/content', () {
      expect(parseMsgField('{"title":"歌单分享"}'), '歌单分享');
      expect(parseMsgField('{"content":"内容"}'), '内容');
    });

    test('对象形态提取', () {
      expect(parseMsgField(<String, Object?>{'msg': '对象消息'}), '对象消息');
    });

    test('非 JSON 的 { 开头文本原样返回', () {
      expect(parseMsgField('{不是json'), '{不是json');
    });

    test('空值返回空串', () {
      expect(parseMsgField(null), '');
      expect(parseMsgField(''), '');
    });
  });

  group('ChatMessage.fromJson', () {
    final Map<String, Object?> fromUser = <String, Object?>{
      'userId': 111,
      'nickname': '对方',
      'avatarUrl': 'http://p.example/a.jpg',
    };

    test('对方消息识别 + 纯文本', () {
      final ChatMessage m = ChatMessage.fromJson(<String, Object?>{
        'id': 7,
        'fromUser': fromUser,
        'toUser': <String, Object?>{'userId': 222},
        'msg': '你好',
        'time': 1793445000000,
      }, 222);
      expect(m.isSelf, isFalse);
      expect(m.fromUserId, 111);
      expect(m.content, '你好');
    });

    test('我方消息识别', () {
      final ChatMessage m = ChatMessage.fromJson(<String, Object?>{
        'id': 8,
        'fromUser': fromUser,
        'msg': '我发的',
        'time': 1793445000001,
      }, 111);
      expect(m.isSelf, isTrue);
    });

    test('msg 为 JSON 字符串时提取实际文本', () {
      final ChatMessage m = ChatMessage.fromJson(<String, Object?>{
        'id': 9,
        'fromUser': fromUser,
        'msg': '{"msg":"分享了一首歌"}',
        'time': 1793445000002,
      }, 222);
      expect(m.content, '分享了一首歌');
    });
  });

  group('Conversation.fromJson', () {
    test('fromUser 是对方（fromUser 非己方时取 fromUser）', () {
      final Conversation c = Conversation.fromJson(<String, Object?>{
        'fromUser': <String, Object?>{
          'userId': 111,
          'nickname': '对方',
          'avatarUrl': 'http://p.example/a.jpg',
        },
        'toUser': <String, Object?>{'userId': 222, 'nickname': '我'},
        'lastMsg': '嗨',
        'lastMsgTime': 1793445000000,
        'newMsgCount': 3,
      }, 222);
      expect(c.userId, 111);
      expect(c.nickname, '对方');
      expect(c.lastMsg, '嗨');
      expect(c.newMsgCount, 3);
    });

    test('fromUser 是自己时取 toUser 为对方', () {
      final Conversation c = Conversation.fromJson(<String, Object?>{
        'fromUser': <String, Object?>{'userId': 222, 'nickname': '我'},
        'toUser': <String, Object?>{'userId': 333, 'nickname': 'TA'},
        'lastMsg': '在吗',
      }, 222);
      expect(c.userId, 333);
      expect(c.nickname, 'TA');
    });

    test('匿名号昵称为空由展示层兜底（解析保留空串）', () {
      final Conversation c = Conversation.fromJson(<String, Object?>{
        'fromUser': <String, Object?>{'userId': 444, 'nickname': null},
        'lastMsg': 'x',
      }, 222);
      expect(c.nickname, '');
      expect(c.userId, 444);
    });
  });

  group('MessageRepository 发送接口（第三十四批官方文档四形态）', () {
    late MessageRepository repo;

    setUp(() async {
      // 守卫分支（空消息/非法 ID）在触网前返回，不会发任何请求
      SharedPreferences.setMockInitialValues(<String, Object>{});
      repo = MessageRepository(
        NeteaseApi(await SharedPreferences.getInstance()),
      );
    });

    test('sendSong：空消息守卫（不发请求）', () async {
      final String? err = await repo.sendSong(111, 351318, '   ');
      expect(err, '消息不能为空');
    });

    test('sendSong：歌曲 ID 非法守卫（不发请求）', () async {
      final String? err = await repo.sendSong(111, 0, '测试');
      expect(err, '分享对象 ID 无效');
    });

    test('sendAlbum：专辑 ID 非法守卫（不发请求）', () async {
      final String? err = await repo.sendAlbum(111, -1, '测试');
      expect(err, '分享对象 ID 无效');
    });

    test('sendPlaylist：歌单 ID 非法守卫（不发请求）', () async {
      final String? err = await repo.sendPlaylist(475625142, 0, 'test');
      expect(err, '歌单 ID 无效');
    });

    test('sendPlaylist：空消息守卫（不发请求）', () async {
      final String? err = await repo.sendPlaylist(475625142, 705123491, '');
      expect(err, '消息不能为空');
    });
  });

  group('karaokeOverflowScrollX（擦除边缘锚定，溢出滚动彻底修复）', () {
    // 长行：整行 900px，可视 320px，溢出 580
    const double vw = 320;
    const double tw = 900;
    const double overflow = tw - vw; // 580

    double windowCovers(double scrollX) => scrollX + vw;

    test('无溢出行不滚动（scrollX 恒 0）', () {
      expect(
        karaokeOverflowScrollX(
          sungEdge: 200,
          textWidth: 300,
          viewportWidth: 320,
          atAudioEnd: false,
        ),
        0,
      );
      expect(
        karaokeOverflowScrollX(
          sungEdge: 999,
          textWidth: 300,
          viewportWidth: 320,
          atAudioEnd: false,
        ),
        0,
      );
    });

    test('擦除边缘全程在可视窗口内（长行中途任意点）', () {
      // 旧算法在此区间窗口恒领先边缘（边缘在窗外），新算法必须全程可见
      for (double edge = 0; edge <= tw; edge += 10) {
        final double scrollX = karaokeOverflowScrollX(
          sungEdge: edge,
          textWidth: tw,
          viewportWidth: vw,
          atAudioEnd: false,
        );
        expect(
          scrollX <= edge,
          isTrue,
          reason: 'edge=$edge：窗口起点 $scrollX 不得越过擦除边缘',
        );
        expect(
          edge <= windowCovers(scrollX),
          isTrue,
          reason:
              'edge=$edge：擦除边缘必须落在窗口 [$scrollX, ${windowCovers(scrollX)}] 内',
        );
      }
    });

    test('未达锚点前不提前滚动（窗口起点保持 0）', () {
      // edge < 42% 视宽（134.4）→ scrollX = 0
      expect(
        karaokeOverflowScrollX(
          sungEdge: 100,
          textWidth: tw,
          viewportWidth: vw,
          atAudioEnd: false,
        ),
        0,
      );
    });

    test('达到锚点后窗口跟随边缘（边缘锁定在 42% 锚点）', () {
      final double anchor = vw * 0.42; // 134.4
      final double edge = 400; // 中段
      final double scrollX = karaokeOverflowScrollX(
        sungEdge: edge,
        textWidth: tw,
        viewportWidth: vw,
        atAudioEnd: false,
      );
      expect(scrollX, closeTo(edge - anchor, 1e-6));
    });

    test('滚动上限 = 溢出 + 8px 余量（不满滚屏幕外空滚）', () {
      final double scrollX = karaokeOverflowScrollX(
        sungEdge: tw,
        textWidth: tw,
        viewportWidth: vw,
        atAudioEnd: false,
      );
      expect(scrollX, overflow + kKaraokeTailRevealPad);
    });

    test('音频末尾兜底：滚满后末字墨迹完整入窗（修复点）', () {
      // textWidth=900（末字墨迹右缘 900），窗口 [588, 908] → 900 在窗内
      final double scrollX = karaokeOverflowScrollX(
        sungEdge: tw,
        textWidth: tw,
        viewportWidth: vw,
        atAudioEnd: true,
      );
      expect(scrollX, overflow + kKaraokeTailRevealPad);
      expect(windowCovers(scrollX) >= tw, isTrue, reason: '满滚动窗口必须覆盖整行末字墨迹右缘');
    });

    test('极长行（3 倍视宽）中途擦除边缘仍可见（旧算法盲区）', () {
      const double longTw = vw * 3; // 960
      for (double edge = 200; edge <= longTw; edge += 40) {
        final double scrollX = karaokeOverflowScrollX(
          sungEdge: edge,
          textWidth: longTw,
          viewportWidth: vw,
          atAudioEnd: false,
        );
        expect(
          scrollX <= edge && edge <= scrollX + vw,
          isTrue,
          reason: 'edge=$edge',
        );
      }
    });
  });
}
