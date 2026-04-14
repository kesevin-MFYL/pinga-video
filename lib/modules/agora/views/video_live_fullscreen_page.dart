import 'dart:ui';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/color/colors.dart';
import 'package:pinga_video/config/translations.dart';
import 'package:pinga_video/generated/assets.dart';
import 'package:pinga_video/modules/agora/controllers/video_live_controller.dart';
import 'package:pinga_video/utils/constant.dart';
import 'package:pinga_video/utils/fonts.dart';
import 'package:pinga_video/widget/button/common_button.dart';
import 'package:pinga_video/widget/image/common_image_view.dart';
import 'package:pinga_video/widget/page_base.dart';

/// 直播全屏页
class VideoLiveFullscreenPage extends GetView<VideoLiveController> {
  const VideoLiveFullscreenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VideoLiveController>(
      builder: (controller) {
        return PageBase(
          hasAppBar: false,
          resizeToAvoidBottomInset: false,
          backgroundColor: CommonColors.black,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarBrightness: Brightness.light,
            statusBarIconBrightness: GetPlatform.isAndroid ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: CommonColors.black,
            systemNavigationBarIconBrightness: GetPlatform.isAndroid ? Brightness.light : Brightness.dark,
          ),
          child: Stack(
            children: [
              // 视频内容
              _buildbgVideo(),
              // 悬浮视频（本地视频）
              _buildFloatingVideo(),
              // 页面内容
              Scaffold(
                backgroundColor: Colors.transparent,
                body: SafeArea(
                  child: Column(
                    children: [
                      // 顶部栏
                      _buildTopBar(),
                      // 聊天信息区域
                      Expanded(child: Container()),
                      // // 聊天信息区域
                      // _buildChatArea(),
                      // 底部控制栏
                      _buildBottomControls(),
                      // // 右侧浮动控制按钮
                      // _buildRightSideControls(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 视频内容 1、普通用户显示远端视频 2、主播显示本地视频
  _buildbgVideo() {
    if (controller.rtcManager.isAnchor) {
      return Obx(() {
        final showLocalVideo = controller.rtcManager.initRTC.value;
        return showLocalVideo
            ? Positioned.fill(
                child: AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: controller.rtcManager.engine,
                    canvas: const VideoCanvas(uid: 0), // uid 0 代表本地
                  ),
                ),
              )
            : _buildBackground();
      });
    } else {
      // 构建远端视频
      return Obx(() {
        final showRemoteVideo = controller.rtcManager.showRemoteVideo;
        return showRemoteVideo
            ? Positioned.fill(
                child: AgoraVideoView(
                  controller: VideoViewController.remote(
                    rtcEngine: controller.rtcManager.engine,
                    canvas: VideoCanvas(uid: controller.rtcManager.remoteUid.value),
                    connection: RtcConnection(channelId: controller.channelId),
                  ),
                ),
              )
            : _buildBackground();
      });
    }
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

  /// 悬浮视频 1、普通用户显示本地视频 2、主播显示远端视频
  _buildFloatingVideo() {
    return controller.rtcManager.isAnchor
        ? Obx(() {
            final enableRemoteVideo = controller.rtcManager.enableRemoteVideo.value;
            final showRemoteVideo = controller.rtcManager.showRemoteVideo;
            return enableRemoteVideo
                ? Positioned(
                    top: 108.h,
                    right: 16.w,
                    child: Container(
                      width: 96.w,
                      height: 138.h,
                      decoration: BoxDecoration(
                        color: CommonColors.black,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: CommonColors.white.withOpacity(0.5), width: 1.w),
                      ),
                      child: showRemoteVideo
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: AgoraVideoView(
                                controller: VideoViewController.remote(
                                  rtcEngine: controller.rtcManager.engine,
                                  canvas: VideoCanvas(uid: controller.rtcManager.remoteUid.value),
                                  connection: RtcConnection(channelId: controller.channelId),
                                ),
                              ),
                            )
                          : Center(
                              child: Icon(Icons.videocam_off, color: CommonColors.white.withOpacity(0.5), size: 40.w),
                            ),
                    ),
                  )
                : Container();
          })
        : Obx(() {
            final enableLocalVideo = controller.rtcManager.enableLocalVideo.value;
            final initRTC = controller.rtcManager.initRTC.value;
            return enableLocalVideo
                ? Positioned(
                    top: 108.h,
                    right: 16.w,
                    child: Container(
                      width: 96.w,
                      height: 138.h,
                      decoration: BoxDecoration(
                        color: CommonColors.black,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: CommonColors.white.withOpacity(0.5), width: 1.w),
                      ),
                      child: initRTC
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: AgoraVideoView(
                                controller: VideoViewController(
                                  rtcEngine: controller.rtcManager.engine,
                                  canvas: const VideoCanvas(uid: 0), // uid 0 代表本地
                                ),
                              ),
                            )
                          : Center(
                              child: Icon(Icons.videocam_off, color: CommonColors.white.withOpacity(0.5), size: 40.w),
                            ),
                    ),
                  )
                : Container();
          });
  }

  /// 构建顶部栏
  _buildTopBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 左侧：对方用户信息
          Container(
            height: 48.h,
            constraints: BoxConstraints(maxWidth: Get.width / 2),
            decoration: BoxDecoration(
              color: CommonColors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(24.r),
            ),
            padding: EdgeInsets.only(left: 4.w, right: 16.w),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: CommonImageView.avatar(imageUrl: remoteAvatarImageUrl, width: 40.w, height: 40.w),
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CommonText.instance(
                        'Isabella',
                        13.sp,
                        color: CommonColors.white,
                        fontWeight: CommonFontWeight.medium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2.h),
                      CommonText.instance(
                        'Country 22th',
                        12.sp,
                        color: CommonColors.white,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 右侧：更多选项和退出按钮
          Row(
            children: [
              CommonButton(
                minSize: 24.w,
                borderRadius: BorderRadius.zero,
                onPressed: () {
                  ///todo 显示更多选项
                },
                child: Image.asset(Assets.commonIconMore, color: CommonColors.white, width: 24.w, height: 24.w),
              ),
              SizedBox(width: 12.w),
              CommonButton(
                minSize: 24.w,
                borderRadius: BorderRadius.zero,
                onPressed: controller.endCall,
                child: Image.asset(Assets.videoNavLiveBack, width: 24.w, height: 24.w),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建聊天信息区域
  _buildChatArea() {
    return Positioned(
      left: 16.w,
      right: 16.w,
      top: 250.h,
      bottom: 200.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 费用提示条
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: CommonColors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [CommonText.instance('— 💰 15/min', 12.sp, color: CommonColors.white)]),
                CommonButton(
                  minSize: 24.w,
                  borderRadius: BorderRadius.zero,
                  onPressed: () {
                    // 关闭费用提示
                  },
                  child: Icon(Icons.close, color: CommonColors.white, size: 16.w),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          // 聊天消息列表
          Expanded(
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: CommonColors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: ListView.builder(
                controller: controller.chatScrollController,
                itemCount: controller.chatMessages.length,
                itemBuilder: (context, index) {
                  final message = controller.chatMessages[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (message['type'] != 'system')
                          CommonText.instance(
                            message['name'] ?? '',
                            10.sp,
                            color: CommonColors.white.withOpacity(0.8),
                            fontWeight: CommonFontWeight.medium,
                          ),
                        SizedBox(height: 4.h),
                        CommonText.instance(message['content'] ?? '', 12.sp, color: CommonColors.white, height: 1.4),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建底部控制栏
  _buildBottomControls() {
    return SafeArea(
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: Colors.transparent,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            child: Row(
              children: [
                // 聊天输入框
                Expanded(child: _buildTextFieldView()),
                SizedBox(width: 8.w),

                // 最小化按钮
                CommonButton(
                  minSize: 34.w,
                  borderRadius: BorderRadius.circular(20.r),
                  color: CommonColors.black.withOpacity(0.3),
                  onPressed: controller.switchWindow,
                  child: Image.asset(Assets.videoIconMinimize, width: 20.w, height: 20.w),
                ),
                SizedBox(width: 8.w),

                // 麦克风按钮
                CommonButton(
                  minSize: 34.w,
                  borderRadius: BorderRadius.circular(20.r),
                  color: CommonColors.black.withOpacity(0.3),
                  onPressed: controller.rtcManager.onToggleLocalMute,
                  child: Obx(() {
                    final isMuteLocal = controller.rtcManager.isMuteLocal.value;
                    return Image.asset(
                      isMuteLocal ? Assets.videoLocalAudioOff : Assets.videoLocalAudioOn,
                      width: 20.w,
                      height: 20.w,
                    );
                  }),
                ),
                SizedBox(width: 8.w),

                // 摄像头按钮
                CommonButton(
                  minSize: 34.w,
                  borderRadius: BorderRadius.circular(20.r),
                  color: CommonColors.black.withOpacity(0.3),
                  onPressed: controller.rtcManager.onEnableLocalVideo,
                  child: Obx(() {
                    final enableLocalVideo = controller.rtcManager.enableLocalVideo.value;
                    return Image.asset(
                      enableLocalVideo ? Assets.videoVideoOn : Assets.videoVideoOff,
                      width: 20.w,
                      height: 20.w,
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 输入框
  _buildTextFieldView() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(color: CommonColors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(16.r)),
      child: Row(
        children: [
          // 表情按钮
          CommonButton(
            minSize: 18.w,
            borderRadius: BorderRadius.zero,
            onPressed: () {
              ///todo 显示表情选择
            },
            child: Image.asset(Assets.videoIconEmoji, width: 18.w, height: 18.w),
          ),
          SizedBox(width: 8.w),

          // 输入框
          Expanded(
            child: TextField(
              controller: controller.chatController,
              inputFormatters: [LengthLimitingTextInputFormatter(500)],
              textInputAction: TextInputAction.send,
              keyboardType: TextInputType.multiline,
              selectionControls: MaterialTextSelectionControls(),
              maxLines: 4,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              style: CommonTextStyle.instance(14.sp, color: CommonColors.white),
              decoration: InputDecoration(
                contentPadding: EdgeInsets.zero,
                isCollapsed: true,
                border: InputBorder.none,
                hintText: kChatInputHint.tr,
                hintStyle: CommonTextStyle.instance(14.sp, color: CommonColors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建右侧浮动控制按钮
  Widget _buildRightSideControls() {
    return Positioned(
      right: 16.w,
      top: 0,
      bottom: 0,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 美颜/特效按钮
            CommonButton(
              minSize: 48.w,
              borderRadius: BorderRadius.zero,
              onPressed: () {
                // 打开美颜/特效
              },
              child: Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(color: CommonColors.black.withOpacity(0.3), shape: BoxShape.circle),
                child: Icon(Icons.auto_awesome, color: CommonColors.white, size: 24.w),
              ),
            ),
            SizedBox(height: 16.h),
            // 切换摄像头按钮
            CommonButton(
              minSize: 48.w,
              borderRadius: BorderRadius.zero,
              onPressed: () {
                // setState(() {
                //   _isFrontCamera = !_isFrontCamera;
                // });
                // RtcManager.instance.rtcEngine.switchCamera();
              },
              child: Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(color: CommonColors.black.withOpacity(0.3), shape: BoxShape.circle),
                child: Icon(Icons.flip_camera_ios, color: CommonColors.white, size: 24.w),
              ),
            ),
            SizedBox(height: 16.h),
            // 视频设置按钮
            CommonButton(
              minSize: 48.w,
              borderRadius: BorderRadius.zero,
              onPressed: () {
                // 打开视频设置
              },
              child: Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(color: CommonColors.black.withOpacity(0.3), shape: BoxShape.circle),
                child: Icon(Icons.video_settings, color: CommonColors.white, size: 24.w),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
