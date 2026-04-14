import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinga_video/modules/agora/controllers/video_live_controller.dart';
import 'package:pinga_video/modules/agora/views/video_live_fullscreen_page.dart';
import 'package:pinga_video/modules/agora/views/video_live_window_page.dart';

/// 直播页
class VideoLivePage extends GetView<VideoLiveController> {
  const VideoLivePage({super.key, required this.channelId});

  final String channelId;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VideoLiveController>(
      init: VideoLiveController(channelId: channelId),
      builder: (controller) {
        return !controller.isWindow
            ? VideoLiveFullscreenPage()
            : VideoLiveWindowPage();
      },
    );
  }
}
