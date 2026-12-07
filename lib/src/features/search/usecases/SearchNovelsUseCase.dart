import '../../../shared/domain/entities/Novel.dart';
import '../models/SearchPageModel.dart';
import '../models/SearchSort.dart';
import '../models/SearchTopic.dart';

abstract interface class SearchNovelsUseCase {
  Future<SearchPageModel> call({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  });

  String normalizeQuery(String query);

  List<Novel> filterByQuery(List<Novel> items, String query);

  List<Novel> filterAndSortItems(
    List<Novel> items, {
    required SearchTopic topic,
    required SearchSort sort,
  });

  List<Novel> mergeItems(List<Novel> current, List<Novel> incoming);
}
