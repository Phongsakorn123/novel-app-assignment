import 'package:flutter/widgets.dart';

import '../../../core/error/AppErrorHandler.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../../../shared/usecases/GetNovelUseCase.dart';
import '../models/ReaderFailure.dart';
import '../models/RecentReadingModel.dart';
import '../consts/Constants.dart';
import '../usecases/ReaderUseCases.dart';
import 'ReaderSession.dart';
import 'ReaderState.dart';
import 'ReaderSessionCache.dart';

class ReaderViewModel extends ChangeNotifier {
  factory ReaderViewModel({
    required ReaderUseCases useCases,
    required GetNovelUseCase getNovel,
    required AppErrorHandler errorHandler,
    required ReaderSessionCache sessionCache,
    Novel? initialNovel,
  }) => ReaderViewModel._(
    useCases,
    getNovel,
    errorHandler,
    sessionCache,
    initialNovel,
  );

  ReaderViewModel._(
    this._useCases,
    this._getNovel,
    this._errorHandler,
    this._sessionCache,
    this._initialNovel,
  );

  final ReaderUseCases _useCases;
  final GetNovelUseCase _getNovel;
  final AppErrorHandler _errorHandler;
  final ReaderSessionCache _sessionCache;
  final Novel? _initialNovel;

  ReaderState _state = const ReaderState();
  ReaderState get state => _state;

  int _request = 0;
  int _chapterRequest = 0;
  int? _novelId;
  Novel? _currentNovel;
  String? _bookText;
  int _chapterCount = 0;
  bool _disposed = false;

  Future<void> load(int novelId) async {
    final request = ++_request;
    _chapterRequest++;
    _novelId = novelId;
    final session = _sessionCache.get(novelId);
    if (session != null) {
      _currentNovel = session.novel;
      _bookText = session.bookText;
      _chapterCount = session.state.chapters.length;
      _setState(session.state);
      return;
    }
    _bookText = null;
    _setState(const ReaderState());

    try {
      Novel? novel = _initialNovel?.id == novelId ? _initialNovel : null;
      novel ??= await _getNovel(novelId);
      _currentNovel = novel;
      double? lastPublishedProgress;
      final content = await _useCases.loadBookText(
        novelId,
        novel.textUrl,
        onReceiveProgress: (received, total) {
          if (total <= 0) return;
          final progress = (received / total).clamp(0.0, 1.0);
          final previousProgress = lastPublishedProgress;
          if (previousProgress == null ||
              progress - previousProgress >= 0.03 ||
              progress == 1) {
            lastPublishedProgress = progress;
            _setState(ReaderState(downloadProgress: progress));
          }
        },
      );
      _setState(
        const ReaderState(downloadProgress: 1, preparingChapters: true),
      );
      final chapters = await _useCases.prepareChapters(content);
      if (chapters.isEmpty) throw StateError('The book contains no chapters.');
      _bookText = content;
      final savedChapter = await _useCases.getReadingProgress(novelId);
      final preferences = await _useCases.loadPreferences();
      if (request != _request) return;
      _chapterCount = chapters.length;
      final chapter = savedChapter.clamp(0, chapters.length - 1);
      final chapterText = await _useCases.extractChapterText(
        content,
        chapters[chapter],
      );
      if (request != _request) return;
      _setState(
        ReaderState(
          loading: false,
          chapters: chapters,
          chapter: chapter,
          chapterText: chapterText,
          fontSize: preferences.fontSize,
          nightMode: preferences.nightMode,
        ),
      );
      await _saveRecentProgress(chapter);
    } catch (error, stackTrace) {
      if (request != _request) return;
      _errorHandler.handle(error, stackTrace, operation: 'Reader.load');
      _setState(
        const ReaderState(
          loading: false,
          error: ReaderFailure.contentUnavailable,
        ),
      );
    }
  }

  Future<void> setChapter(int value) async {
    final content = _bookText;
    if (_state.chapters.isEmpty || _novelId == null || content == null) return;
    final chapter = value.clamp(0, _state.chapters.length - 1);
    if (chapter == _state.chapter || _state.loading) return;
    final request = ++_chapterRequest;
    final previousState = _state;
    final novelId = _novelId!;
    final range = previousState.chapters[chapter];
    _setState(
      previousState.copyWith(
        loading: true,
        preparingChapters: true,
        clearDownloadProgress: true,
        clearError: true,
      ),
    );
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (request != _chapterRequest || _disposed) return;
      final chapterText = await _useCases.extractChapterText(content, range);
      if (request != _chapterRequest || _disposed) return;
      _setState(
        _state.copyWith(
          loading: false,
          chapter: chapter,
          chapterText: chapterText,
          clearDownloadProgress: true,
          preparingChapters: false,
          clearError: true,
        ),
      );
    } catch (error, stackTrace) {
      if (request != _chapterRequest || _disposed) return;
      _errorHandler.handle(error, stackTrace, operation: 'Reader.loadChapter');
      _setState(
        ReaderState(
          loading: false,
          error: ReaderFailure.contentUnavailable,
          chapters: previousState.chapters,
          chapter: previousState.chapter,
          chapterText: previousState.chapterText,
          fontSize: previousState.fontSize,
          nightMode: previousState.nightMode,
        ),
      );
      return;
    }
    await _useCases.saveReadingProgress(novelId, chapter);
    await _saveRecentProgress(chapter);
  }

  Future<void> _saveRecentProgress(int chapter) async {
    final novel = _currentNovel;
    if (novel == null || _chapterCount == 0) return;
    await _useCases.saveRecentReading(
      RecentReadingModel(
        novel: novel,
        chapter: chapter,
        totalChapters: _chapterCount,
      ),
    );
  }

  Future<void> changeFont(double amount) async {
    final fontSize = (_state.fontSize + amount)
        .clamp(ReaderConstants.minimumFontSize, ReaderConstants.maximumFontSize)
        .toDouble();
    _setState(_state.copyWith(fontSize: fontSize));
    await _useCases.saveFontSize(fontSize);
  }

  Future<void> toggleNightMode() async {
    final nightMode = !_state.nightMode;
    _setState(_state.copyWith(nightMode: nightMode));
    await _useCases.saveNightMode(nightMode);
  }

  void _setState(ReaderState state) {
    if (_disposed) return;
    _state = state;
    final novel = _currentNovel;
    if (novel != null &&
        state.chapters.isNotEmpty &&
        !state.loading &&
        state.error == null) {
      _sessionCache.put(
        novel.id,
        ReaderSession(novel: novel, state: state, bookText: _bookText ?? ''),
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _request++;
    super.dispose();
  }
}
