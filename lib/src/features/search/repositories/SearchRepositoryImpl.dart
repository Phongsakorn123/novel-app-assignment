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
        novels: cached,
        error: SearchFailure.showingCachedResults,
      );
    }

    final novels = page.results
        .map(NovelMapper.toEntity)
        .toList(growable: false);
    if (nextUrl == null) {
      await _cache(query: query, topic: topic, sort: sort, novels: novels);
    }
    return SearchPageModel(novels: novels, nextUrl: page.nextUrl);
  }

  Future<List<Novel>?> _getCached({
    required String query,
    String? topic,
    required String sort,
  }) async {
    final json = await _storage.readString(_cacheKey(query, topic, sort));
    if (json == null) return null;
    try {
      return (jsonDecode(json) as List)
          .whereType<Map>()
          .map(
            (item) => NovelStorageMapper.fromMap(item.cast<String, Object?>()),
          )
          .toList(growable: false);
    } on FormatException {
      return null;
    }
  }

  Future<void> _cache({
    required String query,
    String? topic,
    required String sort,
    required List<Novel> novels,
  }) => _storage.writeString(
    _cacheKey(query, topic, sort),
    jsonEncode(novels.map(NovelStorageMapper.toMap).toList()),
  );
}
