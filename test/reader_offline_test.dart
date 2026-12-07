import 'package:flutter_test/flutter_test.dart';
import 'package:novel_app/src/features/reader/services/ReaderServiceImpl.dart';

import 'helpers/FakeApiClient.dart';
import 'helpers/MemoryFileStorage.dart';
import 'helpers/MemoryStorage.dart';

void main() {
  test('reader uses cached text without requesting the network', () async {
    const text = 'Cached book text';
    final files = MemoryFileStorage();
    final onlineApi = FakeApiClient(text: text);
    final onlineService = ReaderServiceImpl(onlineApi, files, MemoryStorage());

    expect(await onlineService.load(42, 'https://example.test/book.txt'), text);
    expect(onlineApi.textRequests, 1);

    final offlineApi = FakeApiClient(error: StateError('offline'));
    final offlineService = ReaderServiceImpl(
      offlineApi,
      files,
      MemoryStorage(),
    );

    expect(await offlineService.load(42, null), text);
    expect(offlineApi.textRequests, 0);
  });
}
