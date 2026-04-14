import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

//简单按钮
class SimpleButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String text;
  final bool showBorder;

  const SimpleButton({super.key, this.onTap, required this.text, this.showBorder = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48.w,
        decoration: BoxDecoration(
          color: showBorder ? Colors.white.withAlpha((255 * 0.16).toInt()) : Colors.white,
          borderRadius: BorderRadius.circular(60),
          border: showBorder ? Border.all(color: Colors.white.withAlpha((255 * 0.8).toInt()), width: 0.5.h) : null,
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: showBorder ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}
