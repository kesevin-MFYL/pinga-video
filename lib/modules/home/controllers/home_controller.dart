import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinga_video/base/base_controller.dart';
import 'package:pinga_video/index_page.dart';
import 'package:pinga_video/modules/agora/views/video_live_page.dart';

class HomeController extends BaseController {

  var currentIndex = 0;

  final tabBarPages = [IndexPage(), Container(), Container(), Container()];

  OverlayEntry? overlayEntry;

  void tabChanged(int index) {
    if (currentIndex != index) {
      currentIndex = index;
      update();
    }
  }

  /// 最小化到悬浮窗（使用 Overlay）
  void minimizeToOverlay({required String channelId}) {
    if (overlayEntry != null) return; // 防止重复创建

    final overlay = Overlay.of(Get.context!);

    // 创建悬浮窗 Overlay
    overlayEntry = OverlayEntry(
      builder: (overlayContext) => VideoLivePage(channelId: channelId),
    );

    // 插入 Overlay
    overlay.insert(overlayEntry!);

    update();
  }

  /// 移除悬浮窗 Overlay
  void removeOverlay() {
    overlayEntry?.remove();
    overlayEntry = null;

    update();
  }
}
