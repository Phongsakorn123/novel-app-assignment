import 'package:flutter_test/flutter_test.dart';
import 'package:novel_app/src/shared/data/dtos/NovelDto.dart';
import 'package:novel_app/src/shared/data/mappers/NovelMapper.dart';
import 'package:novel_app/src/shared/data/mappers/NovelStorageMapper.dart';

void main() {
  test('maps nullable Gutendex data safely into domain values', () {
    final dto = NovelDto.fromJson({
      'id': 12,
      'title': '  The Story  ',
      'authors': [
        {'name': 'A. Author'},
      ],
      'subjects': ['Adventure -- Fiction'],
      'languages': ['en'],
      'download_count': 52,
      'formats': {
        'image/jpeg': 'https://example.test/cover.jpg',
        'text/plain; charset=utf-8': 'https://example.test/book.txt',
      },
    });
    final novel = NovelMapper.toEntity(dto);
    expect(novel.title, 'The Story');
    expect(novel.author, 'A. Author');
    expect(novel.coverUrl, 'https://example.test/cover.jpg');
    expect(novel.textUrl, 'https://example.test/book.txt');
    expect(novel.downloadCount, 52);
  });

  test('missing API fields receive safe defaults', () {
    final novel = NovelMapper.toEntity(NovelDto.fromJson(const {'id': 3}));
    expect(novel.title, 'Untitled book');
    expect(novel.author, 'Unknown author');
    expect(novel.languages, isEmpty);
    expect(novel.textUrl, isNull);
  });

  test('novels round trip through local storage maps', () {
    final novel = NovelMapper.toEntity(
      NovelDto.fromJson(const {
        'id': 7,
        'title': 'Stored book',
        'authors': [
          {'name': 'Reader'},
        ],
      }),
    );
    final restored = NovelStorageMapper.fromMap(
      NovelStorageMapper.toMap(novel),
    );
    expect(restored.id, novel.id);
    expect(restored.title, novel.title);
    expect(restored.authors, novel.authors);
  });
}
