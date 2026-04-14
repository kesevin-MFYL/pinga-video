import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/color/colors.dart';

EdgeInsets get safeAreaEdgeInsets => Get.mediaQuery.viewPadding;

double safeAreaTopDistance(double distance) =>
    safeAreaEdgeInsets.top + distance;

double safeAreaBottomDistance(double distance) =>
    safeAreaEdgeInsets.bottom + distance;

final theme = ThemeData(
  useMaterial3: false,
  primaryColor: CommonColors.primaryColor,
  scaffoldBackgroundColor: CommonColors.background,
  colorScheme: const ColorScheme.light(),
  appBarTheme: AppBarTheme(
    backgroundColor: CommonColors.appBarColor,
    iconTheme: IconThemeData(color: CommonColors.appBarIconsColor),
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: GetPlatform.isAndroid ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: GetPlatform.isAndroid ? Brightness.dark : Brightness.light,
    ), // 设置状态栏颜
  ),
);