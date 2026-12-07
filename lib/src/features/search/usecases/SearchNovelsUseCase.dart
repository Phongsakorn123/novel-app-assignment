import '../SearchPage.dart';

abstract interface class SearchNovelsUseCase {
  Future<SearchPage> call({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  });
}
