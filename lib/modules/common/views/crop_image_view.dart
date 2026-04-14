import 'dart:io';

import 'package:camera/camera.dart';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:image_editor/image_editor.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:pinga_video/config/color/colors.dart';
import 'package:pinga_video/config/translations.dart';

class CropImageView extends StatefulWidget {
  const CropImageView({super.key, this.xFile});

  final File? xFile;

  @override
  State<CropImageView> createState() => _CropImageViewState();
}

class _CropImageViewState extends State<CropImageView> {
  final editorController = ImageEditorController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          kMoveAndZoom.tr,
          style: TextStyle(color: Colors.white, fontSize: 16.sp),
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 584.w,
            color: Colors.black,
            child: widget.xFile != null
                ? ExtendedImage.file(
                    widget.xFile!,
                    cacheRawData: true,
                    mode: ExtendedImageMode.editor,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    loadStateChanged: (state) {
                      if (state.extendedImageLoadState == LoadState.completed) {
                        return null;
                      } else {
                        return CupertinoActivityIndicator(color: Colors.white);
                      }
                    },
                    initEditorConfigHandler: (state) {
                      return EditorConfig(
                        cropAspectRatio: 7 / 10,
                        cornerSize: Size.zero,
                        initialCropAspectRatio: 9 / 16,
                        lineColor: Colors.white,
                        lineHeight: 2,
                        cropRectPadding: EdgeInsets.symmetric(horizontal: 16.w),
                        editorMaskColorHandler: (ctx, isSelected) => Colors.black38,
                        cropLayerPainter: EditorCropLayerPainter(),
                        hitTestSize: 0,
                        controller: editorController,
                      );
                    },
                  )
                : Center(child: CupertinoActivityIndicator(color: Colors.white)),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SafeArea(
        child: GestureDetector(
          onTap: () async {
            SmartDialog.showLoading(builder: (_) => Container());
            final cropRect = editorController.state?.getCropRect();
            final img = editorController.state!.rawImageData;
            ImageEditorOption option = ImageEditorOption();
            option.addOption(ClipOption.fromRect(cropRect!));
            final Uint8List? result = await ImageEditor.editImage(image: img, imageEditorOption: option);

            String fileName = 'crop_${DateTime.now().millisecondsSinceEpoch}.jpg';
            final assetEntity = await PhotoManager.editor.saveImage(result!, filename: fileName);
            final file = await assetEntity.file;
            if (file != null) {
              SmartDialog.dismiss();
              Get.back(result: XFile(file.path));
            }
          },
          child: Container(
            height: 48.w,
            margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.w),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(50.w)),
            alignment: Alignment.center,
            child: Text(
              kAddToYourProfile.tr,
              style: TextStyle(color: CommonColors.level1, fontWeight: FontWeight.w500, fontSize: 16.sp),
            ),
          ),
        ),
      ),
    );
  }
}
