class NovelDto {
  const NovelDto({
    required this.id,
    required this.title,
    required this.authors,
    required this.subjects,
    required this.languages,
    required this.downloadCount,
    this.coverUrl,
    this.textUrl,
    this.description,
  });

  final int id;
  final String title;
  final List<String> authors;
  final List<String> subjects;
  final List<String> languages;
  final int downloadCount;
  final String? coverUrl;
  final String? textUrl;
  final String? description;

  factory NovelDto.fromJson(Map<String, Object?> json) {
    final formats = (json['formats'] as Map?)?.cast<String, Object?>() ?? {};
    final authors = (json['authors'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => item['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
    final subjects = (json['subjects'] as List? ?? const [])
        .map((item) => item.toString())
        .toList(growable: false);
    final languages = (json['languages'] as List? ?? const [])
        .map((item) => item.toString())
        .toList(growable: false);
    final textFormat = formats.entries
        .where((entry) => entry.key.startsWith('text/plain'))
        .firstOrNull;
    final summaries = json['summaries'] as List? ?? const [];
    return NovelDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?)?.trim().isNotEmpty == true
          ? (json['title'] as String).trim()
          : 'Untitled book',
      authors: authors,
      subjects: subjects,
      languages: languages,
      downloadCount: (json['download_count'] as num?)?.toInt() ?? 0,
      coverUrl: formats['image/jpeg'] as String?,
      textUrl: textFormat?.value as String?,
      description: summaries.isEmpty ? null : summaries.first.toString(),
    );
  }
}
