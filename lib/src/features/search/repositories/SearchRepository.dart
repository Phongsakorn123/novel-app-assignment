import '../models/SearchPageModel.dart';

abstract interface class SearchRepository {
  Future<SearchPageModel> search({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  });
}
