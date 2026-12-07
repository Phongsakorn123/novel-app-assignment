abstract interface class ReadingProgressService {
  Future<int> getChapter(int novelId);
  Future<void> saveChapter(int novelId, int chapter);
}
