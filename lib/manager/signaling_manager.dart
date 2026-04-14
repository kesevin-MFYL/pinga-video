import 'dart:convert';
import 'package:agora_rtm/agora_rtm.dart';
import 'package:pinga_video/agoraVideoCallPage.dart';

import '../main.dart';

typedef OnCallReceived = void Function(String callerId, String targetUserId, String channelId);
typedef OnCallAccepted = void Function(String channelId);
typedef OnCallRefused = void Function();

/// RTM (信令) 和 RTC (音视频) 的 Token 是不通用的！
//jiangxiaolong123
const String rtmToken =
    "007eJxSYGiwNTAqNxJ+OGfyTo+LZeFOlyY33f/y/ESOmESNaJXUswYFhlSjNJPUJHMjc4tkMxNT87SklOTkVFNDi9TkFItEM/OUc11OmQ2BjAwX2n6yMDIwMTAyMDKA+AIMWZmJeekVmYn5Ofl56YZGxoAAAAD//9FUJT4=";

/// jiangxiaolong456
// const String rtmToken =
//     "007eJxSYDhfU7nu/vy0F8vP+YUu+WBwkudkZ0/YDN5mMU/7Oj9GlhMKDKlGaSapSeZG5hbJZiam5mlJKcnJqaaGFqnJKRaJZuYpnN1OmQ2BjAz/CtqYGRmYGBgZGBlAfAGGrMzEvPSKzMT8nPy8dBNTM0AAAAD//+UaJE8=";

class SignalingManager {
  static final SignalingManager _instance = SignalingManager._internal();

  factory SignalingManager() => _instance;

  SignalingManager._internal();

  RtmClient? _rtmClient;

  /// 收到呼叫
  OnCallReceived? onCallReceived;

  /// 呼叫被接受
  OnCallAccepted? onCallAccepted;

  /// 呼叫被拒绝
  OnCallRefused? onCallRefused;

  /// 初始化Rtm
  Future<void> init(String appId, String userId) async {
    try {
      // 1. 配置数据中心 (关键修改)
      // 在中国使用，必须设置为 RtmAreaCode.cn
      // 如果设置为 RtmAreaCode.as (Asia)，则表示"除中国大陆外的亚洲区域"，会导致连接变慢
      final rtmConfig = RtmConfig(
        areaCode: {RtmAreaCode.cn}, // 强制指定中国节点
      );

      /// 创建 RTM 实例
      final (status, client) = await RTM(appId, userId, config: rtmConfig);
      if (status.error) {
        print('RTM 初始化失败: ${status.operation} failed due to ${status.reason}, error code: ${status.errorCode}');
        return;
      }

      _rtmClient = client;

      /// 添加监听器
      _rtmClient!.addListener(
        /// 监听消息事件 (Message Event Handler)
        message: (event) {
          _handleMessage(event);
        },

        /// 监听连接状态 (LinkState Event Handler)
        linkState: (event) {
          print('RTM 连接状态变更: 从 ${event.previousState} 变为 ${event.currentState}');
          print('原因: ${event.reason}, 操作: ${event.operation}');
        },
      );

      /// 登录
      loginRtm(userId);
    } catch (e) {
      print("RTM 初始化错误: $e");
    }
  }

  /// 登录Rtm
  void loginRtm(String userId) async {
    try {
      final (loginStatus, response) = await _rtmClient!.login(rtmToken);
      if (loginStatus.error) {
        print(
          'RTM 登录失败: ${loginStatus.operation} failed due to ${loginStatus.reason}, error code: ${loginStatus.errorCode}',
        );
      } else {
        print('RTM 登录成功，当前用户: $userId');
      }
    } catch (e) {
      print('RTM 登录错误: $e');
    }
  }

  /// 消息处理
  void _handleMessage(MessageEvent event) {
    try {
      if (event.message == null) return;
      final String msgString = utf8.decode(event.message!);
      print("收到消息 from ${event.publisher}: $msgString");

      // 2. 解析 JSON 信令
      final Map<String, dynamic> data = jsonDecode(msgString);
      final String type = data['type'];

      switch (type) {
        case 'call_invitation':
          final String channelId = data['channelId'];
          final String targetUserId = data['targetUserId'];
          final String callerId = event.publisher ?? '';
          onCallReceived?.call(callerId, targetUserId, channelId);
          break;
        case 'call_accept':
          final String channelId = data['channelId'];
          onCallAccepted?.call(channelId);
          break;
        case 'call_reject':
          onCallRefused?.call();
          break;
      }
    } catch (e) {
      print("信令解析失败: $e");
    }
  }

  // ---------------------------------------------------------
  // 信令发送逻辑
  // ---------------------------------------------------------

  /// 发送呼叫邀请
  Future<void> call(String targetUserId, String channelId) async {
    final Map<String, dynamic> jsonMsg = {
      'type': 'call_invitation',
      'channelId': channelId,
      'targetUserId': targetUserId,
    };
    await _sendMessage(targetUserId, jsonMsg);
  }

  /// 接听
  Future<void> acceptCall(String callerId, String channelId) async {
    final Map<String, dynamic> jsonMsg = {'type': 'call_accept', 'channelId': channelId};
    await _sendMessage(callerId, jsonMsg);
  }

  /// 拒绝
  Future<void> rejectCall(String callerId) async {
    final Map<String, dynamic> jsonMsg = {'type': 'call_reject'};
    await _sendMessage(callerId, jsonMsg);
  }

  /// 内部方法：发送点对点消息
  Future<void> _sendMessage(String targetUserId, Map<String, dynamic> content) async {
    if (_rtmClient == null) return;

    final String jsonString = jsonEncode(content);

    try {
      // 2.x publish 方法
      final (status, _) = await _rtmClient!.publish(targetUserId, jsonString, channelType: RtmChannelType.user);

      if (status.error) {
        print("发送消息失败: ${status.reason}");
      }
    } catch (e) {
      print("发送异常: $e");
    }
  }

  // 销毁
  Future<void> destroy() async {
    try {
      await _rtmClient?.logout();
      await _rtmClient?.release();
    } catch (e) {
      print("Destroy error: $e");
    }
  }
}
