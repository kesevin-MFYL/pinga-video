import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/log/logger.dart';

typedef OnJoinChannelSuccess = void Function(RtcConnection connection, int elapsed);
typedef OnUserJoined = void Function(RtcConnection connection, int remoteUid, int elapsed);
typedef OnUserOffline = void Function(RtcConnection connection, int remoteUid, UserOfflineReasonType reason);

const String localUserId = 'jiangxiaolong123';

const String appId = "e2f4eb7278c6457fbdcce518ecd8a67d";
const String channelId = 'test_channel_1v1';

///临时令牌 用于视频通话 生成临时令牌时的channelName需和channelId保持一致
const String rtcToken =
    "007eJxTYPj0aKZ9vU1g50djxuXJDhxftwV+Y6jXlI/dJ3hdTtdWfIICQ6pRmklqkrmRuUWymYmpeVpSSnJyqqmhRWpyikWimXnKzR6nzIZARgZRqyBmRgYIBPEFGEpSi0vikzMS8/JSc+INywwZGABkYyIT";

/// 视频通话管理器
class RtcManager {
  static final RtcManager _instance = RtcManager._();

  factory RtcManager() => _instance;

  RtcManager._();

  /// 视频通话引擎
  RtcEngine? rtcEngine;

  RtcEngine get engine => rtcEngine!;

  /// RTC事件
  RtcEngineEventHandler? eventHandler;

  /// 是否初始化RTC
  var initRTC = false.obs;

  /// 远端用户ID
  var remoteUid = Rx<int?>(null);

  /// 是否在频道中
  var isJoined = false.obs;

  /// 是否显示本地视频
  var enableLocalVideo = true.obs;

  /// 是否显示远程视频
  var enableRemoteVideo = true.obs;

  /// 本地是否静音
  var isMuteLocal = false.obs;

  /// 远端是否静音
  var isMuteRemote = false.obs;

  /// 是否前置摄像头
  var isFrontCamera = true.obs;

  bool get isAnchor => localUserId == 'jiangxiaolong456';

  /// 是否显示本地视频
  bool get showLocalVideo => initRTC.value && enableLocalVideo.value;

  /// 是否显示远程视频
  bool get showRemoteVideo => initRTC.value && remoteUid.value != null;

  /// 收到呼叫
  OnJoinChannelSuccess? onJoinChannelSuccess;

  /// 呼叫被接受
  OnUserJoined? onUserJoined;

  /// 呼叫被拒绝
  OnUserOffline? onUserOffline;

  /// 初始化Rtm
  Future<bool> init() async {
    try {
      rtcEngine = createAgoraRtcEngine();
      await engine.initialize(
        const RtcEngineContext(appId: appId, channelProfile: ChannelProfileType.channelProfileCommunication),
      );

      eventHandler = RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          isJoined.value = true;
          onJoinChannelSuccess?.call(connection, elapsed);
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          this.remoteUid.value = remoteUid;
          onUserJoined?.call(connection, remoteUid, elapsed);
        },
        onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
          this.remoteUid.value = null;
          onUserOffline?.call(connection, remoteUid, reason);
        },
        // 本地视频状态改变回调（加入频道后才会触发）
        onLocalVideoStateChanged: (VideoSourceType source, LocalVideoStreamState state, LocalVideoStreamReason reason) {
          if (state == LocalVideoStreamState.localVideoStreamStateStopped) {
            print("-------------本地视频流已停止");
          } else if (state == LocalVideoStreamState.localVideoStreamStateCapturing) {
            print("-------------本地视频正在采集");
          }
        },
        onRemoteVideoStateChanged: (RtcConnection connection, int remoteUid, RemoteVideoState state, RemoteVideoStateReason reason, int elapsed) {
          if (state == RemoteVideoState.remoteVideoStateStopped) {
            print("-------------用户 $remoteUid 关闭了摄像头");
            enableRemoteVideo.value = false;
          } else if (state == RemoteVideoState.remoteVideoStateDecoding) {
            print("-------------用户 $remoteUid 开启了摄像头并已成功解码渲染");
            enableRemoteVideo.value = true;
          }
        },
        onUserEnableVideo: (RtcConnection connection, int remoteUid, bool muted) {
          // mute true 代表停止视频 false 代表开启视频
          enableRemoteVideo.value = !muted;
        },
      );

      engine.registerEventHandler(eventHandler!);

      /// 开启视频模块
      await engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
      await engine.enableVideo();
      await engine.startPreview();

      initRTC.value = true;

      return true;
    } catch (e) {
      CommonDebugPrint('RTC init error: $e');
    }
    initRTC.value = false;
    return false;
  }

  /// 加入频道
  Future<void> joinChannel({required String channelId}) async {
    /// 加入频道, uid 0 表示由声网服务器自动分配 UID
    await engine.joinChannel(token: rtcToken, channelId: channelId, uid: 0, options: const ChannelMediaOptions());
  }

  /// 启用本地视频
  void onEnableLocalVideo() {
    enableLocalVideo.value = !enableLocalVideo.value;
    engine.enableLocalVideo(enableLocalVideo.value);
  }

  /// 切换本地音频
  void onToggleLocalMute() {
    isMuteLocal.value = !isMuteLocal.value;
    engine.muteLocalAudioStream(isMuteLocal.value);
  }

  /// 切换远程音频
  void onToggleRemoteMute() {
    isMuteRemote.value = !isMuteRemote.value;
    engine.muteAllRemoteAudioStreams(isMuteRemote.value);
  }

  /// 销毁
  Future<void> dispose() async {
    try {
      enableLocalVideo.value = true;
      isMuteLocal.value = false;
      isMuteRemote.value = false;
      enableRemoteVideo.value = true;

      if (eventHandler != null) {
        engine.unregisterEventHandler(eventHandler!);
      }

      if (isJoined.value) {
        await engine.leaveChannel();
        isJoined.value = false;
        remoteUid.value = null;
      }

      await engine.release();
      initRTC.value = false;
      rtcEngine = null;
    } catch (e) {
      CommonDebugPrint('RTC Destroy error: $e');
    }
  }
}
