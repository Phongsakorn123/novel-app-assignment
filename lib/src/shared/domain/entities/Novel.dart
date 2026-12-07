class Novel {
  const Novel({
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

  String get author => authors.isEmpty ? 'Unknown author' : authors.join(', ');
  String get language =>
      languages.isEmpty ? 'Unknown' : languages.first.toUpperCase();
  String get genre =>
      subjects.isEmpty ? 'Classic' : subjects.first.split(' -- ').first;
}
