import 'package:dio/dio.dart';

import '../../error/AppErrorHandler.dart';

class NetworkErrorInterceptor extends Interceptor {
  NetworkErrorInterceptor(this.errorHandler);
  final AppErrorHandler errorHandler;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final message = switch (err.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.receiveTimeout =>
        'The request took too long. Please try again.',
      DioExceptionType.connectionError => 'No network connection is available.',
      _ => 'The requested content could not be loaded.',
    };
    handler.reject(
      err.copyWith(
        error: errorHandler.handle(
          err,
          err.stackTrace,
          operation: '${err.requestOptions.method} ${err.requestOptions.path}',
          message: message,
        ),
      ),
    );
  }
}
