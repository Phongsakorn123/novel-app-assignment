import '../../domain/entities/Novel.dart';
import '../dtos/NovelDto.dart';

abstract final class NovelMapper {
  static Novel toEntity(NovelDto dto) => Novel(
    id: dto.id,
    title: dto.title,
    authors: List.unmodifiable(dto.authors),
    subjects: List.unmodifiable(dto.subjects),
    languages: List.unmodifiable(dto.languages),
    downloadCount: dto.downloadCount,
    coverUrl: dto.coverUrl,
    textUrl: dto.textUrl,
    description: dto.description,
  );
}
