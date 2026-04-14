import 'package:flutter/cupertino.dart';

class CustomScrollBehavior extends ScrollBehavior{
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return ClampingScrollPhysics();
  }
}