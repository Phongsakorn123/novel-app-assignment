import 'package:novel_app/src/core/storage/interfaces/FileStorage.dart';

class MemoryFileStorage implements FileStorage {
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
