import 'package:flutter/foundation.dart';

import '../models/ChapterRange.dart';
import '../models/ReaderPreferencesModel.dart';
import '../models/RecentReadingModel.dart';
import '../repositories/ReaderRepository.dart';
import '../utils/ChapterParser.dart';
import 'ReaderUseCases.dart';

class ReaderUseCasesImpl implements ReaderUseCases {
  const ReaderUseCasesImpl(this._repository);

  final ReaderRepository _repository;

  @override
  Future<List<ChapterRange>> prepareChapters(String content) async {
    final encodedRanges = await compute(indexChapters, content);
    return [
      for (final range in encodedRanges)
        ChapterRange(
          start: range[0] as int,
          end: range[1] as int,
          title: range[2] as String?,
        ),
    ];
  }

  @override
  Future<String> extractChapterText(String content, ChapterRange range) =>
      compute(extractChapter, [content, range.start, range.end]);

  @override
  Future<String> loadBookText(
    int id,
    String? url, {
    void Function(int received, int total)? onReceiveProgress,
  }) => _repository.load(id, url, onReceiveProgress: onReceiveProgress);

  @override
  Future<int> getReadingProgress(int novelId) =>
      _repository.getChapter(novelId);

  @override
  Future<void> saveReadingProgress(int novelId, int chapter) =>
      _repository.saveChapter(novelId, chapter);

  @override
  Future<List<RecentReadingModel>> getRecentReadings() =>
      _repository.getRecentReadings();

  @override
  Future<void> saveRecentReading(RecentReadingModel reading) =>
      _repository.saveRecentReading(reading);

  @override
  Future<ReaderPreferencesModel> loadPreferences() =>
      _repository.loadPreferences();

  @override
  Future<void> saveFontSize(double fontSize) =>
      _repository.saveFontSize(fontSize);

  @override
  Future<void> saveNightMode(bool nightMode) =>
      _repository.saveNightMode(nightMode);
}
