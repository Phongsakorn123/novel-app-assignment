import 'package:flutter_test/flutter_test.dart';
import 'package:novel_app/src/core/network/interfaces/ApiClientInterface.dart';
import 'package:novel_app/src/core/storage/interfaces/FileStorage.dart';
import 'package:novel_app/src/features/reader/services/ReaderContentServiceImpl.dart';

void main() {
  test('reader uses cached text without requesting the network', () async {
    const text = 'Cached book text';
    final files = _MemoryFileStorage();
    final onlineApi = _FakeApiClient(text: text);
    final onlineService = ReaderContentServiceImpl(onlineApi, files);

    expect(await onlineService.load(42, 'https://example.test/book.txt'), text);
    expect(onlineApi.textRequests, 1);

    final offlineApi = _FakeApiClient(error: StateError('offline'));
    final offlineService = ReaderContentServiceImpl(offlineApi, files);

    expect(await offlineService.load(42, null), text);
    expect(offlineApi.textRequests, 0);
  });
}

class _MemoryFileStorage implements FileStorage {
  final Map<String, String> files = {};

  @override
  Future<bool> contains(String key) async => files.containsKey(key);

  @override
  Future<String?> readText(String key) async => files[key];

  @override
  Future<void> writeText(String key, String content) async {
    files[key] = content;
  }
}

class _FakeApiClient implements ApiClientInterface {
  _FakeApiClient({this.text, this.error});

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
