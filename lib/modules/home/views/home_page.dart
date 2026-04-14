import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/color/colors.dart';
import 'package:pinga_video/config/translations.dart';
import 'package:pinga_video/generated/assets.dart';
import 'package:pinga_video/modules/agora/controllers/video_live_controller.dart';
import 'package:pinga_video/modules/home/controllers/home_controller.dart';
import 'package:pinga_video/utils/fonts.dart';
import 'package:pinga_video/widget/page_base.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(builder: (controller) {
      return PopScope(
        canPop: controller.overlayEntry == null,
        onPopInvokedWithResult: (bool didPop, dynamic result) {
          if (didPop) {
            return;
          }
          if (Get.isRegistered<VideoLiveController>()) {
            final videoLiveController = Get.find<VideoLiveController>();
            SmartDialog.showToast('还未关闭视频通话');
          }
        },
        child: PageBase(
          hasAppBar: false,
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: controller.currentIndex,
            iconSize: 24.w,
            backgroundColor: CommonColors.white,
            selectedItemColor: CommonColors.black,
            unselectedItemColor: CommonColors.fillColor,
            selectedLabelStyle: TextStyle(fontSize: 12.sp, color: CommonColors.text1),
            unselectedLabelStyle: TextStyle(fontSize: 12.sp, color: CommonColors.text3),
            onTap: (index) {
              controller.tabChanged(index);
            },
            items: [
              tabbarItem(label: kTabHome.tr, assets: Assets.commonHomeOff, selectedAssets: Assets.commonHomeOn),
              tabbarItem(label: kTabVideo.tr, assets: Assets.commonVideoOff, selectedAssets: Assets.commonVideoOn),
              tabbarItem(
                label: kTabChat.tr,
                assets: Assets.commonChatOff,
                selectedAssets: Assets.commonChatOn,
                badgeCount: 0,
              ),
              tabbarItem(label: kTabPersonal.tr, assets: Assets.commonPersonalOff, selectedAssets: Assets.commonPersonalOn),
            ],
          ),
          child: Stack(
            children: controller.tabBarPages.map((e) {
              return Offstage(
                offstage: controller.currentIndex != controller.tabBarPages.indexOf(e),
                child: e,
              );
            }).toList(),
          ),
        ),
      );
    });
  }

  BottomNavigationBarItem tabbarItem({
    required String label,
    required String assets,
    required String selectedAssets,
    int? badgeCount,
  }) {
    return BottomNavigationBarItem(
      label: label,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Image.asset(assets, width: 24.w, height: 24.w,gaplessPlayback: true,),
          if (badgeCount != null && badgeCount > 0)
            Positioned(
              right: -10,
              top: -6,
              child: Container(
                height: 20.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r), color: CommonColors.redDotColor),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                  child: CommonText.instance(
                    badgeCount > 99 ? "99+" : "$badgeCount",
                    12.sp,
                    color: Colors.white,
                    fontWeight: CommonFontWeight.semiBold,
                    height: 1.0,
                  ),
                ),
              ),
            ),
        ],
      ),
      activeIcon: Stack(
        clipBehavior: Clip.none,
        children: [
          Image.asset(selectedAssets, width: 24.w, height: 24.w,gaplessPlayback: true,),
          if (badgeCount != null && badgeCount > 0)
            Positioned(
              right: -10,
              top: -6,
              child: Container(
                height: 20.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r), color: CommonColors.redDotColor),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                  child: CommonText.instance(
                    badgeCount > 99 ? "99+" : "$badgeCount",
                    12.sp,
                    color: Colors.white,
                    fontWeight: CommonFontWeight.semiBold,
                    height: 1.0,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
