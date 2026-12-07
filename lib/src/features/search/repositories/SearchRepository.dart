import '../SearchPage.dart';

abstract interface class SearchRepository {
  Future<SearchPage> search({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  });
}
