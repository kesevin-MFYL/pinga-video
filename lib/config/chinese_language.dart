import 'package:pinga_video/config/translations.dart';

class SimplifiedChineseLanguage {
  static Map<String, String> language = {
    /// Common
    kSuccess: '成功',
    kCancel: '取消',
    kSend: '发送',
    kRetake: '重新拍',
    kNoAlbumPermissionsNotice: '保存失败，请检查应用的相册权限',
    kOpenGalleryPermission: '打开相册权限是选择照片所必需的',
    kUnknowError: '未知错误，请稍后再试',
    kMoveAndZoom: '移动和缩放以重新框选照片',
    kAddToYourProfile: '添加到我的资料',
    kRetakeToast: '拍照失败，请重新尝试',

    /// Permission
    kPermissionAllTips: '暂无相关权限，请前往设置开启权限',
    kPermissionMicrophoneTips: '暂无麦克风权限，请前往设置开启权限',
    kPermissionCameraTips: '暂无相机权限，请前往设置开启权限',
    kPermissionPhotoTips: "暂无相册权限，请前往设置开启权限",
    kPermissionStorageTips: "暂无手机存储权限，请前往设置开启权限",
    kPermissionVideoTips: "暂无手机视频权限，请前往设置开启权限",

    /// Dialog
    kNoticeTitle: '提示',
    kPhotoAuthorityNotice: '无法获取到照片，请检查权限设置',
    kAuthorityGoSetting: '去设置',

    /// Home
    kTabHome: '首页',
    kTabVideo: '视频',
    kTabChat: '聊天',
    kTabPersonal: '我的',

    /// Live
    kChatInputHint: '请输入......',
  };
}
