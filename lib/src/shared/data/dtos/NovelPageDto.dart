import 'NovelDto.dart';

class NovelPageDto {
  const NovelPageDto({required this.results, this.nextUrl});

  final List<NovelDto> results;
  final String? nextUrl;

  factory NovelPageDto.fromJson(Map<String, Object?> json) => NovelPageDto(
    results: (json['results'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => NovelDto.fromJson(item.cast<String, Object?>()))
        .where((novel) => novel.id > 0)
        .toList(growable: false),
    nextUrl: json['next'] as String?,
  );
}
