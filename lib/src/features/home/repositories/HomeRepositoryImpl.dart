import 'dart:convert';

import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../../../shared/data/mappers/NovelMapper.dart';
import '../../../shared/data/mappers/NovelStorageMapper.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../HomePage.dart';
import '../services/HomeService.dart';
import 'HomeRepository.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(this._service, this._storage);
  final HomeService _service;
  final KeyValueStorage _storage;
  final Map<String, int> _cacheGenerations = {};

  String _cacheKey(String? topic) => 'home_cache_${topic ?? 'all'}';

  @override
  Future<HomePage> getPopular({String? topic, String? nextUrl}) async {
    final generation = nextUrl == null
        ? _beginCacheGeneration(topic)
        : _cacheGeneration(topic);
    final HomePage page;
    try {
      page = await _getRemotePage(topic: topic, nextUrl: nextUrl);
    } catch (error, stackTrace) {
      if (nextUrl != null || !_isCurrentGeneration(topic, generation)) {
        rethrow;
      }
      final cached = await _getCachedPopular(topic: topic);
      if (cached == null) Error.throwWithStackTrace(error, stackTrace);
      return HomePage(novels: cached, isStale: true);
    }

    if (!_isCurrentGeneration(topic, generation)) return page;
    if (nextUrl == null) {
      await _cachePopular(page.novels, topic: topic);
    } else {
      final cached = await _getCachedPopular(topic: topic) ?? const <Novel>[];
      await _cachePopular([...cached, ...page.novels], topic: topic);
    }
    return page;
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

  Future<HomePage> _getRemotePage({String? topic, String? nextUrl}) async {
    final page = await _service.getPopular(topic: topic, nextUrl: nextUrl);
    return HomePage(
      novels: page.results.map(NovelMapper.toEntity).toList(growable: false),
      nextUrl: page.nextUrl,
    );
  }

  Future<List<Novel>?> _getCachedPopular({String? topic}) async {
    final json = await _storage.readString(_cacheKey(topic));
    if (json == null) return null;
    try {
      final decoded = jsonDecode(json) as List;
      return decoded
          .whereType<Map>()
          .map(
            (item) => NovelStorageMapper.fromMap(item.cast<String, Object?>()),
          )
          .toList(growable: false);
    } on FormatException {
      return null;
    }
  }

  Future<void> _cachePopular(List<Novel> novels, {String? topic}) =>
      _storage.writeString(
        _cacheKey(topic),
        jsonEncode(novels.map(NovelStorageMapper.toMap).toList()),
      );
}
