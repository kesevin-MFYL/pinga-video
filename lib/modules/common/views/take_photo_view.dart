import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/color/colors.dart';
import 'package:pinga_video/modules/common/controllers/take_photo_controller.dart';
import 'package:pinga_video/widget/take_photo_done_widget.dart';
import 'package:pinga_video/widget/taking_photo_widget.dart';
import 'package:pinga_video/widget/zoom_widget.dart';

final cameraKey = GlobalKey();

class TakePhotoView extends StatefulWidget {
  const TakePhotoView({super.key});

  @override
  State<TakePhotoView> createState() => _TakePhotoViewState();
}

class _TakePhotoViewState extends State<TakePhotoView> with WidgetsBindingObserver {
  final controller = Get.put(TakePhotoController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    controller.onLifeChange(state);
  }

  @override
  void dispose() {
    super.dispose();
    controller.cameraController?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TakePhotoController>(
      builder: (_) => Scaffold(
        backgroundColor: CommonColors.level1,
        appBar: AppBar(
          backgroundColor: CommonColors.level1,
          title: Text(
            "Pinga",
            style: TextStyle(color: Colors.white, fontSize: 16.sp),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
            onPressed: () => Get.back(),
          ),
        ),
        body: Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              SizedBox(height: 20.h),
              controller.cameraController == null
                  ? CupertinoActivityIndicator()
                  : Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(32.r)),
                      clipBehavior: Clip.hardEdge,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          RepaintBoundary(
                            key: cameraKey,
                            child: AspectRatio(
                              aspectRatio: 7 / 10,
                              child: ClipRect(
                                child: FittedBox(
                                  fit: BoxFit.cover,
                                  child: SizedBox(
                                    width: controller.cameraController!.value.previewSize!.height,
                                    height: controller.cameraController!.value.previewSize!.width,
                                    child: controller.tempImage == null
                                        ? CameraPreview(controller.cameraController!)
                                        : Image.memory(
                                            controller.tempImage!.buffer.asUint8List(),
                                            width: double.infinity,
                                            height: double.infinity,
                                            fit: BoxFit.contain,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (controller.xFile == null && controller.cameraController != null)
                            Positioned(
                              bottom: 16.h,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ZoomWidget(
                                    zoomType: 0,
                                    onTap: () {
                                      controller.switchZoom(0);
                                    },
                                    isActive: controller.zoomType == 0,
                                  ),
                                  ZoomWidget(
                                    zoomType: 1,
                                    onTap: () {
                                      controller.switchZoom(1);
                                    },
                                    isActive: controller.zoomType == 1,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
              if (controller.cameraController != null)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      controller.xFile == null
                          ? TakingPhotoWidget(
                              isFlashOn: controller.isFlashOn,
                              switchFlashMode: controller.toggleFlash,
                              takePhoto: controller.takePhoto,
                              switchCamera: controller.switchCamera,
                            )
                          : TakePhotoDoneWidget(reTake: controller.reTake, send: controller.sendPhoto),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
