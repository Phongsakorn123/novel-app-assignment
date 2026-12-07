import '../models/SearchPageModel.dart';

abstract interface class SearchNovelsUseCase {
  Future<SearchPageModel> call({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  });
}
