import 'dart:ui';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/color/colors.dart';
import 'package:pinga_video/generated/assets.dart';
import 'package:pinga_video/modules/agora/controllers/video_call_controller.dart';
import 'package:pinga_video/modules/agora/widget/calling_indicator_view.dart';
import 'package:pinga_video/utils/fonts.dart';
import 'package:pinga_video/widget/button/common_button.dart';
import 'package:pinga_video/widget/image/common_image_view.dart';
import 'package:pinga_video/widget/page_base.dart';

import '../../../utils/constant.dart';

/// 视频拨号页
class VideoCallPage extends GetView<VideoCallController> {
  const VideoCallPage({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: [SystemUiOverlay.top] // 只显示顶部状态栏
    );
    return GetBuilder<VideoCallController>(
      init: VideoCallController(),
      builder: (controller) {
        return PageBase(
          isTransparentAppBar: true,
          backIconColor: CommonColors.white,
          backgroundColor: CommonColors.black,
          leadingAction: controller.endCall,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarBrightness: Brightness.light,
            statusBarIconBrightness: GetPlatform.isAndroid ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: CommonColors.black,
            systemNavigationBarIconBrightness: GetPlatform.isAndroid ? Brightness.light : Brightness.dark,
          ),
          child: Stack(
            children: [
              // 本地视频
              _buildLocalVideo(),
              // 用户信息区域
              _buildUserInfo(),
              // 底部控制按钮
              _buildControlButtons(),
            ],
          ),
        );
      },
    );
  }

  _buildLocalVideo() {
    return Obx(() {
      final showLocalVideo = controller.rtcManager.showLocalVideo;
      return showLocalVideo
          ? Stack(
              children: [
                // 本地视频
                Positioned.fill(
                  child: AgoraVideoView(
                    controller: VideoViewController(
                      rtcEngine: controller.rtcManager.engine,
                      canvas: const VideoCanvas(uid: 0), // uid 0 代表本地
                    ),
                  ),
                ),
                // 渐变遮罩
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.38, 0.64, 1.0],
                        colors: [
                          CommonColors.black.withOpacity(0.7),
                          CommonColors.black.withOpacity(0.0),
                          CommonColors.black.withOpacity(0.0),
                          CommonColors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ),
                // 水平渐变遮罩
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [CommonColors.black.withOpacity(0.1), CommonColors.black.withOpacity(0.1)],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : _buildBackground();
    });
  }

  /// 背景渐变样式
  _buildBackground() {
    return Stack(
      children: [
        Positioned.fill(
          child: CommonImageView.normal(
            imageUrl: backgroundImageUrl,
            cacheKey: backgroundImageUrl,
            width: Get.width,
            height: Get.height,
          ),
        ),
        Positioned.fill(
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: CommonColors.black.withOpacity(0.6)),
            ),
          ),
        ),
        Obx(() {
          final initRTC = controller.rtcManager.initRTC.value;
          return initRTC
              ? Container()
              : const Center(child: CircularProgressIndicator(color: CommonColors.primaryColor));
        }),
      ],
    );
  }

  /// 用户信息区域
  _buildUserInfo() {
    return Positioned(
      top: 109.h,
      left: 0,
      right: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: CommonColors.white, width: 1.w),
            ),
            child: ClipOval(
              child: CommonImageView.avatar(imageUrl: remoteAvatarImageUrl, width: 80.w, height: 80.w),
            ),
          ),
          SizedBox(height: 8.h),
          CommonText.instance(
            'Isabella',
            18.sp,
            color: CommonColors.white,
            fontWeight: CommonFontWeight.medium,
            height: 1.4,
          ),
          SizedBox(height: 4.h),
          CommonText.instance(
            'This call will be answered soon~',
            12.sp,
            color: CommonColors.white.withOpacity(0.8),
            height: 1.4,
          ),
          SizedBox(height: 16.h),

          CallingIndicatorView(),
        ],
      ),
    );
  }

  /// 底部控制按钮
  _buildControlButtons() {
    return Positioned(
      bottom: 48.h,
      left: 0,
      right: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() {
                final enableLocalVideo = controller.rtcManager.enableLocalVideo.value;
                return _buildControlButton(
                  assetName: enableLocalVideo ? Assets.videoVideoOn : Assets.videoVideoOff,
                  onPressed: controller.rtcManager.onEnableLocalVideo,
                );
              }),
              SizedBox(width: 64.w),
              Obx(() {
                final isMuteLocal = controller.rtcManager.isMuteLocal.value;
                return _buildControlButton(
                  assetName: isMuteLocal ? Assets.videoLocalAudioOff : Assets.videoLocalAudioOn,
                  onPressed: controller.rtcManager.onToggleLocalMute,
                );
              }),
              SizedBox(width: 64.w),
              Obx(() {
                final isMuteRemote = controller.rtcManager.isMuteRemote.value;
                return _buildControlButton(
                  assetName: !isMuteRemote ? Assets.videoRemoteAudioOn : Assets.videoRemoteAudioOff,
                  onPressed: controller.rtcManager.onToggleRemoteMute,
                );
              }),
            ],
          ),
          SizedBox(height: 24.h),
          _buildControlButton(
            assetName: Assets.videoEndCall,
            bgColor: CommonColors.endCallBgColor,
            onPressed: controller.endCall,
          ),
        ],
      ),
    );
  }

  /// 控制按钮
  _buildControlButton({required String assetName, required VoidCallback onPressed, Color? bgColor}) {
    bgColor ??= CommonColors.white;
    return CommonButton(
      minSize: 56.w,
      borderRadius: BorderRadius.zero,
      onPressed: onPressed,
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: BoxDecoration(
          color: bgColor.withOpacity(0.24),
          border: Border.all(color: bgColor.withOpacity(0.5), width: 0.5),
          borderRadius: BorderRadius.circular(28.r),
        ),
        child: Center(
          child: Image.asset(assetName, width: 28.w, height: 28.w),
        ),
      ),
    );
  }
}
