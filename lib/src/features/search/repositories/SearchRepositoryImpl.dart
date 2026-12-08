import 'dart:convert';

import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../../../shared/data/dtos/NovelPageDto.dart';
import '../../../shared/data/mappers/NovelMapper.dart';
import '../../../shared/data/mappers/NovelStorageMapper.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../models/SearchFailure.dart';
import '../models/SearchPageModel.dart';
import 'SearchRepository.dart';
import '../services/SearchService.dart';

class SearchRepositoryImpl implements SearchRepository {
  SearchRepositoryImpl(this._service, this._storage);
  final SearchService _service;
  final KeyValueStorage _storage;

  String _cacheKey(String query, String? topic, String sort) =>
      'search_cache_${Uri.encodeComponent('${query.trim().toLowerCase()}|${topic ?? ''}|$sort')}';

  @override
  Future<SearchPageModel> search({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  }) async {
    final NovelPageDto page;
    try {
      page = await _service.search(
        query: query,
        topic: topic,
        sort: sort,
        nextUrl: nextUrl,
      );
    } catch (error, stackTrace) {
      if (nextUrl != null) rethrow;
      final cached = await _getCached(query: query, topic: topic, sort: sort);
      if (cached == null) Error.throwWithStackTrace(error, stackTrace);
      return SearchPageModel(
        novels: cached.novels,
        nextUrl: cached.nextUrl,
        error: SearchFailure.showingCachedResults,
      );
    }

    final novels = page.results
        .map(NovelMapper.toEntity)
        .toList(growable: false);
    final cached = nextUrl == null
        ? null
        : await _getCached(query: query, topic: topic, sort: sort);
    await _cache(
      query: query,
      topic: topic,
      sort: sort,
      novels: nextUrl == null
          ? novels
          : _merge(cached?.novels ?? const [], novels),
      nextUrl: page.nextUrl,
    );
    return SearchPageModel(novels: novels, nextUrl: page.nextUrl);
  }

  List<Novel> _merge(List<Novel> current, List<Novel> incoming) {
    final byId = <int, Novel>{for (final novel in current) novel.id: novel};
    for (final novel in incoming) {
      byId[novel.id] = novel;
    }
    return byId.values.toList(growable: false);
  }

  Future<SearchPageModel?> _getCached({
    required String query,
    String? topic,
    required String sort,
  }) async {
    final json = await _storage.readString(_cacheKey(query, topic, sort));
    if (json == null) return null;
    try {
      final decoded = jsonDecode(json);
      final List rawNovels;
      final String? nextUrl;
      if (decoded is List) {
        rawNovels = decoded;
        nextUrl = null;
      } else if (decoded is Map && decoded['novels'] is List) {
        rawNovels = decoded['novels'] as List;
        nextUrl = decoded['nextUrl'] as String?;
      } else {
        return null;
      }
      final novels = rawNovels
          .whereType<Map>()
          .map(
            (item) => NovelStorageMapper.fromMap(item.cast<String, Object?>()),
          )
          .toList(growable: false);
      return SearchPageModel(novels: novels, nextUrl: nextUrl);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> _cache({
    required String query,
    String? topic,
    required String sort,
    required List<Novel> novels,
    required String? nextUrl,
  }) => _storage.writeString(
    _cacheKey(query, topic, sort),
    jsonEncode({
      'novels': novels.map(NovelStorageMapper.toMap).toList(),
      'nextUrl': nextUrl,
    }),
  );
}
