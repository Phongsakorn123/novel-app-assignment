import '../../../shared/domain/entities/Novel.dart';

enum HomeGenre {
  all(null, []),
  romance('romance', ['romance', 'love stor']),
  mystery('mystery', ['mystery', 'detective', 'crime']),
  adventure('adventure', ['adventure']),
  fantasy('fantasy', ['fantasy', 'fairy tale', 'magic']),
  history('history', ['history', 'historical']);

  const HomeGenre(this.topic, this.terms);

  final String? topic;
  final List<String> terms;

  bool includes(Novel novel) =>
      this == HomeGenre.all ||
      novel.subjects.any(
        (subject) => terms.any(subject.toLowerCase().contains),
      );
}

abstract final class HomeConstants {
  static const routePath = '/';
  static const booksEndpoint = '/books';
  static const sortParameter = 'sort';
  static const popularSort = 'popular';
  static const languageParameter = 'languages';
  static const apiLanguage = 'en';
  static const topicParameter = 'topic';
  static const loadMoreExtentThreshold = 100.0;
  static const continueReadingLimit = 4;
}
