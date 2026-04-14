import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinga_video/generated/assets.dart';

//拍照组件
class TakingPhotoWidget extends StatelessWidget {
  const TakingPhotoWidget({
    super.key,
    required this.takePhoto,
    required this.switchFlashMode,
    required this.switchCamera,
    required this.isFlashOn,
  });

  final VoidCallback takePhoto;
  final VoidCallback switchFlashMode;
  final VoidCallback switchCamera;
  final bool isFlashOn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: switchFlashMode,
            child: Image.asset(isFlashOn ? Assets.imagesFlashOn : Assets.imagesFlashOff, width: 24.w, height: 24.w),
          ),
          GestureDetector(
            onTap: takePhoto,
            child: Container(
              height: 76.w,
              width: 76.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(70.w),
                border: Border.all(color: Color(0xFF919293), width: 6.w),
              ),
            ),
          ),
          GestureDetector(
            onTap: switchCamera,
            child: Image.asset(Assets.imagesSwitchCameraIcon, width: 24.w, height: 24.w),
          ),
        ],
      ),
    );
  }
}
