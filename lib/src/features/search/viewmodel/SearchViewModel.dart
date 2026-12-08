import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/error/AppErrorHandler.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../consts/Constants.dart';
import '../models/SearchFailure.dart';
import '../models/SearchSort.dart';
import '../models/SearchTopic.dart';
import '../usecases/SearchNovelsUseCase.dart';
import 'SearchState.dart';

class SearchViewModel extends ChangeNotifier {
  SearchViewModel(this._searchNovels, this._errorHandler);

  final SearchNovelsUseCase _searchNovels;
  final AppErrorHandler _errorHandler;
  SearchState _state = const SearchState();
  SearchState get state => _state;

  int _request = 0;
  bool _disposed = false;
  bool _hasActivated = false;
  SearchSort _paginationSort = SearchSort.popular;
  SearchTopic _paginationTopic = SearchTopic.all;
  String _paginationQuery = '';
  final List<Novel> _loadedItems = [];
  final Map<int, Novel> _knownItems = {};
  Timer? _timer;

  @override
  void dispose() {
    _disposed = true;
    _request++;
    _timer?.cancel();
    super.dispose();
  }

  void _setState(SearchState state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  void setQuery(String query) => _update(query: query);

  void selectTopic(SearchTopic topic) {
    if (topic == _state.topic) return;
    final queryItems = _searchNovels.filterByQuery([
      ..._knownItems.values,
      ..._loadedItems,
    ], _state.query);
    _loadedItems
      ..clear()
      ..addAll(queryItems);
    _setState(
      _state.copyWith(
        topic: topic,
        items: _searchNovels.filterAndSortItems(
          queryItems,
          topic: topic,
          sort: _state.sort,
        ),
      ),
    );
  }

  void setSort(SearchSort sort) {
    if (sort == _state.sort) return;
    final queryItems = _searchNovels.filterByQuery([
      ..._knownItems.values,
      ..._loadedItems,
    ], _state.query);
    _loadedItems
      ..clear()
      ..addAll(queryItems);
    _setState(
      _state.copyWith(
        sort: sort,
        items: _searchNovels.filterAndSortItems(
          queryItems,
          topic: _state.topic,
          sort: sort,
        ),
      ),
    );
  }

  Future<void> activate() {
    if (_hasActivated) return Future<void>.value();
    _hasActivated = true;
    return search();
  }

  void loadMore() {
    unawaited(search(more: true));
  }

  void retry() {
    final canRetryMore =
        _state.error == SearchFailure.unavailable &&
        _state.items.isNotEmpty &&
        _state.nextUrl != null;
    unawaited(search(more: canRetryMore));
  }

  void _update({String? query}) {
    _request++;
    _timer?.cancel();
    _loadedItems.clear();

    _setState(
      _state.copyWith(
        query: query,
        items: const [],
        loading: true,
        loadingMore: false,
        hasSearched: false,
        clearError: true,
        clearNext: true,
      ),
    );
    _timer = Timer(SearchConstants.queryDebounce, () {
      unawaited(search());
    });
  }

  Future<void> search({bool more = false}) async {
    final current = _state;
    final normalizedQuery = _searchNovels.normalizeQuery(current.query);
    final refreshForFilters =
        more &&
        (_paginationQuery != normalizedQuery ||
            _paginationSort != current.sort ||
            _paginationTopic != current.topic);
    if (more &&
        ((current.nextUrl == null && !refreshForFilters) ||
            current.loading ||
            current.loadingMore)) {
      return;
    }
    if (!more) _timer?.cancel();

    final request = ++_request;
    final requestedQuery = current.query;
    final requestedSort = current.sort;
    final requestedTopic = current.topic;
    _setState(
      current.copyWith(
        loading: !more,
        loadingMore: more,
        clearError: true,
        clearNext: !more,
      ),
    );

    try {
      final page = await _searchNovels(
        query: requestedQuery,
        topic: requestedTopic.value,
        sort: requestedSort.value,
        nextUrl: more && !refreshForFilters ? current.nextUrl : null,
      );
      if (request != _request) return;

      for (final novel in page.novels) {
        _knownItems[novel.id] = novel;
      }
      final latest = _state;
      if (more) {
        final mergedItems = _searchNovels.mergeItems(_loadedItems, page.novels);
        _loadedItems
          ..clear()
          ..addAll(mergedItems);
      } else {
        _loadedItems
          ..clear()
          ..addAll(page.novels);
      }
      _paginationQuery = _searchNovels.normalizeQuery(requestedQuery);
      _paginationSort = requestedSort;
      _paginationTopic = requestedTopic;
      final items = _searchNovels.filterAndSortItems(
        _loadedItems,
        topic: latest.topic,
        sort: latest.sort,
      );
      _setState(
        latest.copyWith(
          items: items,
          loading: false,
          loadingMore: false,
          hasSearched: true,
          nextUrl: page.nextUrl,
          clearNext: page.nextUrl == null,
          error: page.error,
          clearError: page.error == null,
        ),
      );
    } catch (error, stackTrace) {
      if (request != _request) return;
      _errorHandler.handle(
        error,
        stackTrace,
        operation: more ? 'Search.loadMore' : 'Search.search',
      );
      _setState(
        _state.copyWith(
          loading: false,
          loadingMore: false,
          hasSearched: true,
          error: SearchFailure.unavailable,
        ),
      );
    }
  }
}
