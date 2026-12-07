import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/error/AppErrorHandler.dart';
import '../consts/Constants.dart';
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

  void selectTopic(SearchTopic topic) => _update(topic: topic);

  void setSort(SearchSort sort) => _update(sort: sort);

  void loadMore() {
    unawaited(search(more: true));
  }

  void _update({String? query, SearchTopic? topic, SearchSort? sort}) {
    _request++;
    _setState(
      _state.copyWith(
        query: query,
        sort: sort,
        topic: topic,
        items: const [],
        clearNext: true,
      ),
    );
    _timer?.cancel();
    _timer = Timer(SearchConstants.queryDebounce, () {
      unawaited(search());
    });
  }

  Future<void> search({bool more = false}) async {
    final current = _state;
    if (more && (current.nextUrl == null || current.loading)) return;
    if (!more) _timer?.cancel();
    final request = ++_request;
    _setState(current.copyWith(loading: true));

    try {
      final page = await _searchNovels(
        query: current.query,
        topic: current.topic.value,
        sort: current.sort.value,
        nextUrl: more ? current.nextUrl : null,
      );
      if (request != _request) return;
      final items = more ? [...current.items, ...page.novels] : page.novels;
      _setState(
        _state.copyWith(
          items: items,
          loading: false,
          nextUrl: page.nextUrl,
          clearNext: page.nextUrl == null,
          error: page.error,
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
          items: current.items,
          loading: false,
          error: SearchFailure.unavailable,
        ),
      );
    }
  }
}
