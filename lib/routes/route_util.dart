import 'package:pinga_video/routes/app_routes.dart';

class RouterUtil {
  static String initialRoute() => nextRoute();

  static String nextRoute() {
    return Routes.home;
  }
}