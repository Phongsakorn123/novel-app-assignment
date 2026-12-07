import '../../../shared/data/dtos/NovelPageDto.dart';

abstract interface class SearchService {
  Future<NovelPageDto> search({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  });
}
