enum HomeGenre {
  all(null),
  romance('romance'),
  mystery('mystery'),
  adventure('adventure'),
  fantasy('fantasy'),
  history('history');

  const HomeGenre(this.topic);

  final String? topic;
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
  static const topicFilterTerms = <String, List<String>>{
    'romance': ['romance', 'love stor'],
    'mystery': ['mystery', 'detective', 'crime'],
    'adventure': ['adventure'],
    'fantasy': ['fantasy', 'fairy tale', 'magic'],
    'history': ['history', 'historical'],
  };
}
