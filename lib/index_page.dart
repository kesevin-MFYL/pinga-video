import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinga_video/incoming_call_banner_page.dart';
import 'package:pinga_video/modules/agora/views/match_page.dart';
import 'package:pinga_video/modules/home/controllers/home_controller.dart';
import 'package:pinga_video/routes/app_routes.dart';
import 'package:pinga_video/manager/signaling_manager.dart';
import 'package:pinga_video/utils/permission_util.dart';
import 'package:pinga_video/widget/page_base.dart';

import 'manager/rtc_manager.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({super.key});

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {


  final TextEditingController _remoteUserIdController = TextEditingController(text: 'jiangxiaolong456');
  /// 视频通话channelId
  final TextEditingController _channelController = TextEditingController(text: channelId);

  // 用于管理悬浮窗
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _initSignaling();
  }

  Future<void> _initSignaling() async {
    // 初始化信令
    await SignalingManager().init(appId, localUserId);

    // 全局监听：收到呼叫 -> 跳转到来电页
    SignalingManager().onCallReceived = (callerId, targetUserId, channelId) {
      print("收到信令消息---------${callerId}");
      if (!mounted) return;
      _showIncomingCallBanner(callerId, channelId);
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(
      //     builder: (context) => IncomingCallPage(
      //       channelId: channelId,
      //       callerId: callerId,
      //     ),
      //   ),
      // );
    };
  }

  // 显示顶部来电悬浮窗
  void _showIncomingCallBanner(String callerId, String channelId) {
    if (_overlayEntry != null) return; // 防止重复显示

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: IncomingCallBanner(
          callerId: callerId,
          channelId: channelId,
          onDismiss: _removeOverlay,
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  // 移除悬浮窗
  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return PageBase(
      title: '声网 1对1 视频通话 (RTM 2.x)',
      leadingType: NavLeadingType.none,
      isCenterTitle: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // 我的信息卡片
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_circle, size: 40, color: Colors.blue),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("我的 User ID", style: TextStyle(color: Colors.grey)),
                      Text(localUserId, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            const Text("拨打给谁？", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            TextField(
              controller: _remoteUserIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: '对方 User ID',
                hintText: '例如：1234',
                prefixIcon: Icon(Icons.person_search),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: _channelController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: '房间号 (Channel Name)',
                prefixIcon: Icon(Icons.meeting_room),
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.video_call),
                label: const Text('发起视频呼叫', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _onCallOut,
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.call),
                label: const Text('匹配呼叫', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _onMatchCall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 主动发起呼叫
  Future<void> _onCallOut() async {
    final targetId = _remoteUserIdController.text;
    final channelId = _channelController.text;

    if (targetId.isEmpty || channelId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("请输入完整信息")));
      return;
    }

    /// 1. 申请权限
    final permission = await PermissionUtils.camera();
    if (permission == false) return;

    /// 2. 发送 RTM 信令
    await SignalingManager().call(targetId, channelId);

    /// 3. 跳转视频页 (状态：主叫)
    if (!mounted) return;
    Get.toNamed(Routes.videoCall, arguments: {
      'channelId': channelId,
    });
  }

  // 匹配呼叫
  void _onMatchCall() {
    Get.to(MatchPage());
    // Get.find<HomeController>().minimizeToOverlay(channelId: channelId);
  }
}