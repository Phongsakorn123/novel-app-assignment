import 'package:novel_app/src/shared/data/dtos/NovelDto.dart';
import 'package:novel_app/src/shared/services/NovelLookupService.dart';

class FakeNovelLookupService implements NovelLookupService {
  FakeNovelLookupService({this.novel, this.error});

  final NovelDto? novel;
  final Object? error;

  @override
  Future<NovelDto> getNovel(int id) async {
    if (error case final error?) throw error;
    return novel!;
  }
}
