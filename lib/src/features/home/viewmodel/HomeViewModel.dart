import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/error/AppErrorHandler.dart';
import '../../../core/error/AppException.dart';
import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../../../shared/data/mappers/NovelStorageMapper.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../HomePage.dart';
import '../usecases/GetPopularNovelsUseCase.dart';
import '../consts/Constants.dart';
import 'HomeCollection.dart';
import 'HomeState.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(
    this._getPopularNovels,
    this._errorHandler, {
    required this.shelf,
    this.storage,
  });

  final GetPopularNovelsUseCase _getPopularNovels;
  final AppErrorHandler _errorHandler;
  final List<Novel> shelf;
  final KeyValueStorage? storage;

  HomeState _state = const HomeState();
  List<Novel> _recentlyRead = const [];
  final Map<int, double> _readingProgress = {};
  bool _isLoadingRecentReadings = false;
  bool _hasLoadedRecentReadings = false;

  HomeState get state => _state;
  List<HomeGenre> get genres => HomeGenre.values;
  List<Novel> get continueReadingBooks =>
      storage == null ? shelf : _recentlyRead;
  bool get isLoadingRecentReadings =>
      storage != null && _isLoadingRecentReadings && !_hasLoadedRecentReadings;
  Map<int, double> get readingProgress => Map.unmodifiable(_readingProgress);

  int _requestGeneration = 0;
  bool _disposed = false;
  final List<Novel> _loadedNovels = [];
  String? _nextUrl;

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
    final recentReadStorage = storage;
    if (recentReadStorage == null) return;
    if (_isLoadingRecentReadings) return;

    _isLoadingRecentReadings = true;
    if (!_hasLoadedRecentReadings && !_disposed) notifyListeners();

    try {
      final raw = await recentReadStorage.readString('reader.recent');
      if (_disposed) return;

      if (raw == null) {
        _recentlyRead = const [];
        _readingProgress.clear();
      } else {
        final entries = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
        final novels = <Novel>[];
        final progress = <int, double>{};
        for (final entry in entries) {
          final novelMap = Map<String, Object?>.from(entry['novel'] as Map);
          final novel = NovelStorageMapper.fromMap(novelMap);
          novels.add(novel);
          final total = (entry['totalChapters'] as num?)?.toInt() ?? 0;
          final chapter = (entry['chapter'] as num?)?.toInt() ?? 0;
          progress[novel.id] = total == 0
              ? 0
              : ((chapter + 1) / total).clamp(0, 1).toDouble();
        }
        _recentlyRead = novels;
        _readingProgress
          ..clear()
          ..addAll(progress);
      }
    } catch (error, stackTrace) {
      _errorHandler.handle(
        error,
        stackTrace,
        operation: 'Home.loadRecentReadings',
      );
      _recentlyRead = const [];
      _readingProgress.clear();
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

  void selectTopic(String? topic) {
    if (topic == _state.topic) return;
    final collection = _state.collection;
    _setState(
      HomeState(
        topic: topic,
        collection: collection == null
            ? null
            : _filterCollection(collection, topic),
        error: collection == null ? _state.error : null,
        isLoading: collection == null && _state.isLoading,
      ),
    );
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
    _setState(HomeState(topic: state.topic));
    return requestGeneration;
  }

  void _completeInitialLoad(HomePage page) {
    _loadedNovels.addAll(page.novels);
    _nextUrl = page.nextUrl;
    _setState(
      HomeState(
        topic: state.topic,
        collection: _filteredCollection(
          page.novels,
          topic: state.topic,
          isStale: page.isStale,
          hasMore: _nextUrl != null,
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
    if (nextUrl == null) {
      _restoreCollectionAfterMissingNextUrl(collection);
      return;
    }

    try {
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
          _loadedNovels,
          topic: state.topic,
          isStale: collection.isStale,
        ),
        isLoading: false,
      ),
    );
  }

  void _completeLoadMore(HomePage page, bool isStale) {
    _loadedNovels.addAll(page.novels);
    _nextUrl = page.nextUrl;
    _setState(
      HomeState(
        topic: state.topic,
        collection: _filteredCollection(
          _loadedNovels,
          topic: state.topic,
          isStale: isStale,
          hasMore: _nextUrl != null,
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
          _loadedNovels,
          topic: state.topic,
          isStale: isStale,
          hasMore: true,
          loadMoreFailed: true,
        ),
        isLoading: false,
      ),
    );
  }

  HomeCollection _filterCollection(HomeCollection collection, String? topic) =>
      _filteredCollection(
        _loadedNovels,
        topic: topic,
        isStale: collection.isStale,
        hasMore: collection.hasMore,
        isLoadingMore: collection.isLoadingMore,
        loadMoreFailed: collection.loadMoreFailed,
      );

  HomeCollection _filteredCollection(
    List<Novel> novels, {
    required String? topic,
    bool isStale = false,
    bool hasMore = false,
    bool isLoadingMore = false,
    bool loadMoreFailed = false,
  }) => HomeCollection(
    _filterNovels(novels, topic),
    isStale: isStale,
    hasMore: hasMore,
    isLoadingMore: isLoadingMore,
    loadMoreFailed: loadMoreFailed,
  );

  List<Novel> _filterNovels(List<Novel> novels, String? topic) {
    if (topic == null) return List.unmodifiable(novels);
    final terms = HomeConstants.topicFilterTerms[topic] ?? const <String>[];
    return novels
        .where(
          (novel) => novel.subjects.any((subject) {
            final normalizedSubject = subject.toLowerCase();
            return terms.any(normalizedSubject.contains);
          }),
        )
        .toList(growable: false);
  }
}
