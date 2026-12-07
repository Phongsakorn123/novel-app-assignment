abstract interface class FileStorage {
  Future<String?> readText(String key);
  Future<void> writeText(String key, String content);
  Future<bool> contains(String key);
}
