import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:pinga_video/base/base_controller.dart';
import 'package:pinga_video/manager/rtc_manager.dart';
import 'package:pinga_video/modules/home/controllers/home_controller.dart';

class VideoLiveController extends BaseController {
  VideoLiveController({required this.channelId});

  /// 加入的视频频道id
  String channelId;

  HomeController get homeController => Get.find<HomeController>();

  /// rtc管理类
  final rtcManager = RtcManager();

  final TextEditingController chatController = TextEditingController();
  final ScrollController chatScrollController = ScrollController();

  /// 是否处于窗口模式
  var isWindow = false;

  // 模拟聊天消息
  final List<Map<String, String>> chatMessages = [
    {
      'type': 'system',
      'content':
          'Enjoy your video chat! Keep it friendly, Avoid harassment, discrimination, or uncomfortable topics. Protect your privacy—don\'t share personal info. Spot something off? Hit \'Report\' right away; we\'ll take care of it fast.',
    },
    {
      'type': 'remote',
      'name': 'Isabella',
      'content':
          'hello,If you encounter inappropriate behavior, immediately click the \'Report\' button—we\'ll handle it quickly.',
    },
    {'type': 'local', 'name': 'Ethan(Me)', 'content': 'hello If you encounter'},
  ];

  @override
  void handRegister() {
    rtcManager.onUserOffline = (connection, remoteUid, reason) async {
      ScaffoldMessenger.of(Get.context!).showSnackBar(const SnackBar(content: Text("对方已挂断")));
      await rtcManager.dispose().then((_) {
        //todo 跳转页面显示通话时长
        homeController.removeOverlay();
      });
    };
  }

  @override
  void fetchData() async {
    if (channelId.isNotEmpty) {
      SmartDialog.showToast("channelId不为空----${channelId}");
      if (!rtcManager.initRTC.value) {
        await rtcManager.init();
      }

      if (!rtcManager.isJoined.value) {
        await rtcManager.joinChannel(channelId: channelId);
      }
    }
  }

  /// 切换窗口模式
  void switchWindow() {
    isWindow = !isWindow;
    SystemChrome.setEnabledSystemUIMode(
      isWindow ? SystemUiMode.edgeToEdge : SystemUiMode.manual,
      overlays: isWindow ? SystemUiOverlay.values : [SystemUiOverlay.top],
    );

    if (isWindow) {
      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: GetPlatform.isAndroid ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: GetPlatform.isAndroid ? Brightness.dark : Brightness.light,
        ),
      );
    }

    update();
  }

  /// 结束拨号通话
  void endCall() async {
    await rtcManager.dispose().then((_) {
      //todo 跳转页面显示通话时长
      homeController.removeOverlay();
    });
  }

  @override
  void onClose() {
    super.onClose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge, overlays: SystemUiOverlay.values);

    chatController.dispose();
    chatScrollController.dispose();
  }
}
