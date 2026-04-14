import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:pinga_video/base/base_controller.dart';
import 'package:pinga_video/manager/rtc_manager.dart';
import 'package:pinga_video/modules/home/controllers/home_controller.dart';
import 'package:pinga_video/manager/signaling_manager.dart';

class VideoCallController extends BaseController {

  HomeController get homeController => Get.find<HomeController>();

  /// rtc管理类
  final rtcManager = RtcManager();

  /// 加入的视频频道id
  late String channelId;

  @override
  void handArguments(arguments) {
    if (arguments != null && arguments is Map<String, dynamic>) {
      channelId = arguments["channelId"] ?? '';
    }
  }

  @override
  void handRegister() {
    SignalingManager().onCallAccepted = (channelId) {
      SmartDialog.showToast("对方已接听", alignment: Alignment.bottomCenter);
      homeController.minimizeToOverlay(channelId: channelId);
      Get.back();
    };

    SignalingManager().onCallRefused = () {
      SmartDialog.showToast("对方已拒绝", alignment: Alignment.bottomCenter);
      Get.back();
    };
  }

  @override
  void fetchData() async {
    print("----------${rtcManager.initRTC.value}");
    if (channelId.isNotEmpty) {
      await rtcManager.init();
    }
  }

  /// 结束拨号通话
  void endCall() async {
    //todo 信令发送给接收方
    // 释放资源完成后退出
    await rtcManager.dispose().then((_) {
      print("----------${rtcManager.initRTC.value}");
      Get.back();
    });
  }

  @override
  void onClose() {
    super.onClose();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
  }
}