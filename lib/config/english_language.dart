
import 'package:pinga_video/config/translations.dart';

class EnglishLanguage {
  static Map<String, String> language = {
    /// Common
    kSuccess: 'Success',
    kCancel: 'Cancel',
    kSend: 'Send',
    kRetake: 'Retake',
    kNoAlbumPermissionsNotice: "Save failed, check the App's album permissions",
    kOpenGalleryPermission: 'Open gallery permission is required to select photos',
    kUnknowError: 'Unknown error, please try again later',
    kMoveAndZoom: 'Move and zoom to reframe your photo',
    kAddToYourProfile: 'Add to your profile',
    kRetakeToast: 'Photo capture failed. Please try again.',

    /// Permission
    kPermissionAllTips: 'Unable to retrieve permissions, please check permission settings',
    kPermissionMicrophoneTips: 'Unable to retrieve microphone, please check permission settings',
    kPermissionCameraTips: 'Unable to retrieve camera, please check permission settings',
    kPermissionPhotoTips: "Unable to retrieve photos, please check permission settings",
    kPermissionStorageTips: "Unable to retrieve storage, please check permission settings",
    kPermissionVideoTips: "Unable to retrieve videos, please check permission settings",

    /// Dialog
    kNoticeTitle: 'Tips',
    kPhotoAuthorityNotice: "Unable to retrieve photos, please check permission settings",
    kAuthorityGoSetting: 'Go Setting',

    /// Home
    kTabHome: 'Home',
    kTabVideo: 'Video',
    kTabChat: 'Chat',
    kTabPersonal: 'Personal',

    /// Live
    kChatInputHint: 'Say something......',
  };
}
