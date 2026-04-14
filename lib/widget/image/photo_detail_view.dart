import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pinga_video/config/color/colors.dart';
import 'package:pinga_video/config/translations.dart';
import 'package:pinga_video/manager/picture_manager.dart';
import 'package:pinga_video/utils/app_values.dart';
import 'package:pinga_video/widget/button/common_button.dart';

enum PathType {
  network,
  asset,
  file;

  static PathType getPathType(String path) {
    final normalizedPath = path.toLowerCase().trim();

    // 网络地址匹配 (http/https)
    if (RegExp(r'^(http|https)://').hasMatch(normalizedPath)) {
      return PathType.network;
    }

    // 资源目录统一匹配
    const assetPrefixes = ['assets/', 'images/', 'icons/'];
    if (assetPrefixes.any(normalizedPath.startsWith)) {
      return PathType.asset;
    }

    // 默认本地文件
    return PathType.file;
  }
}

class PhotoDetailView extends StatelessWidget {
  final List<String> photos;

  final int initialPage;

  final String? tag;

  final String? cacheKey;

  Axis scrollDirection;

  final PageController _pageController;

  final RxInt _currentIndex;

  PhotoDetailView({
    super.key,
    this.tag,
    this.cacheKey,
    required this.photos,
    this.initialPage = 0,
    this.scrollDirection = Axis.vertical,
  })  : _pageController = PageController(
          initialPage: initialPage,
        ),
        _currentIndex = RxInt(initialPage);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xff121212),
        body: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: tag == null
              ? _contentView()
              : Hero(
                  tag: tag!,
                  child: _contentView(),
                ),
        ));
  }

  Widget _contentView() {
    return Stack(
      children: [
        PhotoViewGallery.builder(
          itemCount: photos.length,
          builder: (context, index) {
            final photo = photos[index];
            final pathType = PathType.getPathType(photo);
            return PhotoViewGalleryPageOptions(
              imageProvider: pathType == PathType.network
                  ? CachedNetworkImageProvider(photo, cacheKey: cacheKey) as ImageProvider<Object>
                  : pathType == PathType.asset
                      ? AssetImage(photo) as ImageProvider<Object>
                      : FileImage(File(photo)) as ImageProvider<Object>,
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
            );
          },
          scrollPhysics: const BouncingScrollPhysics(),
          backgroundDecoration: const BoxDecoration(
            color: Colors.black,
          ),
          pageController: _pageController,
          scrollDirection: scrollDirection,
          onPageChanged: (index) => _currentIndex.value = index,
        ),
        Positioned(
          left: 20,
          top: safeAreaEdgeInsets.top,
          child: CommonButton(
            minSize: 0,
            padding: const EdgeInsets.all(5),
            onPressed: () {
              Get.back();
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Color(0xff373737).withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Icon(Icons.close, color: CommonColors.white, size: 24),
              ),
            ),
          ),
        ),
        Positioned(
            right: 20,
            top: safeAreaEdgeInsets.top,
            child: CommonButton(
              minSize: 0,
              padding: EdgeInsets.zero,
              onPressed: _saveImageToGallery,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Color(0xff373737).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Icon(Icons.download, color: CommonColors.white, size: 24),
                ),
              ),
            )),
      ],
    );
  }

  void _saveImageToGallery() {
    final currentIndex = _pageController.page?.round() ?? 0;
    final pathType = PathType.getPathType(photos[currentIndex]);
    if (pathType == PathType.network) {
      PictureManager.shared.saveNetworkImageToGallery(photos[currentIndex]);
    } else if (pathType == PathType.asset){
      PictureManager.shared.savePackageImageToGallery(photos[currentIndex]);
    } else {
      SmartDialog.showToast(kSuccess.tr);
    }
  }

  static void showImages({
    String? tag,
    String? cacheKey,
    required List<String> photos,
    int initialPage = 0,
    Axis scrollDirection = Axis.horizontal,
  }) {
    Get.to(
        transition: Transition.noTransition,
        () => PhotoDetailView(
              tag: tag,
              cacheKey: cacheKey,
              photos: photos,
              initialPage: initialPage,
              scrollDirection: scrollDirection,
            ));
  }
}
