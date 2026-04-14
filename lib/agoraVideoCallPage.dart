import 'dart:io';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:pinga_video/manager/signaling_manager.dart';

const banubaExtprovider = 'Banuba';
const banubaExtension = 'BanubaFilter';
const loadEffect = 'load_effect';
const setToken = 'set_banuba_license_token';
const banubaClientToken = "Qk5CIGMWv4rWCEa/ysFpQ/+2Zd+QAFOKHFFKW18u4nNDAEbyoRwWhMRXn+da8qNdrNoMYqf3DqpcxdLfNZKFcS3jATbj6QbA4v2Vs8RPh+WdxyuzYXfmBIcH0Ly7GCakv0iH4xlZaxz0YBNuhTK9IWaPzMPPtA6LzJbLAjLaB3PuYSDbFyNBf1wNn/zQ/mBfnY9pU07BK3kGKM/K1LhRJZXK36iuR1AKIS9atOKiS6ZCd5eaLmLvH/v1ThMQtk9FxRkUDQk3gbfI8eKdMMRtezRmu4hSFLweY3noMFWCbW0MchAxM8wfZgYZbmzMIHMmPXXz+B3wE0wihGwKkPHCMQagBmFpFJMpAObRFQoWHFmi0DbxWywldcWc84DXs2FbVFavd2N4lNftwknstX0J/PbupQNNrKuUW5+n9ghMon7hI6H+DKyhSKYuSAe9UvMkWChZFRTRQCg/hkHQFBODugjD0AcmrltOleXobrp0yUv7uMbPY2j/z/Yc5JV/ALWCNtH2wvJvi7A3vJ/Dtwjhv6xijWBeh1IAEpqINEHAl8qv8ivc5CmIZ6cNXXbu2o5/SAFhiSF8xeVKU6xtlPeJobK8EKBDQbgLsTrJIOY6VDietAk9c4A/8DWJR4AE0CxTUOsYHQ1iXvmN9fjX2QeoWq7rIw==";

const String appId = "e2f4eb7278c6457fbdcce518ecd8a67d";
const String channelId = 'test_channel_1v1';
///临时令牌 用于视频通话 生成临时令牌时的channelName需和channelId保持一致
const String rtcToken = "007eJxTYND9NjVV7sbjq3eeMSVsfz1ZXjpJ88sV7V+Vwj4+K5ie1WxUYEg1SjNJTTI3MrdINjMxNU9LSklOTjU1tEhNTrFINDNPabHWzGwIZGR4/eYoIyMDBIL4AgwlqcUl8ckZiXl5qTnxhmWGDAwAnp4mYQ==";

/// 视频通话页
class AgoraVideoCallPage extends StatefulWidget {
  const AgoraVideoCallPage({super.key, required this.channelId, required this.isCaller});

  /// 加入的视频频道id
  final String channelId;

  /// 是否是主叫
  final bool isCaller;

  @override
  State<AgoraVideoCallPage> createState() => _AgoraVideoCallPageState();
}

class _AgoraVideoCallPageState extends State<AgoraVideoCallPage> {
  int? _remoteUid;
  bool _localUserJoined = false;
  bool _isAccepted = false; /// 对方是否已接听 (用于主叫方 UI 变化)
  bool _isMuted = false; /// 是否静音
  late RtcEngine _engine;

  @override
  void initState() {
    super.initState();
    /// 如果我是被叫，说明已经接听了，直接设为 true
    _isAccepted = !widget.isCaller;

    _initRTC();
    _setupSignalingListener();
  }

