import '../../../shared/data/dtos/NovelDto.dart';

abstract interface class NovelDetailService {
  Future<NovelDto> getNovel(int id);
}
