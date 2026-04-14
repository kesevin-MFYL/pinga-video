import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/translations.dart';
import 'package:pinga_video/generated/assets.dart';
import 'package:pinga_video/utils/fonts.dart';
import 'package:pinga_video/widget/button/common_button.dart';
import '../config/color/colors.dart';

extension CommonDialog on GetInterface {
  Future<T?> settingDialog<T>({
    required String title,
    required String content,
    required String btnTitle,
    required VoidCallback action,
    bool isClosable = true,
  }) {
    return Get.generalDialog(
      barrierDismissible: isClosable,
      barrierLabel: MaterialLocalizations.of(
        key.currentContext!,
      ).modalBarrierDismissLabel,
      barrierColor: Colors.black.withOpacity(0.4),
      pageBuilder: (context, animation, secondaryAnimation) => ScaleTransition(
        scale: animation,
        child: Center(
          child: Container(
            width: Get.width * 0.8,
            padding: const EdgeInsets.only(
              left: 20,
              top: 15,
              right: 20,
              bottom: 20,
            ),
            decoration: BoxDecoration(
              color: CommonColors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isClosable)
                  CommonButton(
                    padding: EdgeInsets.zero,
                    minSize: 24,
                    onPressed: Get.back,
                    child: Icon(Icons.close, size: 24),
                  ),
                CommonText.instance(
                  title,
                  14,
                  fontWeight: CommonFontWeight.medium,
                ),
                const SizedBox(height: 14),
                Container(
                  constraints: const BoxConstraints(
                    maxHeight: 180.0, // 设置最大高度为200像素
                  ),
                  child: SingleChildScrollView(
                    child: CommonText.instance(
                      content,
                      12,
                      color: CommonColors.level3,
                    ),
                  ),
                ),
                const SizedBox(height: 33),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CommonButton(
                      borderRadius: BorderRadius.zero,
                      padding: EdgeInsets.zero,
                      minSize: 24,
                      onPressed: () {
                        if (isClosable) {
                          Get.back();
                        }
                        action();
                      },
                      child: CommonText.instance(
                        btnTitle,
                        14,
                        color: CommonColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<T?> normalDialog<T>({
    required String content,
    required String confirmText,
    required VoidCallback confirmAction,
    TextAlign contentAlign = TextAlign.center,
    String? title,
    String? cancelText,
    VoidCallback? cancelAction,
    bool isClosable = true,
  }) {
    return Get.generalDialog(
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(
        key.currentContext!,
      ).modalBarrierDismissLabel,
      barrierColor: Colors.black.withOpacity(0.4),
      pageBuilder: (context, animation, secondaryAnimation) => ScaleTransition(
        scale: animation,
        child: Center(
          child: Container(
            width: Get.width * 0.82,
            decoration: BoxDecoration(
              color: CommonColors.white,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Stack(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (title != null && title.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: CommonText.instance(
                            title,
                            18.sp,
                            fontWeight: CommonFontWeight.semiBold,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: CommonText.instance(
                          content,
                          16.sp,
                          color: CommonColors.level3,
                          textAlign: contentAlign,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 24.h),
                        child: CommonButton(
                          minSize: 40.h,
                          borderRadius: BorderRadius.circular(20.r),
                          color: CommonColors.level1,
                          onPressed: () {
                            Get.back();
                            confirmAction();
                          },
                          child: CommonText.instance(
                            confirmText,
                            16.sp,
                            fontWeight: CommonFontWeight.medium,
                            color: CommonColors.white,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 12.h),
                        child: CommonButton(
                          minSize: 0,
                          borderRadius: BorderRadius.circular(20.r),
                          onPressed: () {
                            Get.back();
                            if (cancelAction != null) {
                              cancelAction();
                            }
                          },
                          child: Container(
                            height: 40.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(color: CommonColors.level1, width: 1.w),
                            ),
                            child: CommonText.instance(
                              cancelText ?? kCancel.tr,
                              16.sp,
                              fontWeight: CommonFontWeight.medium,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isClosable)
                  Positioned(
                    left: 16.w,
                    top: 16.h,
                    child: CommonButton(
                      padding: EdgeInsets.zero,
                      minSize: 0,
                      onPressed: Get.back,
                      child: Image.asset(Assets.commonIconNavClose, width: 24.w, height: 24.w),
                    ),
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
