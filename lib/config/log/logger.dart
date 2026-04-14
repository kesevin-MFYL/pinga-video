import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:pinga_video/config/log/logger_config.dart';

Logger get defaultLogger => LoggerConfig.instance.logger;

void CommonDebugPrint(
  Object? object, {
  bool needSplit = true,
}) {
  if (kDebugMode) {
    final content = object.toString();
    if (needSplit) {
      defaultLogger.d(content);
    } else {
      print(content);
    }
  }
}
