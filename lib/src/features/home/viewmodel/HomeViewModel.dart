import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/error/AppErrorHandler.dart';
import '../../../core/error/AppException.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../consts/Constants.dart';
import '../models/HomePageModel.dart';
import '../usecases/GetPopularNovelsUseCase.dart';
import '../../reader/usecases/ReaderUseCases.dart';
import 'HomeCollection.dart';
import 'HomeState.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(
    this._getPopularNovels,
    this._errorHandler, {
    required this.readerUseCases,
  });

  final GetPopularNovelsUseCase _getPopularNovels;
  final ReaderUseCases readerUseCases;
  final AppErrorHandler _errorHandler;

  HomeState _state = const HomeState();
  List<Novel> _recentlyRead = const [];
  final Map<int, double> _readingProgress = {};
  bool _isLoadingRecentReadings = false;
  bool _hasLoadedRecentReadings = false;

  HomeState get state => _state;
  List<HomeGenre> get genres => HomeGenre.values;
  List<Novel> get continueReadingBooks => _recentlyRead;
  bool get isLoadingRecentReadings =>
      _isLoadingRecentReadings && !_hasLoadedRecentReadings;
  Map<int, double> get readingProgress => Map.unmodifiable(_readingProgress);

  int _requestGeneration = 0;
  bool _disposed = false;
  final List<Novel> _loadedNovels = [];
  String? _nextUrl;
  bool _paginationKnown = true;

  @override
  void dispose() {
    _disposed = true;
    _requestGeneration++;
    super.dispose();
  }

  void load() {
    unawaited(_load());
    unawaited(loadRecentReadings());
  }

  Future<void> loadRecentReadings() async {
    if (_isLoadingRecentReadings) return;

    _isLoadingRecentReadings = true;
    if (!_hasLoadedRecentReadings && !_disposed) notifyListeners();

    try {
      final readings = await readerUseCases.getRecentReadings();
      if (_disposed) return;
      _recentlyRead = readings
          .map((reading) => reading.novel)
          .toList(growable: false);
      _readingProgress
        ..clear()
        ..addEntries(
          readings.map(
            (reading) => MapEntry(reading.novel.id, reading.progress),
          ),
        );
    } catch (error, stackTrace) {
      _errorHandler.handle(
        error,
        stackTrace,
        operation: 'Home.loadRecentReadings',
      );
    } finally {
      _isLoadingRecentReadings = false;
      _hasLoadedRecentReadings = true;
    }

    if (!_disposed) notifyListeners();
  }

  void _setState(HomeState value) {
    if (_disposed) return;
    _state = value;
    notifyListeners();
  }

  Future<void> selectTopic(String? topic) {
    if (topic == state.topic) return Future<void>.value();
    final collection = state.collection;
    _setState(
      HomeState(
        topic: topic,
        collection: collection == null
            ? null
            : _filteredCollection(
                topic: topic,
                isStale: collection.isStale,
                hasMore: collection.hasMore,
                isLoadingMore: collection.isLoadingMore,
                loadMoreFailed: collection.loadMoreFailed,
              ),
        error: collection == null ? state.error : null,
        isLoading: state.isLoading,
      ),
    );
    return Future<void>.value();
  }

  Future<void> refresh() => _load();

  Future<void> _load() async {
    final requestGeneration = _startInitialLoad();

    try {
      final page = await _getPopularNovels();
      if (!_isCurrentRequest(requestGeneration)) return;
      _completeInitialLoad(page);
    } catch (error, stackTrace) {
      if (!_isCurrentRequest(requestGeneration)) return;
      _failInitialLoad(
        _errorHandler.handle(error, stackTrace, operation: 'Home.load'),
      );
    }
  }

  int _startInitialLoad() {
    final requestGeneration = ++_requestGeneration;
    _loadedNovels.clear();
    _nextUrl = null;
    _paginationKnown = false;
    _setState(HomeState(topic: state.topic));
    return requestGeneration;
  }

  void _completeInitialLoad(HomePageModel page) {
    _loadedNovels
      ..clear()
      ..addAll(page.novels);
    _nextUrl = page.nextUrl;
    _paginationKnown = page.paginationKnown;
    _setState(
      HomeState(
        topic: state.topic,
        collection: _filteredCollection(
          topic: state.topic,
          isStale: page.isStale,
          hasMore: _nextUrl != null || !_paginationKnown,
        ),
        isLoading: false,
      ),
    );
  }

  void _failInitialLoad(AppException error) {
    _setState(HomeState(topic: state.topic, error: error, isLoading: false));
  }

  bool _isCurrentRequest(int requestGeneration) =>
      requestGeneration == _requestGeneration;

  bool _canLoadMore(HomeCollection collection) =>
      collection.hasMore && !collection.isLoadingMore;

  void _startLoadingMore(HomeCollection collection) {
    _setState(
      HomeState(
        topic: state.topic,
        collection: HomeCollection(
          collection.novels,
          isStale: collection.isStale,
          hasMore: true,
          isLoadingMore: true,
        ),
        isLoading: false,
      ),
    );
  }

  Future<void> loadMore() async {
    final collection = state.collection;
    if (collection == null || !_canLoadMore(collection)) return;

    final requestGeneration = _requestGeneration;
    _startLoadingMore(collection);

    final nextUrl = _nextUrl;
    if (nextUrl == null && _paginationKnown) {
      _restoreCollectionAfterMissingNextUrl(collection);
      return;
    }

    try {
      if (nextUrl == null && !_paginationKnown) {
        final firstPage = await _getPopularNovels();
        if (!_isCurrentRequest(requestGeneration)) return;
        if (firstPage.isStale || !firstPage.paginationKnown) {
          _failLoadMore(collection.isStale);
          return;
        }

        _loadedNovels
          ..clear()
          ..addAll(firstPage.novels);
        _nextUrl = firstPage.nextUrl;
        _paginationKnown = firstPage.paginationKnown;
        if (_nextUrl == null) {
          _setState(
            HomeState(
              topic: state.topic,
              collection: _filteredCollection(
                topic: state.topic,
                isStale: false,
                hasMore: false,
              ),
              isLoading: false,
            ),
          );
          return;
        }

        final nextPage = await _getPopularNovels(nextUrl: _nextUrl);
        if (!_isCurrentRequest(requestGeneration)) return;
        _completeLoadMore(nextPage, false);
        return;
      }

      final page = await _getPopularNovels(nextUrl: nextUrl);
      if (!_isCurrentRequest(requestGeneration)) return;
      _completeLoadMore(page, collection.isStale);
    } catch (error, stackTrace) {
      if (!_isCurrentRequest(requestGeneration)) return;
      _errorHandler.handle(error, stackTrace, operation: 'Home.loadMore');
      _failLoadMore(collection.isStale);
    }
  }

  void _restoreCollectionAfterMissingNextUrl(HomeCollection collection) {
    _setState(
      HomeState(
        topic: state.topic,
        collection: _filteredCollection(
          topic: state.topic,
          isStale: collection.isStale,
        ),
        isLoading: false,
      ),
    );
  }

  void _completeLoadMore(HomePageModel page, bool isStale) {
    _loadedNovels.addAll(page.novels);
    _nextUrl = page.nextUrl;
    _paginationKnown = page.paginationKnown;
    _setState(
      HomeState(
        topic: state.topic,
        collection: _filteredCollection(
          topic: state.topic,
          isStale: isStale,
          hasMore: _nextUrl != null || !_paginationKnown,
        ),
        isLoading: false,
      ),
    );
  }

  void _failLoadMore(bool isStale) {
    _setState(
      HomeState(
        topic: state.topic,
        collection: _filteredCollection(
          topic: state.topic,
          isStale: isStale,
          hasMore: true,
          loadMoreFailed: true,
        ),
        isLoading: false,
      ),
    );
  }

  HomeCollection _filteredCollection({
    required String? topic,
    bool isStale = false,
    bool hasMore = false,
    bool isLoadingMore = false,
    bool loadMoreFailed = false,
  }) {
    final selectedGenre = HomeGenre.values.firstWhere(
      (genre) => genre.topic == topic,
      orElse: () => HomeGenre.all,
    );
    return HomeCollection(
      List.unmodifiable(_loadedNovels.where(selectedGenre.includes)),
      isStale: isStale,
      hasMore: hasMore,
      isLoadingMore: isLoadingMore,
      loadMoreFailed: loadMoreFailed,
    );
  }
}
