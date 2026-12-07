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
