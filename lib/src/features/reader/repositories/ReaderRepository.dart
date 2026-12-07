import '../models/RecentReadingModel.dart';
import '../models/ReaderPreferencesModel.dart';

abstract interface class ReaderRepository {
  Future<String> load(
    int id,
    String? url, {
    void Function(int received, int total)? onReceiveProgress,
  });
  Future<int> getChapter(int novelId);
  Future<void> saveChapter(int novelId, int chapter);
  Future<List<RecentReadingModel>> getRecentReadings();
  Future<void> saveRecentReading(RecentReadingModel reading);
  Future<ReaderPreferencesModel> loadPreferences();
  Future<void> saveFontSize(double fontSize);
  Future<void> saveNightMode(bool nightMode);
}
