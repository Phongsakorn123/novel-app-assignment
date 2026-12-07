import '../../domain/entities/Novel.dart';

abstract final class NovelStorageMapper {
  static Novel fromMap(Map<String, Object?> map) => Novel(
    id: (map['id'] as num?)?.toInt() ?? 0,
    title: map['title'] as String? ?? 'Untitled book',
    authors: (map['authors'] as List? ?? const [])
        .map((e) => e.toString())
        .toList(growable: false),
    subjects: (map['subjects'] as List? ?? const [])
        .map((e) => e.toString())
        .toList(growable: false),
    languages: (map['languages'] as List? ?? const [])
        .map((e) => e.toString())
        .toList(growable: false),
    downloadCount: (map['downloadCount'] as num?)?.toInt() ?? 0,
    coverUrl: map['coverUrl'] as String?,
    textUrl: map['textUrl'] as String?,
    description: map['description'] as String?,
  );

  static Map<String, Object?> toMap(Novel novel) => {
    'id': novel.id,
    'title': novel.title,
    'authors': novel.authors,
    'subjects': novel.subjects,
    'languages': novel.languages,
    'downloadCount': novel.downloadCount,
    if (novel.coverUrl != null) 'coverUrl': novel.coverUrl,
    if (novel.textUrl != null) 'textUrl': novel.textUrl,
    if (novel.description != null) 'description': novel.description,
  };
}
