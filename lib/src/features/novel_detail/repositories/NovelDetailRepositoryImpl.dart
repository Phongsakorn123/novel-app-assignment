import '../../../shared/data/mappers/NovelMapper.dart';
import '../../../shared/domain/entities/Novel.dart';
import 'NovelDetailRepository.dart';
import '../services/NovelDetailService.dart';

class NovelDetailRepositoryImpl implements NovelDetailRepository {
  NovelDetailRepositoryImpl(this._service);
  final NovelDetailService _service;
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
      } finally {
        _pending.remove(id);
      }
    });
  }
}
