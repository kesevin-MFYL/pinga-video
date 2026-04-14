import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/log/logger_config.dart';
import 'package:pinga_video/config/scroll_behavior.dart';
import 'package:pinga_video/config/translations.dart';
import 'package:pinga_video/routes/app_pages.dart';
import 'package:pinga_video/routes/route_util.dart';
import 'package:pinga_video/utils/app_values.dart';
import 'package:pinga_video/utils/constant.dart';

void main() async {
  LoggerConfig.instantiate();
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      child: GetMaterialApp(
        theme: theme,
        getPages: AppPages.routes,
        initialRoute: RouterUtil.initialRoute(),
        scrollBehavior: CustomScrollBehavior(),
        debugShowCheckedModeBanner: false,
        translations: Language(),
        locale: Get.deviceLocale,
        fallbackLocale: USA,
        supportedLocales: const [
          China,
          USA,
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: FlutterSmartDialog.init(
          builder: (context, child) {
            return child ?? Container();
          },
        ),
      ),
    ),
  );
}