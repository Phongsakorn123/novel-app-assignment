abstract final class NovelDetailConstants {
  static const routePath = '/book/:id';
  static const legacyRoutePath = '/novel/:id';
  static const booksEndpoint = '/books';

  static String location(int id) => '/book/$id';
  static String apiPath(int id) => '$booksEndpoint/$id';
}
