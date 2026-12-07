import 'package:dio/dio.dart';

import '../../config/EnvConfig.dart';
import '../../error/AppErrorHandler.dart';
import '../../error/AppException.dart';
import '../interfaces/ApiClientInterface.dart';
import '../interceptors/NetworkErrorInterceptor.dart';

class DioApiClient implements ApiClientInterface {
  DioApiClient({required this.errorHandler, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: EnvConfig.apiBaseUrl,
              headers: const {'User-Agent': 'Papertrail/1.0 (Flutter)'},
              connectTimeout: EnvConfig.connectTimeout,
              receiveTimeout: EnvConfig.receiveTimeout,
              sendTimeout: EnvConfig.receiveTimeout,
              responseType: ResponseType.json,
            ),
          ) {
    _dio.interceptors.add(NetworkErrorInterceptor(errorHandler));
  }

  final AppErrorHandler errorHandler;
  final Dio _dio;

  @override
  Future<Object?> get(
    String path, {
    Map<String, Object?>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (error) {
      final mapped = error.error;
      if (mapped is AppException) throw mapped;
      throw errorHandler.handle(
        error,
        error.stackTrace,
        operation: 'GET $path',
        message: 'The request could not be completed.',
      );
    }
  }

  @override
  Future<String> getText(
    String url, {
    void Function(int received, int total)? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.get<String>(
        url,
        options: Options(responseType: ResponseType.plain),
        onReceiveProgress: onReceiveProgress,
      );
      return response.data ?? '';
    } on DioException catch (error) {
      final mapped = error.error;
      if (mapped is AppException) throw mapped;
      throw errorHandler.handle(
        error,
        error.stackTrace,
        operation: 'GET $url',
        message: 'The book text could not be downloaded.',
      );
    }
  }

  void close() => _dio.close(force: true);
}
