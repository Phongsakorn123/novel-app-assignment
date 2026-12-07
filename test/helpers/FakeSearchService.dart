import 'package:novel_app/src/features/search/services/SearchService.dart';
import 'package:novel_app/src/shared/data/dtos/NovelPageDto.dart';

class FakeSearchService implements SearchService {
  FakeSearchService({this.page, this.error});

  final NovelPageDto? page;
  final Object? error;

  @override
  Future<NovelPageDto> search({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  }) async {
    if (error case final error?) throw error;
    return page!;
  }
}