  /// 初始化RTC视频通话
  Future<void> _initRTC() async {
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: appId,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));

    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          setState(() => _localUserJoined = true);
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          setState(() => _remoteUid = remoteUid);
        },
        onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
          setState(() => _remoteUid = null);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("对方已挂断")));
          Navigator.pop(context);
        },
      ),
    );

    /// 初始化美颜
    await intiBanuba();

    /// 开启视频模块
    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _engine.enableVideo();
    await _engine.startPreview();

    await loadBanubaEffect('Glasses');

    /// 加入频道
    await _engine.joinChannel(
      token: rtcToken,
      channelId: widget.channelId,
      uid: 0, /// 0 表示由声网服务器自动分配 UID
      options: const ChannelMediaOptions(),
    );
  }

  /// 初始化美颜
  Future<void> intiBanuba() async {
    await enableExtension();
    await _engine.setExtensionProperty(
        provider: banubaExtprovider,
        extension: banubaExtension,
        key: setToken,
        value: banubaClientToken);
  }

  /// 开启美颜
  Future<void> enableExtension() async {
    if (Platform.isAndroid) {
      _engine.loadExtensionProvider(path: "banuba");
      _engine.loadExtensionProvider(path: "banuba-plugin");
    }

    await _engine.enableExtension(
        provider: banubaExtprovider,
        extension: banubaExtension,
        type: MediaSourceType.unknownMediaSource,
        enable: true);
  }

  Future<void> loadBanubaEffect(String name) async {
    await _engine.setExtensionProperty(
        provider: banubaExtprovider,
        extension: banubaExtension,
        key: loadEffect,
        value: 'effects/' + name);
  }

  /// 监听信令
  void _setupSignalingListener() {
    // 仅主叫方需要监听：对方接听
    if (widget.isCaller) {
      SignalingManager().onCallAccepted = (channelId) {
        setState(() { _isAccepted = true; });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("对方已接听")));
      };

      SignalingManager().onCallRefused = () {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("对方已拒绝")));
        Navigator.pop(context);
      };
    }
  }

  @override
  void dispose() {
    _dispose();
    super.dispose();
  }

  Future<void> _dispose() async {
    await _engine.leaveChannel();
    await _engine.release();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          /// 远端视频
          Center(
            child: _remoteVideo(),
          ),

          /// 本地视频 (小窗，右上角)
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 50, right: 20),
              child: Container(
                width: 120,
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: _localVideo(),
                ),
              ),
            ),
          ),

          /// 底部控制栏
          Align(
            alignment: Alignment.bottomCenter,
            child: _toolbar(),
          ),
        ],
      ),
    );
  }

  /// 远端视频
  _remoteVideo() {
    /// 如果远端视频已有流，直接显示
    if (_remoteUid != null) {
      return AgoraVideoView(
        controller: VideoViewController.remote(
            rtcEngine: _engine,
            canvas: VideoCanvas(uid: _remoteUid),
            connection: RtcConnection(channelId: widget.channelId),
        ),
      );
    } else {
      /// 还没人来，显示状态
      return Center(
        child: Text(
          !_isAccepted && widget.isCaller ? '正在呼叫对方...' : '连接中，请稍候...',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      );
    }
  }

  /// 本地视频
  _localVideo() {
    if (_localUserJoined) {
      return AgoraVideoView(
        controller: VideoViewController(
          rtcEngine: _engine,
          canvas: const VideoCanvas(uid: 0), /// uid 0 代表本地
        ),
      );
    } else {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
  }

  /// 底部工具栏 (静音、挂断、切换摄像头)
  Widget _toolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          // 静音按钮
          RawMaterialButton(
            onPressed: _onToggleMute,
            shape: const CircleBorder(),
            elevation: 2.0,
            fillColor: _isMuted ? Colors.white : Colors.blueAccent,
            padding: const EdgeInsets.all(12.0),
            child: Icon(
              _isMuted ? Icons.mic_off : Icons.mic,
              color: _isMuted ? Colors.blueAccent : Colors.white,
              size: 25.0,
            ),
          ),
          const SizedBox(width: 20),

          // 挂断按钮
          RawMaterialButton(
            onPressed: () => Navigator.pop(context),
            shape: const CircleBorder(),
            elevation: 2.0,
            fillColor: Colors.redAccent,
            padding: const EdgeInsets.all(15.0),
            child: const Icon(
              Icons.call_end,
              color: Colors.white,
              size: 35.0,
            ),
          ),
          const SizedBox(width: 20),

          // 切换摄像头按钮
          RawMaterialButton(
            onPressed: _onSwitchCamera,
            shape: const CircleBorder(),
            elevation: 2.0,
            fillColor: Colors.white,
            padding: const EdgeInsets.all(12.0),
            child: const Icon(
              Icons.switch_camera,
              color: Colors.blueAccent,
              size: 25.0,
            ),
          )
        ],
      ),
    );
  }

  /// 切换静音状态
  void _onToggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _engine.muteLocalAudioStream(_isMuted);
  }

  /// 切换前后摄像头
  void _onSwitchCamera() {
    _engine.switchCamera();
  }
}