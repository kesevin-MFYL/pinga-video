import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:native_device_orientation/native_device_orientation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pinga_video/modules/common/views/take_photo_view.dart';

///拍摄页面
///拍摄发送成功之后直接返回本地文件路径
class TakePhotoController extends GetxController {
  late List<CameraDescription> _cameras;
  CameraController? cameraController;
  XFile? xFile;
  ByteData? tempImage;
  bool isFlashOn = false;
  double currentZoom = 1.0;
  int zoomType = 1;
  late NativeDeviceOrientation orientation;

  @override
  void onInit() {
    super.onInit();
    initCamera(null);
  }

  @override
  void onClose() {
    super.onClose();
    cameraController?.dispose();
    cameraController = null;
  }

  initCamera(CameraDescription? cameraDescription) async {
    _cameras = await availableCameras();
    if (_cameras.isEmpty) {
      Get.back();
      return;
    }
    cameraController = CameraController(
      cameraDescription ?? (_cameras.length > 1 ? _cameras[1] : _cameras[0]),
      ResolutionPreset.medium,
    );
    cameraController
        ?.initialize()
        .then((_) {
          switchZoom(zoomType);
          update();
        })
        .catchError((Object e) {
          if (e is CameraException) {
            Get.back();
            switch (e.code) {
              case 'CameraAccessDenied':
                break;
              default:
                break;
            }
          }
        });
  }

  //重新拍摄
  reTake() async {
    await cameraController?.resumePreview();
    File file = File(xFile!.path);
    await file.delete();
    xFile = null;
    tempImage = null;
    update();
  }

  // 拍照
  takePhoto() async {
    final boundary = cameraKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    ui.Image image = await boundary.toImage(pixelRatio: 1.0);
    tempImage = await image.toByteData(format: ui.ImageByteFormat.png);
    orientation = await NativeDeviceOrientationCommunicator().orientation(useSensor: true);
    xFile = await cameraController?.takePicture();
    update();
    await cameraController?.pausePreview();
    return;
  }

  //切换闪光灯模式
  toggleFlash() async {
    await cameraController?.setFlashMode(isFlashOn ? FlashMode.off : FlashMode.auto);
    isFlashOn = !isFlashOn;
    update();
  }

  // 切换变焦
  switchZoom(int index) async {
    final zoom = index == 0 ? 1.0 : 1.5;
    zoomType = index;
    await cameraController?.setZoomLevel(zoom);
    update();
  }

  // 切换摄像头
  switchCamera() async {
    if (_cameras.length < 2) {
      SmartDialog.showToast("当前设备只有一个相机");
      return;
    }
    switchZoom(0);
    cameraController?.setDescription(_cameras[_cameras.indexOf(cameraController!.description) == 0 ? 1 : 0]);
  }

  //发送图片到oss
  sendPhoto() async {
    SmartDialog.showLoading();
    final type = Get.parameters['type'];
    final Directory tempDir = await getTemporaryDirectory();
    final newFile = await compute(_correctImageOrientation, {
      'originalFilePath': xFile!.path,
      'lensDirection': cameraController!.description.lensDirection,
      'orientation': orientation.deviceOrientation,
      'tempDirPath': tempDir.path,
    });
    if (type != null) {
      //如果有值,则上传到oss
      // xFile = XFile(newFile.path);
      // final res = await OssApi.uploadFile(filePath: xFile!.path);
      // SmartDialog.dismiss();
      // if (res != null) {
      //   Get.back(result: res);
      // } else {
      //   reTake();
      //   SmartDialog.showToast(kRetakeToast.tr);
      // }
    } else {
      SmartDialog.dismiss();
      //默认为空,返回本地文件路径
      xFile = XFile(newFile.path);
      Get.back(result: xFile);
    }
  }

  //相机周期问题
  onLifeChange(AppLifecycleState state) {
    if (cameraController == null) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      initCamera(cameraController!.description);
    }
  }
}

// 修正图片方向
Future<File> _correctImageOrientation(Map args) async {
  /// 读取原始图片
  final originalImage = img.decodeImage(await File(args['originalFilePath']).readAsBytes())!;

  /// 获取相机方向 cameraOrientation无法获取到方向
  final lensDirection = args['lensDirection'];

  /// 根据相机方向和镜头方向计算需要旋转的角度
  img.Image rotatedImage = _rotateImageBasedOnOrientation(originalImage, args['orientation'], lensDirection);

  /// 保存旋转后的图片
  final String filePath = '${args['tempDirPath']}/${DateTime.now().millisecondsSinceEpoch}.jpg';

  final File newFile = File(filePath);
  await newFile.writeAsBytes(img.encodeJpg(rotatedImage));
  return newFile;
}

img.Image _rotateImageBasedOnOrientation(
  img.Image image,
  DeviceOrientation orientation,
  CameraLensDirection lensDirection,
) {
  switch (orientation) {
    case DeviceOrientation.landscapeLeft:

      /// 横屏左转
      if (lensDirection == CameraLensDirection.back) {
        /// 后置摄像头
        return img.copyRotate(image, angle: 270);
      } else {
        /// 前置摄像头
        final tempImg = img.copyRotate(image, angle: 90);
        return img.flipHorizontal(tempImg);
      }
    case DeviceOrientation.landscapeRight:

      /// 横屏右转
      if (lensDirection == CameraLensDirection.back) {
        /// 后置摄像头
        return img.copyRotate(image, angle: 90);
      } else {
        /// 前置摄像头
        final tempImg = img.copyRotate(image, angle: 270);
        return img.flipHorizontal(tempImg);
      }
    case DeviceOrientation.portraitUp:

      /// 竖屏向上
      if (lensDirection == CameraLensDirection.back) {
        /// 后置摄像头
        return img.copyRotate(image, angle: 0);
      } else {
        /// 前置摄像头
        final tempImg = img.copyRotate(image, angle: 0);
        return img.flipHorizontal(tempImg);
      }
    case DeviceOrientation.portraitDown:

      /// 竖屏向下
      if (lensDirection == CameraLensDirection.back) {
        /// 后置摄像头
        return img.copyRotate(image, angle: 0);
      } else {
        /// 前置摄像头
        final tempImg = img.copyRotate(image, angle: 0);
        return img.flipHorizontal(tempImg);
      }
    default:
      return image;
  }
}
