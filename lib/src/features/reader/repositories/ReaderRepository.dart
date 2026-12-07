abstract interface class ReaderRepository {
  Future<String> load(int id, String? url);
  Future<int> getChapter(int novelId);
  Future<void> saveChapter(int novelId, int chapter);
}
