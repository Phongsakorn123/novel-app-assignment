import '../data/mappers/NovelMapper.dart';
import '../domain/entities/Novel.dart';
import '../services/NovelLookupService.dart';
import 'NovelCacheLookup.dart';
import 'NovelRepository.dart';

class NovelRepositoryImpl implements NovelRepository {
  NovelRepositoryImpl(this._service, this._cacheLookup);

  final NovelLookupService _service;
  final NovelCacheLookup _cacheLookup;
  final Map<int, Novel> _cache = {};
  final Map<int, Future<Novel>> _pending = {};

  @override
  Future<Novel> getNovel(int id) {
    final cached = _cache[id];
    if (cached != null) return Future.value(cached);

    return _pending.putIfAbsent(id, () async {
      try {
        final novel = NovelMapper.toEntity(await _service.getNovel(id));
        _cache[id] = novel;
        return novel;
      } catch (error, stackTrace) {
        final novel = await _cacheLookup.findCachedNovel(id);
        if (novel == null) Error.throwWithStackTrace(error, stackTrace);
        _cache[id] = novel;
        return novel;
      } finally {
        _pending.remove(id);
      }
    });
  }
}
