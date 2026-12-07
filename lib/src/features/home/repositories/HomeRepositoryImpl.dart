import 'dart:convert';

import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../../../shared/data/mappers/NovelMapper.dart';
import '../../../shared/data/mappers/NovelStorageMapper.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../models/HomePageModel.dart';
import '../services/HomeService.dart';
import 'HomeRepository.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(this._service, this._storage);
  final HomeService _service;
  final KeyValueStorage _storage;
  final Map<String, int> _cacheGenerations = {};

  String _cacheKey(String? topic) => 'home_cache_${topic ?? 'all'}';

  @override
  Future<HomePageModel> getPopular({String? topic, String? nextUrl}) async {
    final generation = nextUrl == null
        ? _beginCacheGeneration(topic)
        : _cacheGeneration(topic);
    final HomePageModel page;
    try {
      page = await _getRemotePage(topic: topic, nextUrl: nextUrl);
    } catch (error, stackTrace) {
      if (nextUrl != null || !_isCurrentGeneration(topic, generation)) {
        rethrow;
      }
      final cached = await _getCachedPopular(topic: topic);
      if (cached == null) Error.throwWithStackTrace(error, stackTrace);
      return HomePageModel(
        novels: cached.novels,
        nextUrl: cached.nextUrl,
        isStale: true,
        paginationKnown: cached.paginationKnown,
      );
    }

    if (!_isCurrentGeneration(topic, generation)) return page;
    if (nextUrl == null) {
      await _cachePopular(page.novels, topic: topic, nextUrl: page.nextUrl);
    } else {
      final cached = await _getCachedPopular(topic: topic);
      await _cachePopular(
        [...?cached?.novels, ...page.novels],
        topic: topic,
        nextUrl: page.nextUrl,
      );
    }
    return page;
  }

  @override
  Future<Novel?> findCachedNovel(int id) async {
    final cached = await _getCachedPopular();
    for (final novel in cached?.novels ?? const <Novel>[]) {
      if (novel.id == id) return novel;
    }
    return null;
  }

  int _beginCacheGeneration(String? topic) {
    final key = _cacheKey(topic);
    final generation = (_cacheGenerations[key] ?? 0) + 1;
    _cacheGenerations[key] = generation;
    return generation;
  }

  int _cacheGeneration(String? topic) =>
      _cacheGenerations[_cacheKey(topic)] ?? 0;

  bool _isCurrentGeneration(String? topic, int generation) =>
      _cacheGeneration(topic) == generation;

  Future<HomePageModel> _getRemotePage({String? topic, String? nextUrl}) async {
    final page = await _service.getPopular(topic: topic, nextUrl: nextUrl);
    return HomePageModel(
      novels: page.results.map(NovelMapper.toEntity).toList(growable: false),
      nextUrl: page.nextUrl,
    );
  }

  Future<HomePageModel?> _getCachedPopular({String? topic}) async {
    final json = await _storage.readString(_cacheKey(topic));
    if (json == null) return null;
    try {
      final decoded = jsonDecode(json);
      final List rawNovels;
      final String? nextUrl;
      final bool paginationKnown;
      if (decoded is List) {
        // Older app versions cached novels only, without the API cursor.
        rawNovels = decoded;
        nextUrl = null;
        paginationKnown = false;
      } else if (decoded is Map && decoded['novels'] is List) {
        rawNovels = decoded['novels'] as List;
        nextUrl = decoded['nextUrl'] as String?;
        paginationKnown = decoded['paginationKnown'] == true;
      } else {
        return null;
      }
      final novels = rawNovels
          .whereType<Map>()
          .map(
            (item) => NovelStorageMapper.fromMap(item.cast<String, Object?>()),
          )
          .toList(growable: false);
      return HomePageModel(
        novels: novels,
        nextUrl: nextUrl,
        paginationKnown: paginationKnown,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> _cachePopular(
    List<Novel> novels, {
    String? topic,
    required String? nextUrl,
  }) => _storage.writeString(
    _cacheKey(topic),
    jsonEncode({
      'novels': novels.map(NovelStorageMapper.toMap).toList(),
      'nextUrl': nextUrl,
      'paginationKnown': true,
    }),
  );
}
