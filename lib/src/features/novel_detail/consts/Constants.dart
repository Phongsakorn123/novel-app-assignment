abstract final class NovelDetailConstants {
  static const routePath = '/book/:id';
  static const legacyRoutePath = '/novel/:id';

  static String location(int id) => '/book/$id';
}
