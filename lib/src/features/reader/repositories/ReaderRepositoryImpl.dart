import 'ReaderRepository.dart';
import '../models/RecentReadingModel.dart';
import '../models/ReaderPreferencesModel.dart';
import '../services/ReaderService.dart';

class ReaderRepositoryImpl implements ReaderRepository {
  const ReaderRepositoryImpl(this.service);
  final ReaderService service;
  @override
  Future<String> load(
    int id,
    String? url, {
    void Function(int received, int total)? onReceiveProgress,
  }) => service.load(id, url, onReceiveProgress: onReceiveProgress);
  @override
  Future<int> getChapter(int novelId) => service.getChapter(novelId);
  @override
  Future<void> saveChapter(int novelId, int chapter) =>
      service.saveChapter(novelId, chapter);
  @override
  Future<List<RecentReadingModel>> getRecentReadings() =>
      service.getRecentReadings();
  @override
  Future<void> saveRecentReading(RecentReadingModel reading) =>
      service.saveRecentReading(reading);
  @override
  Future<ReaderPreferencesModel> loadPreferences() => service.loadPreferences();
  @override
  Future<void> saveFontSize(double fontSize) => service.saveFontSize(fontSize);
  @override
  Future<void> saveNightMode(bool nightMode) =>
      service.saveNightMode(nightMode);
}
