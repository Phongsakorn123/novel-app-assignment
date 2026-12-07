import 'package:novel_app/src/core/logging/AppLogger.dart';

class MemoryAppLogger implements AppLogger {
  final operations = <String>[];
  final errors = <Object?>[];
  final stackTraces = <StackTrace?>[];

  @override
  void info(String message) {}

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    operations.add(message);
    errors.add(error);
    stackTraces.add(stackTrace);
  }
}
