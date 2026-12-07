import 'package:novel_app/src/features/home/services/HomeService.dart';
import 'package:novel_app/src/shared/data/dtos/NovelDto.dart';
import 'package:novel_app/src/shared/data/dtos/NovelPageDto.dart';

class FakeHomeService implements HomeService {
  FakeHomeService({this.error, this.firstPageNextUrl, this.nextPageResults});

  final Object? error;
  final String? firstPageNextUrl;
  final List<NovelDto>? nextPageResults;

  @override
  Future<NovelPageDto> getPopular({String? topic, String? nextUrl}) async {
    if (error != null) throw error!;
    return NovelPageDto(
      results: nextUrl == null
          ? [_firstNovel]
          : nextPageResults ?? [_firstNovel],
      nextUrl: nextUrl == null ? firstPageNextUrl : null,
    );
  }

  static final _firstNovel = NovelDto(
    id: 1342,
    title: 'Pride and Prejudice',
    authors: const ['Jane Austen'],
    subjects: const ['Romance'],
    languages: const ['en'],
    downloadCount: 120,
    textUrl: 'https://example.test/book.txt',
  );
}
