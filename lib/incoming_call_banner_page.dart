// ==================== 2. 来电悬浮窗 (Banner) ====================
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pinga_video/agoraVideoCallPage.dart';
import 'package:pinga_video/modules/home/controllers/home_controller.dart';
import 'package:pinga_video/manager/signaling_manager.dart';
import 'package:pinga_video/utils/permission_util.dart';
import 'package:pinga_video/modules/agora/views/video_live_page.dart';

class IncomingCallBanner extends StatefulWidget {
  final String callerId;
  final String channelId;
  final VoidCallback onDismiss; // 用于关闭自己的回调

  const IncomingCallBanner({
    super.key,
    required this.callerId,
    required this.channelId,
    required this.onDismiss,
  });

  @override
  State<IncomingCallBanner> createState() => _IncomingCallBannerState();
}

class _IncomingCallBannerState extends State<IncomingCallBanner> with SingleTickerProviderStateMixin {
  // final AudioPlayer _audioPlayer = AudioPlayer();
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  HomeController get homeController => Get.find<HomeController>();

  @override
  void initState() {
    super.initState();
    // 1. 初始化动画 (从上往下 -1.0 到 0.0)
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward(); // 开始动画

    // 2. 播放铃声
    _playRingtone();
  }

  @override
  void dispose() {
    _stopRingtone();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _playRingtone() async {
    // try {
    //   await _audioPlayer.setSourceUrl('https://www.soundjay.com/phone/telephone-ring-03a.mp3');
    //   await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    //   await _audioPlayer.resume();
    // } catch (e) { debugPrint("铃声错误: $e"); }
  }

  Future<void> _stopRingtone() async {
    // await _audioPlayer.stop();
  }

  void _onAccept() async {
    widget.onDismiss(); // 关闭悬浮窗

    await _stopRingtone();

    /// 回复信令：接受
    await SignalingManager().acceptCall(widget.callerId, widget.channelId);

    /// 1. 申请权限
    final permission = await PermissionUtils.camera();
    if (permission == false) return;

    Future.delayed(Duration(milliseconds: 500)).then((_){
      homeController.minimizeToOverlay(channelId: channelId);
    });
  }

  void _onDecline() async {
    // 动画收回
    await _controller.reverse();
    widget.onDismiss();

    await _stopRingtone();
    // 回复信令：拒绝
    await SignalingManager().rejectCall(widget.callerId);
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      child: SafeArea(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white, // 或者 Colors.grey[900] 黑色主题
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              children: [
                // 头像
                Container(
                  width: 50, height: 50,
                  decoration: const BoxDecoration(
                    color: Colors.blueAccent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 15),
                // 文字信息
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.callerId,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const Text(
                        "邀请你进行视频通话...",
                        style: TextStyle(fontSize: 14, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                // 拒绝按钮
                GestureDetector(
                  onTap: _onDecline,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: const Icon(Icons.call_end, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 15),
                // 接听按钮
                GestureDetector(
                  onTap: _onAccept,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                    child: const Icon(Icons.videocam, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}