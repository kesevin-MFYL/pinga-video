import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/translations.dart';
import 'simple_button.dart';

//拍照完成组件
class TakePhotoDoneWidget extends StatelessWidget {
  final VoidCallback reTake;
  final VoidCallback send;

  const TakePhotoDoneWidget({super.key, required this.reTake, required this.send});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12.w,
      children: [
        Expanded(
          child: SimpleButton(onTap: reTake, text: kRetake.tr, showBorder: true),
        ),
        Expanded(
          child: SimpleButton(onTap: send, text: kSend.tr),
        ),
      ],
    );
  }
}
