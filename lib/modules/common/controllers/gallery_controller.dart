import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class GalleryController extends GetxController {
  RefreshController refreshController = RefreshController();
  List<AssetPathEntity> paths = [];
  List<AssetEntity> assets = [];
  int currentAssetIndex = 0;
  int page = 0;
  int pageSize = 40;
  String currentAssetName = '';
  bool showGallery = false;
  List<AssetEntity> selectedAssets = [];

  @override
  void onInit() async {
    super.onInit();
    paths = await PhotoManager.getAssetPathList(type: RequestType.image);
    final res = await paths.first.getAssetListPaged(page: page, size: pageSize);
    page++;
    assets.addAll(res);
    currentAssetName = paths.first.name;
    update();
  }

  toggleGallery() {
    showGallery = !showGallery;
    update();
  }

  switchGallery(int index) async {
    page = 0;
    selectedAssets.clear();
    currentAssetIndex = index;
    currentAssetName = paths[index].name;
    showGallery = false;
    final res = await paths[index].getAssetListPaged(page: page, size: pageSize);
    assets.clear();
    update();
    page++;
    assets.addAll(res);
    update();
  }

  loadMore() async {
    final res = await paths[currentAssetIndex].getAssetListPaged(page: page, size: pageSize);
    refreshController.loadComplete();
    assets.addAll(res);
    update();
    page++;
  }

  select(AssetEntity asset, {required int? maxCount}) {
    if (selectedAssets.contains(asset)) {
      selectedAssets.remove(asset);
    } else {
      if (selectedAssets.length >= (maxCount ?? 1)) {
        SmartDialog.showToast('最多选择${maxCount ?? 1}张图片', alignment: Alignment.center);
        return;
      }
      selectedAssets.add(asset);
    }
    update();
  }
}