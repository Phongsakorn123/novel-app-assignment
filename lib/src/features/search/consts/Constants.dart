enum SearchTopic {
  all(null),
  romance('romance'),
  mystery('mystery'),
  adventure('adventure'),
  fantasy('fantasy');

  const SearchTopic(this.value);

  final String? value;
}

enum SearchSort {
  popular('popular'),
  ascending('ascending'),
  descending('descending');

  const SearchSort(this.value);

  final String value;
}

enum SearchFailure { unavailable, showingCachedResults }

abstract final class SearchConstants {
  static const booksEndpoint = '/books';
  static const queryParameter = 'search';
  static const topicParameter = 'topic';
  static const languageParameter = 'languages';
  static const apiLanguage = 'en';
  static const sortParameter = 'sort';
  static const queryDebounce = Duration(milliseconds: 350);
  static const loadMoreExtentThreshold = 280.0;
}
