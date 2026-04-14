import 'package:flutter/material.dart';

class CommonColors {
  // PRIMARY
  static const Color primaryColor = Color(0xFF47C798);
// SECONDARY COLOR
  static const Color accentColor = Color(0xFF6E82EA);

  static const Color white = Color(0xFFFFFFFF);

  static const Color black = Color(0xFF000000);

  static const Color red = Color(0xFFDD6660);

  static const Color background = white;

  /// app_bar
  static const Color appBarColor = white;
  static const Color appBarIconsColor = black;
  static const Color appBarTextColor = level1;

  // button
  static const Color buttonColor = primaryColor;
  static const Color buttonTextColor = white;
  static const Color buttonDisabledColor = primaryColor;
  static const Color buttonDisabledTextColor = white;

  // text
  static const Color receiveTextColor = level1;
  static const Color sendTextColor = level1;

  static const Color sendBgColor = primaryColor;
  static const Color receiveBgColor = lightestColor;
  static const Color sendFailedTextColor = Color(0xFFDE6660);

  static const Color redDotColor = Color(0xFFEC5B53);

  static const shadowColor = Color(0xFFD5D5D5);

  static const level1 = Color(0xFF242528);
  static const level2 = Color(0xFF626471);
  static const level3 = Color(0xFF9EA0B2);
  static const level4 = Color(0xFFDADBE7);
  //纯色主色
  static const purePrimary = Color(0xFF47C798);
  //浅色
  static const lightColor = Color(0xFFE9EAF1);
  //最浅
  static const lightestColor = Color(0xFFF7F7F8);
  //未选中颜色
  static Color unselectedColor = Color(0xFF242528).withAlpha(128);

  static Color fillColor = Color(0xFFC9CDD4);

  static Color text1 = Color(0xFF242528);
  static Color text3 = Color(0xFF9EA0B2);

  static Color endCallBgColor = Color(0xFFFF4C43);

  static Color orbitColor = Color(0xFF97C8FF);
}
