import 'package:app_settings/app_settings.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pinga_video/config/translations.dart';
import 'package:pinga_video/extensions/dialog_extension.dart';

class PermissionUtils {
  /// 统一的权限请求方法
  static Future<bool> requestPermission(
      List<Permission> permissions,
      String message,
      ) async {
    if (permissions.length == 1) {
      final permission = permissions[0];
      final status = await permission.status;

      if (status.isGranted || status.isLimited) {
        return true;
      }
      final permissionStatus = await permission.request();
      if (permissionStatus.isGranted || permissionStatus.isLimited) {
        return true;
      } else if (permissionStatus.isPermanentlyDenied) {
        _showPermissionDialog(message);
        return false;
      }
    } else {
      final permissionStatus = await permissions.request();
      if (await checkAllRequiredPermissions(permissions)) {
        return true;
      }
    }
    SmartDialog.showToast(message);
    return false;
  }

  /// 显示权限提示对话框
  static void _showPermissionDialog(String message) {
    Get.settingDialog(
      title: kNoticeTitle.tr,
      content: message,
      btnTitle: kAuthorityGoSetting.tr,
      action: () {
        AppSettings.openAppSettings(type: AppSettingsType.settings);
      },
    );
  }

  /// 麦克风权限
  static Future<bool> microphone({String? message}) async {
    message ??= kPermissionMicrophoneTips.tr;
    return await requestPermission([Permission.microphone], message);
  }

  /// 相机权限
  static Future<bool> camera({String? message}) async {
    message ??= kPermissionCameraTips.tr;
    return await requestPermission([Permission.camera,Permission.microphone], message);
  }

  /// 相册权限
  static Future<bool> photos({String? message}) async {
    message ??= kPermissionPhotoTips.tr;
    if (GetPlatform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final permission = androidInfo.version.sdkInt < 33 ? Permission.storage : Permission.photos;
      return await requestPermission([permission], message);
    } else {
      // iOS 使用 photos 权限
      return await requestPermission([Permission.photos], message);
    }
  }

  /// 手机存储权限
  static Future<bool> storage({String? message}) async {
    message ??= kPermissionStorageTips.tr;
    return await _getStoragePermission(message: message);
  }

  /// 视频权限
  static Future<bool> videos({String? message}) async {
    message ??= kPermissionVideoTips.tr;
    return await _getStoragePermission(message: message);
  }

  /// 统一的存储权限处理
  static Future<bool> _getStoragePermission({String? message}) async {
    message ??= kPermissionStorageTips.tr;
    if (GetPlatform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;
      if (sdkInt >= 33) {
        /// Android 13+ 需要同时请求照片和视频权限
        return await requestPermission([Permission.photos, Permission.videos], message);
      } else {
        return await requestPermission([Permission.storage], message);
      }
    } else {
      return await requestPermission([Permission.photos], message);
    }
  }

  /// 检查所有必需权限
  static Future<bool> checkAllRequiredPermissions(List<Permission> permissions) async {
    for (final permission in permissions) {
      final status = await permission.status;
      if (!status.isGranted && !status.isLimited) {
        return false;
      }
    }
    return true;
  }
}