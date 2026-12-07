import '../models/ChapterRange.dart';
import '../models/ReaderPreferencesModel.dart';
import '../models/RecentReadingModel.dart';

abstract interface class ReaderUseCases {
  Future<List<ChapterRange>> prepareChapters(String content);
  Future<String> extractChapterText(String content, ChapterRange range);
  Future<String> loadBookText(
    int id,
    String? url, {
    void Function(int received, int total)? onReceiveProgress,
  });
  Future<int> getReadingProgress(int novelId);
  Future<void> saveReadingProgress(int novelId, int chapter);
  Future<List<RecentReadingModel>> getRecentReadings();
  Future<void> saveRecentReading(RecentReadingModel reading);
  Future<ReaderPreferencesModel> loadPreferences();
  Future<void> saveFontSize(double fontSize);
  Future<void> saveNightMode(bool nightMode);
}
