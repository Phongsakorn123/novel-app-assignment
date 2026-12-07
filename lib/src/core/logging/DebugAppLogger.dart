import 'package:flutter/foundation.dart';

import 'AppLogger.dart';

class DebugAppLogger implements AppLogger {
  const DebugAppLogger();

  @override
  void info(String message) {
    if (kDebugMode) debugPrint('[Papertrail] $message');
  }

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) debugPrint('[Papertrail] $message: $error\n$stackTrace');
  }
}
