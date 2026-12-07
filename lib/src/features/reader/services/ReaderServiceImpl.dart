import 'dart:convert';

import '../../../core/network/interfaces/ApiClientInterface.dart';
import '../../../core/storage/interfaces/FileStorage.dart';
import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../../../shared/data/mappers/NovelStorageMapper.dart';
import '../consts/Constants.dart';
import '../models/ReaderPreferencesModel.dart';
import '../models/RecentReadingModel.dart';
import 'ReaderService.dart';

class ReaderServiceImpl implements ReaderService {
  ReaderServiceImpl(this._api, this._files, this._storage);

  final ApiClientInterface _api;
  final FileStorage _files;
  final KeyValueStorage _storage;

  @override
  Future<String> load(
    int id,
    String? url, {
    void Function(int received, int total)? onReceiveProgress,
  }) async {
    final cached = await _files.readText('$id');
    if (cached != null && cached.isNotEmpty) return cached;
    if (url == null) throw StateError('This book has no readable text file.');
    final text = await _api.getText(url, onReceiveProgress: onReceiveProgress);
    await _files.writeText('$id', text);
    return text;
  }

  @override
  Future<int> getChapter(int novelId) async =>
      int.tryParse(await _storage.readString('progress.$novelId') ?? '') ?? 0;

  @override
  Future<void> saveChapter(int novelId, int chapter) =>
      _storage.writeString('progress.$novelId', '$chapter');

  @override
  Future<List<RecentReadingModel>> getRecentReadings() async {
    final raw = await _storage.readString('reader.recent');
    if (raw == null) return const [];

    final entries = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return entries
        .map((entry) {
          final novelMap = Map<String, Object?>.from(entry['novel'] as Map);
          return RecentReadingModel(
            novel: NovelStorageMapper.fromMap(novelMap),
            chapter: (entry['chapter'] as num?)?.toInt() ?? 0,
            totalChapters: (entry['totalChapters'] as num?)?.toInt() ?? 0,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<void> saveRecentReading(RecentReadingModel reading) async {
    final raw = await _storage.readString('reader.recent');
    final recent = raw == null
        ? <Object?>[]
        : (jsonDecode(raw) as List<Object?>).toList();
    recent.removeWhere((item) => (item as Map)['novelId'] == reading.novel.id);
    recent.insert(0, {
      'novelId': reading.novel.id,
      'novel': NovelStorageMapper.toMap(reading.novel),
      'chapter': reading.chapter,
      'totalChapters': reading.totalChapters,
    });
    await _storage.writeString(
      'reader.recent',
      jsonEncode(recent.take(20).toList()),
    );
  }

  @override
  Future<ReaderPreferencesModel> loadPreferences() async {
    final fontSize = double.tryParse(
      await _storage.readString(ReaderConstants.fontSizeStorageKey) ?? '',
    );
    final nightMode =
        await _storage.readString(ReaderConstants.nightModeStorageKey) ==
        'true';
    return ReaderPreferencesModel(
      fontSize: fontSize ?? ReaderConstants.defaultFontSize,
      nightMode: nightMode,
    );
  }

  @override
  Future<void> saveFontSize(double fontSize) =>
      _storage.writeString(ReaderConstants.fontSizeStorageKey, '$fontSize');

  @override
  Future<void> saveNightMode(bool nightMode) =>
      _storage.writeString(ReaderConstants.nightModeStorageKey, '$nightMode');
}
