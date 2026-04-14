import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:pinga_video/config/color/colors.dart';
import 'package:pinga_video/config/translations.dart';

/// 相册-查看图片
class PreviewImageView extends StatelessWidget {
  final AssetEntity entity;

  const PreviewImageView({super.key, required this.entity});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          Center(
            child: GestureDetector(
              onTap: () => Get.back(result: true),
              child: Container(
                margin: EdgeInsets.only(right: 16.w),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.w),
                decoration: BoxDecoration(color: CommonColors.level1, borderRadius: BorderRadius.circular(50)),
                child: Text(
                  kSend.tr,
                  style: TextStyle(fontSize: 14.sp, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder(
        future: entity.file,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return ExtendedImage.file(
              snapshot.data!,
              mode: ExtendedImageMode.gesture,
              fit: BoxFit.fitWidth,
              width: double.infinity,
              height: double.infinity,
              scale: 1,
              alignment: Alignment.topCenter,
            );
          } else {
            return Center(child: CupertinoActivityIndicator(color: CommonColors.level1));
          }
        },
      ),
    );
  }
}
