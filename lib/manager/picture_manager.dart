import 'dart:async';
import 'dart:io';
import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:pinga_video/config/translations.dart';
import 'package:pinga_video/extensions/dialog_extension.dart';
import 'package:pinga_video/models/response/api_result.dart';
import 'package:pinga_video/modules/common/views/gallery_view.dart';
import 'package:pinga_video/routes/app_routes.dart';

enum ImageSource {
  camera,
  gallery,
}

class PictureManager {
  static final shared = PictureManager._();
  PictureManager._();

  /// 获取图片
  Future<ApiResult<XFile?, Error>> getImage({
    ImageSource source = ImageSource.gallery,
    bool needCompress = true,
    bool needCrop = false,
    bool needPreview = false,
  }) async {
    try {
      XFile? imageFile;
      if (source == ImageSource.gallery) {
        final permission = await PhotoManager.requestPermissionExtend();
        if (permission.isAuth || permission.hasAccess) {
          imageFile = await Get.bottomSheet<XFile>(
            GalleryView(isPreview: needPreview),
            isScrollControlled: true,
            enableDrag: false,
            enterBottomSheetDuration: Duration(milliseconds: 300),
          );
        } else {
          SmartDialog.showToast(kOpenGalleryPermission.tr, alignment: Alignment.center);
        }
      } else {
        final fileResult = await Get.toNamed(Routes.takePhoto);
        if (fileResult is XFile) {
          imageFile = fileResult as XFile;
        }
      }
      if (imageFile != null) {
        if (needCrop) {
          final cropedImage = await cropImage(imageFile.path);
          return cropedImage != null
              ? ApiResult.succss(cropedImage)
              : ApiResult.succss(null);
        } else {
          if (needCompress) {
            final compressFile = await compressedImageFile(File(imageFile.path));
            return ApiResult.succss(XFile(compressFile.path));
          } else {
            return ApiResult.succss(imageFile);
          }
        }
      }
      return ApiResult.succss(null);
    } catch (e) {
      return ApiResult.failure((e is Error) ? e : Error());
    }
  }

  /// 裁剪图片
  Future<XFile?> cropImage(String imagePath) async {
    final result = await Get.toNamed(Routes.cropImage, arguments: File(imagePath));
    if (result != null && result is XFile) {
      return result;
    }
    return null;
  }

  /// 压缩图片
  Future<File> compressedImageFile(File file) async {
    int fileLength = file.lengthSync();
    /// 图片大于1M
    if (fileLength > 1 * 1024 * 1024) {
      SmartDialog.showLoading(msg: '文件压缩中...');
      final tempDir = await getTemporaryDirectory();
      String targetPath = '${tempDir.path}/compress_temp_${DateTime.now().millisecondsSinceEpoch}.webp';
      File tempFile = File(targetPath);
      if (tempFile.existsSync()) {
        tempFile.deleteSync();
      }
      double quality = (1 * 1024 * 1024) / fileLength;
      int compressQuality = (quality * 100).toInt();
      XFile? compressFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 80,
        format: CompressFormat.webp,
      );

      SmartDialog.dismiss();
      if (compressFile != null) {
        file = File(compressFile.path);
      }
    }
    return file;
  }

  /// 显示权限提示
  void showAuthorityNotice() {
    Get.settingDialog(
      title: kNoticeTitle.tr,
      content: kPhotoAuthorityNotice.tr,
      btnTitle: kAuthorityGoSetting.tr,
      action: () {
        AppSettings.openAppSettings(type: AppSettingsType.settings);
      },
    );
  }

  /// 保存本地图片
  Future<void> savePackageImageToGallery(String assetPath) async {
    // 请求权限
    SmartDialog.showLoading();
    // 读取包中的图片数据
    ByteData byteData = await rootBundle.load(assetPath);
    Uint8List imageBytes = byteData.buffer.asUint8List();
    _saveImageBytesToGallery(imageBytes);
  }

  /// 保存网络图片
  Future<void> saveNetworkImageToGallery(String imageUrl) async {
    if (imageUrl.isEmpty) return;
    SmartDialog.showLoading();
    final imagePath = await getCachedImagePath(imageUrl);
    if (imagePath != null) {
      _saveImageFileToGallery(imagePath);
    } else {
      final imageBytes = await _fetchImageData(imageUrl);
      _saveImageBytesToGallery(imageBytes);
    }
  }

  /// 保存图片
  Future<void> _saveImageFileToGallery(String? imagePath) async {
    if (imagePath != null) {
      SmartDialog.dismiss();
      final result = await ImageGallerySaverPlus.saveFile(imagePath);
      final isSuccess = result["isSuccess"];
      if ((isSuccess is bool) && isSuccess == true) {
        SmartDialog.showToast(kSuccess.tr);
      } else {
        SmartDialog.showToast(kNoAlbumPermissionsNotice.tr);
      }
    } else {
      SmartDialog.dismiss();
      SmartDialog.showToast(kUnknowError.tr);
    }
  }

  /// 保存图片
  Future<void> _saveImageBytesToGallery(Uint8List? imageBytes) async {
    if (imageBytes != null) {
      SmartDialog.dismiss();
      final result = await ImageGallerySaverPlus.saveImage(imageBytes);
      final isSuccess = result["isSuccess"];
      if ((isSuccess is bool) && isSuccess == true) {
        SmartDialog.showToast(kSuccess.tr);
      } else {
        SmartDialog.showToast(kNoAlbumPermissionsNotice.tr);
      }
    } else {
      SmartDialog.dismiss();
      SmartDialog.showToast(kUnknowError.tr);
    }
  }

  /// 获取缓存图片路径
  Future<String?> getCachedImagePath(String imageUrl) async {
    /// 使用 DefaultCacheManager 获取缓存文件
    final cacheManager = DefaultCacheManager();
    final file = await cacheManager.getSingleFile(imageUrl);

    if (await file.exists()) {
      return file.path;
    } else {
      return null;
    }
  }

  /// 获取图片数据
  Future<Uint8List?> _fetchImageData(String imageUrl) async {
    final httpClient = HttpClient();
    final request = await httpClient.getUrl(Uri.parse(imageUrl));
    final response = await request.close();
    if (response.statusCode == 200) {
      return await consolidateHttpClientResponseBytes(response);
    } else {
      return null;
    }
  }
}
