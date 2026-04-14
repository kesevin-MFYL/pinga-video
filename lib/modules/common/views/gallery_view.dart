import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:pinga_video/modules/common/controllers/gallery_controller.dart';
import 'package:pinga_video/routes/app_routes.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

/// 相册
class GalleryView extends StatelessWidget {
  const GalleryView({super.key, this.isPreview = true});

  final bool isPreview;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GalleryController());
    return GetBuilder<GalleryController>(
      builder: (_) {
        return Container(
          height: 712.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(24.r), topRight: Radius.circular(24.r)),
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(16.r),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Container(
                        color: Colors.transparent,
                        alignment: Alignment.center,
                        width: 24.w,
                        height: 24.w,
                        child: Icon(Icons.close_rounded, size: 20.r),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          controller.toggleGallery();
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: 24.w),
                            Text(
                              controller.currentAssetName,
                              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
                            ),
                            SizedBox(width: 24.w, child: Icon(Icons.keyboard_arrow_down_rounded)),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 24.w),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    SmartRefresher(
                      controller: controller.refreshController,
                      enablePullDown: false,
                      enablePullUp: true,
                      footer: CustomFooter(builder: (c, _) => Container()),
                      onLoading: () {
                        controller.loadMore();
                      },
                      child: GridView.builder(
                        physics: const ClampingScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 1.r,
                          mainAxisSpacing: 1.r,
                        ),
                        itemBuilder: (ctx, index) {
                          return FutureBuilder(
                            future: controller.assets[index].thumbnailDataWithSize(ThumbnailSize(200, 200)),
                            builder: (ctx, snapshot) {
                              return snapshot.data == null
                                  ? Container()
                                  : Stack(
                                      children: [
                                        GestureDetector(
                                          onTap: () async {
                                            if (controller.showGallery == true) {
                                              controller.showGallery = false;
                                              controller.update();
                                            }
                                            if (isPreview) {
                                              final isSend = await Get.toNamed(
                                                Routes.previewImage,
                                                arguments: controller.assets[index],
                                              );
                                              if (isSend == true) {
                                                final file = await controller.assets[index].file;
                                                if (file != null) {
                                                  Get.back(result: XFile(file.path));
                                                }
                                              }
                                            } else {
                                              final file = await controller.assets[index].file;
                                              if (file != null) {
                                                Get.back(result: XFile(file.path));
                                              }
                                            }
                                          },
                                          child: Stack(
                                            children: [
                                              Image.memory(
                                                snapshot.data!,
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                                height: double.infinity,
                                                gaplessPlayback: true,
                                              ),
                                              Container(
                                                width: double.infinity,
                                                height: double.infinity,
                                                color: controller.selectedAssets.contains(controller.assets[index])
                                                    ? Colors.black54
                                                    : Colors.transparent,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                            },
                          );
                        },
                        itemCount: controller.assets.length,
                      ),
                    ),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: AnimatedSize(
                        duration: Duration(milliseconds: 150),
                        curve: Curves.easeInOut,
                        child: controller.showGallery
                            ? Container(
                                color: Colors.white,
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.only(bottom: 33.h),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ...List.generate(controller.paths.length, (index) {
                                        var item = controller.paths[index];
                                        return GestureDetector(
                                          onTap: () {
                                            controller.switchGallery(index);
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(horizontal: 12.r),
                                            color: Colors.transparent,
                                            child: Row(
                                              spacing: 8.w,
                                              children: [
                                                FutureBuilder(
                                                  future: (item.getAssetListPaged(page: 0, size: 1)).then((v) {
                                                    return v.first.thumbnailDataWithSize(ThumbnailSize(200, 200));
                                                  }),
                                                  builder: (ctx, snapshot) => Container(
                                                    width: 50.w,
                                                    height: 50.w,
                                                    child: snapshot.data == null
                                                        ? null
                                                        : Image.memory(
                                                            snapshot.data!,
                                                            fit: BoxFit.cover,
                                                            gaplessPlayback: true,
                                                          ),
                                                  ),
                                                ),
                                                FutureBuilder(
                                                  future: item.assetCountAsync,
                                                  builder: (ctx, snapshot) {
                                                    return Text(
                                                      '${item.name}(${snapshot.data ?? 0})',
                                                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                              )
                            : SizedBox(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
