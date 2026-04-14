import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinga_video/modules/agora/views/video_call_page.dart';
import 'package:pinga_video/modules/common/views/crop_image_view.dart';
import 'package:pinga_video/modules/common/views/preview_image_view.dart';
import 'package:pinga_video/modules/common/views/take_photo_view.dart';
import 'package:pinga_video/modules/home/views/home_page.dart';
import 'package:pinga_video/routes/app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = [
    ...HomePages.routes,
    ...CommonPages.routes,
    ...VideoPages.routes,
  ];
}

/// 首页相关页面
class HomePages {
  HomePages._();

  /// 路由管理
  static final routes = [
    /// home
    GetPage(
      name: Routes.home,
      page: () => HomePage(),
    ),
  ];
}

/// 视频相关页面
class VideoPages {
  VideoPages._();

  static final routes = [
    GetPage(
      name: Routes.videoCall,
      page: () => VideoCallPage(),
    ),
  ];
}

/// 通用页面
class CommonPages {
  CommonPages._();

  static final routes = [
    GetPage(
      name: Routes.previewImage,
      page: () => PreviewImageView(entity: Get.arguments),
    ),
    GetPage(
      name: Routes.cropImage,
      page: () => CropImageView(xFile: Get.arguments),
    ),
    GetPage(
      name: Routes.takePhoto,
      page: () => TakePhotoView(),
      transition: Transition.downToUp,
      curve: Curves.easeInOut,
      fullscreenDialog: true,
    ),
  ];
}
