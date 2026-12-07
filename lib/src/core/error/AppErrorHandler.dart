import '../logging/AppLogger.dart';
import 'AppException.dart';

class AppErrorHandler {
  const AppErrorHandler(this._logger);

  final AppLogger _logger;

  AppException handle(
    Object error,
    StackTrace stackTrace, {
    required String operation,
    String message = 'An unexpected error occurred.',
  }) {
    if (error is AppException) return error;
    _logger.error(operation, error, stackTrace);
    return AppException(message, cause: error);
  }
}
