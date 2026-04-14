import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinga_video/config/color/colors.dart';

//变焦组件
class ZoomWidget extends StatelessWidget {
  const ZoomWidget({super.key, required this.onTap, required this.isActive, required this.zoomType});

  final VoidCallback onTap;
  final bool isActive;
  final int zoomType;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36.w,
        width: 36.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          color: isActive ? CommonColors.level1.withAlpha((288 * 0.8).toInt()) : Colors.transparent,
        ),
        alignment: Alignment.center,
        child: Text(
          zoomType == 0 ? "0.5" : "1x",
          style: TextStyle(color: Colors.white, fontSize: 14.sp),
        ),
      ),
    );
  }
}
