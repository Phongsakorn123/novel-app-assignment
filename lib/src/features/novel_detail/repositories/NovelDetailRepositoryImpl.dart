import '../../../shared/data/mappers/NovelMapper.dart';
import '../../../shared/domain/entities/Novel.dart';
import 'NovelDetailRepository.dart';
import '../services/NovelDetailService.dart';

class NovelDetailRepositoryImpl implements NovelDetailRepository {
  NovelDetailRepositoryImpl(this._service);
  final NovelDetailService _service;

  @override
  Future<Novel> getNovel(int id) async =>
      NovelMapper.toEntity(await _service.getNovel(id));
}
