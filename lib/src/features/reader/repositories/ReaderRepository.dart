abstract interface class ReaderRepository {
  Future<String> load(
    int id,
    String? url, {
    void Function(int received, int total)? onReceiveProgress,
  });
  Future<int> getChapter(int novelId);
  Future<void> saveChapter(int novelId, int chapter);
}
