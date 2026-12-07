enum SearchTopic {
  all(null, []),
  romance('romance', ['romance', 'love stor']),
  mystery('mystery', ['mystery', 'detective', 'crime']),
  adventure('adventure', ['adventure']),
  fantasy('fantasy', ['fantasy', 'fairy tale', 'magic']);

  const SearchTopic(this.value, this.filterTerms);

  final String? value;
  final List<String> filterTerms;

  bool matchesSubject(String subject) {
    if (filterTerms.isEmpty) return true;
    final normalizedSubject = subject.toLowerCase();
    return filterTerms.any(normalizedSubject.contains);
  }
}
