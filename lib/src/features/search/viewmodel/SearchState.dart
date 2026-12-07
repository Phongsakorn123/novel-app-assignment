import '../../../shared/domain/entities/Novel.dart';
import '../models/SearchFailure.dart';
import '../models/SearchSort.dart';
import '../models/SearchTopic.dart';

class SearchState {
  const SearchState({
    this.query = '',
    this.sort = SearchSort.popular,
    this.topic = SearchTopic.all,
    this.items = const [],
    this.loading = false,
    this.loadingMore = false,
    this.hasSearched = false,
    this.error,
    this.nextUrl,
  });

  final String query;
  final SearchSort sort;
  final SearchTopic topic;
  final SearchFailure? error;
  final List<Novel> items;
  final bool loading;
  final bool loadingMore;
  final bool hasSearched;
  final String? nextUrl;

  SearchState copyWith({
    String? query,
    SearchSort? sort,
    SearchTopic? topic,
    List<Novel>? items,
    bool? loading,
    bool? loadingMore,
    bool? hasSearched,
    SearchFailure? error,
    bool clearError = false,
    String? nextUrl,
    bool clearNext = false,
  }) => SearchState(
    query: query ?? this.query,
    sort: sort ?? this.sort,
    topic: topic ?? this.topic,
    items: items ?? this.items,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    hasSearched: hasSearched ?? this.hasSearched,
    error: error ?? (clearError ? null : this.error),
    nextUrl: clearNext ? null : (nextUrl ?? this.nextUrl),
  );
}
