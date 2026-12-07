import '../../../shared/domain/entities/Novel.dart';
import '../consts/Constants.dart';

class SearchState {
  const SearchState({
    this.query = '',
    this.sort = SearchSort.popular,
    this.topic = SearchTopic.all,
    this.items = const [],
    this.loading = false,
    this.error,
    this.nextUrl,
  });

  final String query;
  final SearchSort sort;
  final SearchTopic topic;
  final SearchFailure? error;
  final List<Novel> items;
  final bool loading;
  final String? nextUrl;

  SearchState copyWith({
    String? query,
    SearchSort? sort,
    SearchTopic? topic,
    List<Novel>? items,
    bool? loading,
    SearchFailure? error,
    String? nextUrl,
    bool clearNext = false,
  }) => SearchState(
    query: query ?? this.query,
    sort: sort ?? this.sort,
    topic: topic ?? this.topic,
    items: items ?? this.items,
    loading: loading ?? this.loading,
    error: error,
    nextUrl: clearNext ? null : (nextUrl ?? this.nextUrl),
  );
}
