import 'package:get/get.dart';
import 'package:pinga_video/config/chinese_language.dart';
import 'package:pinga_video/config/english_language.dart';

/// Common
const kSuccess = 'kSuccess';
const kCancel = 'kCancel';
const kSend = 'kSend';
const kRetake = 'kRetake';
const kNoAlbumPermissionsNotice = 'kNoAlbumPermissionsNotice';
const kOpenGalleryPermission = 'kOpenGalleryPermission';
const kUnknowError = 'kUnknowError';
const kMoveAndZoom = 'kMoveAndZoom';
const kAddToYourProfile = 'kAddToYourProfile';
const kRetakeToast = 'kRetakeToast';

/// Permission
const kPermissionAllTips = 'kPermissionAllTips';
const kPermissionMicrophoneTips = 'kPermissionMicrophoneTips';
const kPermissionCameraTips = 'kPermissionCameraTips';
const kPermissionPhotoTips = 'kPermissionPhotoTips';
const kPermissionStorageTips = 'kPermissionStorageTips';
const kPermissionVideoTips = 'kPermissionVideoTips';

/// Dialog
const kNoticeTitle = 'kNoticeTitle';
const kPhotoAuthorityNotice = 'kPhotoAuthorityNotice';
const kAuthorityGoSetting = 'kAuthorityGoSetting';

/// Home
const kTabHome = 'kTabHome';
const kTabVideo = 'kTabVideo';
const kTabChat = 'kTabChat';
const kTabPersonal = 'kTabPersonal';

/// Live
const kChatInputHint = 'kChatInputHint';

/// 国际化翻译
class Language extends Translations {
  @override
  Map<String, Map<String, String>> get keys => AppTranslation.translations;
}

class AppTranslation {
  static Map<String, Map<String, String>> translations = {
    'zh_CN': SimplifiedChineseLanguage.language,
    'en_US': EnglishLanguage.language,
  };
}