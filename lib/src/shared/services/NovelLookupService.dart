import '../data/dtos/NovelDto.dart';

abstract interface class NovelLookupService {
  Future<NovelDto> getNovel(int id);
}
