import '../repositories/SearchRepository.dart';
import '../models/SearchPageModel.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../models/SearchSort.dart';
import '../models/SearchTopic.dart';
import 'SearchNovelsUseCase.dart';

class SearchNovelsUseCaseImpl implements SearchNovelsUseCase {
  SearchNovelsUseCaseImpl(this._repository);

  final SearchRepository _repository;

  @override
  Future<SearchPageModel> call({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  }) => _repository.search(
    query: query,
    topic: topic,
    sort: sort,
    nextUrl: nextUrl,
  );

  @override
  String normalizeQuery(String query) => query.trim().toLowerCase();

  @override
  List<Novel> filterByQuery(List<Novel> items, String query) {
    final normalizedQuery = normalizeQuery(query);
    final uniqueItems = <int, Novel>{for (final novel in items) novel.id: novel}
        .values;
    if (normalizedQuery.isEmpty) return List.unmodifiable(uniqueItems);
    return List.unmodifiable(
      uniqueItems.where((novel) {
        final searchableText = <String>[
          novel.title,
          ...novel.authors,
          ...novel.subjects,
          if (novel.description != null) novel.description!,
        ].join(' ').toLowerCase();
        return searchableText.contains(normalizedQuery);
      }),
    );
  }

  @override
  List<Novel> filterAndSortItems(
    List<Novel> items, {
    required SearchTopic topic,
    required SearchSort sort,
  }) {
    final filtered = topic == SearchTopic.all
        ? items
        : items
              .where((novel) => novel.subjects.any(topic.matchesSubject))
              .toList(growable: false);
    final sorted = [...filtered];
    sorted.sort((a, b) {
      final titleComparison = a.title.toLowerCase().compareTo(
        b.title.toLowerCase(),
      );
      return switch (sort) {
        SearchSort.popular =>
          b.downloadCount.compareTo(a.downloadCount) != 0
              ? b.downloadCount.compareTo(a.downloadCount)
              : titleComparison,
        SearchSort.ascending => titleComparison,
        SearchSort.descending => -titleComparison,
      };
    });
    return List.unmodifiable(sorted);
  }

  @override
  List<Novel> mergeItems(List<Novel> current, List<Novel> incoming) {
    final byId = <int, Novel>{for (final novel in current) novel.id: novel};
    for (final novel in incoming) {
      byId[novel.id] = novel;
    }
    return byId.values.toList(growable: false);
  }
}
