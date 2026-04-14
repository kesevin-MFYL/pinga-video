import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/color/colors.dart';
import 'package:pinga_video/modules/agora/controllers/video_live_controller.dart';
import 'package:pinga_video/utils/constant.dart';
import 'package:pinga_video/utils/fonts.dart';
import 'package:pinga_video/widget/button/common_button.dart';
import 'package:pinga_video/widget/image/common_image_view.dart';

/// 直播窗口页
class VideoLiveWindowPage extends StatefulWidget {
  const VideoLiveWindowPage({super.key});

  @override
  State<VideoLiveWindowPage> createState() => _VideoLiveWindowPageState();
}

class _VideoLiveWindowPageState extends State<VideoLiveWindowPage> with SingleTickerProviderStateMixin {
  /// 视频窗口宽度
  static const _videoWindowWidth = 120.0;

  /// 视频窗口高度
  static const _videoWindowHeight = 160.0;

  /// 视频窗口间距
  static const _videoWindowMargin = 10.0;

  double get maxWidth => Get.width - _videoWindowWidth.w - _videoWindowMargin.w;

  double get maxHeight => Get.height - _videoWindowHeight.h - _videoWindowMargin.h;

  /// 悬浮窗位置
  late Offset _floatingPosition;

  /// 是否正在拖拽
  var _isDragging = false;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _floatingPosition = Offset(maxWidth, maxHeight);

    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VideoLiveController>(
      builder: (controller) {
        return Stack(
          children: [
            // 悬浮窗
            Positioned(
              left: _floatingPosition.dx,
              top: _floatingPosition.dy,
              child: GestureDetector(
                onPanStart: (details) {
                  setState(() {
                    _isDragging = true;
                  });
                  _animationController.forward();
                },
                onPanUpdate: (details) {
                  setState(() {
                    final newDx = _floatingPosition.dx + details.delta.dx;
                    final newDy = _floatingPosition.dy + details.delta.dy;

                    // 边界检测，确保悬浮窗不会超出屏幕
                    _floatingPosition = Offset(newDx.clamp(0.0, Get.width - _videoWindowWidth.w), newDy.clamp(0.0, Get.height - _videoWindowHeight.h));
                  });
                },
                onPanEnd: (details) {
                  _animationController.reverse();
                  setState(() {
                    _isDragging = false;
                    // 自动吸附到边缘
                    _snapToEdge();
                  });
                },
                onPanCancel: () {
                  _animationController.reverse();
                  setState(() {
                    _isDragging = false;
                  });
                },
                onTap: controller.switchWindow,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: _videoWindowWidth.w,
                    height: _videoWindowHeight.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: _isDragging ? CommonColors.primaryColor : CommonColors.white.withOpacity(0.7),
                        width: _isDragging ? 2.w : 1.w,
                      ),
                      boxShadow: [
                        BoxShadow(color: CommonColors.black.withOpacity(0.2), blurRadius: 20.r, spreadRadius: 5.r),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: Stack(
                        children: [
                          // 视频内容
                          Obx(() {
                            final showLocalVideo = controller.rtcManager.showLocalVideo;
                            return showLocalVideo
                                ? Positioned.fill(
                                    child: AgoraVideoView(
                                      controller: VideoViewController(
                                        rtcEngine: controller.rtcManager.engine,
                                        canvas: const VideoCanvas(uid: 0),
                                      ),
                                    ),
                                  )
                                : Positioned.fill(
                                    child: Container(
                                      color: CommonColors.primaryColor.withOpacity(0.3),
                                      child: Center(
                                        child: Icon(
                                          Icons.videocam_off,
                                          color: CommonColors.white.withOpacity(0.5),
                                          size: 40.w,
                                        ),
                                      ),
                                    ),
                                  );
                          }),
                          // 用户头像（小尺寸）
                          Positioned(
                            top: 8.h,
                            left: 8.w,
                            child: Container(
                              width: 32.w,
                              height: 32.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: CommonColors.white, width: 1.w),
                              ),
                              child: ClipOval(
                                child: CommonImageView.avatar(
                                  imageUrl: remoteAvatarImageUrl,
                                  width: 32.w,
                                  height: 32.w,
                                ),
                              ),
                            ),
                          ),
                          // 底部信息栏
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [CommonColors.black.withOpacity(0.0), CommonColors.black.withOpacity(0.8)],
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Expanded(
                                    child: CommonText.instance(
                                      'Isabella',
                                      10.sp,
                                      color: CommonColors.white,
                                      fontWeight: CommonFontWeight.medium,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  // 关闭按钮
                                  CommonButton(
                                    minSize: 24.w,
                                    borderRadius: BorderRadius.zero,
                                    onPressed: () {
                                      controller.endCall();
                                    },
                                    child: Container(
                                      width: 24.w,
                                      height: 24.w,
                                      decoration: BoxDecoration(
                                        color: CommonColors.endCallBgColor.withOpacity(0.8),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(Icons.close, color: CommonColors.white, size: 14.w),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // 拖动指示器
                          if (_isDragging)
                            Positioned.fill(
                              child: Container(decoration: BoxDecoration(color: CommonColors.white.withOpacity(0.1))),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 自动吸附到最近的边缘
  void _snapToEdge() {
    final centerX = _floatingPosition.dx + 60.w;
    final screenWidth = Get.width;

    setState(() {
      if (centerX < screenWidth / 2) {
        // 吸附到左边
        _floatingPosition = Offset(_videoWindowMargin, _floatingPosition.dy.clamp(_videoWindowMargin, maxHeight));
      } else {
        // 吸附到右边
        _floatingPosition = Offset(maxWidth, _floatingPosition.dy.clamp(_videoWindowMargin, maxHeight));
      }
    });
  }
}
