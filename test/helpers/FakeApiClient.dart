import 'package:novel_app/src/core/network/interfaces/ApiClientInterface.dart';

class FakeApiClient implements ApiClientInterface {
  FakeApiClient({this.text, this.error});

  final String? text;
  final Object? error;
  int textRequests = 0;

  @override
  Future<Object?> get(
    String path, {
    Map<String, Object?>? queryParameters,
  }) async => throw UnsupportedError('Unexpected API request.');

  @override
  Future<String> getText(
    String url, {
    void Function(int received, int total)? onReceiveProgress,
  }) async {
    textRequests++;
    if (error case final error?) throw error;
    return text!;
  }
}
