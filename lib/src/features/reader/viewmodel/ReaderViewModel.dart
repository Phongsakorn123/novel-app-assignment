import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'dart:convert';

import '../../../core/error/AppErrorHandler.dart';
import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../../../shared/data/mappers/NovelStorageMapper.dart';
import '../../bookshelf/viewmodel/BookshelfViewModel.dart';
import '../../home/usecases/GetPopularNovelsUseCase.dart';
import '../../novel_detail/usecases/GetNovelDetailsUseCase.dart';
import '../consts/Constants.dart';
import '../ChapterParser.dart';
import '../usecases/GetReadingProgressUseCase.dart';
import '../usecases/LoadBookTextUseCase.dart';
import '../usecases/SaveReadingProgressUseCase.dart';
import 'ReaderSession.dart';
import 'ReaderState.dart';
import 'ReaderSessionCache.dart';

class ReaderViewModel extends ChangeNotifier {
  factory ReaderViewModel({
    required LoadBookTextUseCase loadBookText,
    required GetNovelDetailsUseCase getNovelDetails,
    required GetPopularNovelsUseCase getPopularNovels,
    required GetReadingProgressUseCase getReadingProgress,
    required SaveReadingProgressUseCase saveReadingProgress,
    required BookshelfViewModel bookshelf,
    required KeyValueStorage storage,
    required AppErrorHandler errorHandler,
    required ReaderSessionCache sessionCache,
    Novel? initialNovel,
  }) => ReaderViewModel._(
    loadBookText,
    getNovelDetails,
    getPopularNovels,
    getReadingProgress,
    saveReadingProgress,
    bookshelf,
    storage,
    errorHandler,
    sessionCache,
    initialNovel,
  );

  ReaderViewModel._(
    this._loadBookText,
    this._getNovelDetails,
    this._getPopularNovels,
    this._getReadingProgress,
    this._saveReadingProgress,
    this._bookshelf,
    this._storage,
    this._errorHandler,
    this._sessionCache,
    this._initialNovel,
  );

  final LoadBookTextUseCase _loadBookText;
  final GetNovelDetailsUseCase _getNovelDetails;
  final GetPopularNovelsUseCase _getPopularNovels;
  final GetReadingProgressUseCase _getReadingProgress;
  final SaveReadingProgressUseCase _saveReadingProgress;
  final BookshelfViewModel _bookshelf;
  final KeyValueStorage _storage;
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
      for (final savedNovel in _bookshelf.books) {
        if (novel != null) break;
        if (savedNovel.id == novelId) {
          novel = savedNovel;
          break;
        }
      }
      novel ??= await _getNovel(novelId);
      _currentNovel = novel;
      double? lastPublishedProgress;
      final content = await _loadBookText(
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
      final encodedRanges = await compute(indexChapters, content);
      final chapters = [
        for (final range in encodedRanges)
          ChapterRange(
            start: range[0] as int,
            end: range[1] as int,
            title: range[2] as String?,
          ),
      ];
      if (chapters.isEmpty) throw StateError('The book contains no chapters.');
      _bookText = content;
      final savedChapter = await _getReadingProgress(novelId);
      final savedFontSize = double.tryParse(
        await _storage.readString(ReaderConstants.fontSizeStorageKey) ?? '',
      );
      final savedNightMode =
          await _storage.readString(ReaderConstants.nightModeStorageKey) ==
          'true';
      if (request != _request) return;
      _chapterCount = chapters.length;
      final chapter = savedChapter.clamp(0, chapters.length - 1);
      final chapterText = await compute(extractChapter, [
        content,
        chapters[chapter].start,
        chapters[chapter].end,
      ]);
      if (request != _request) return;
      _setState(
        ReaderState(
          loading: false,
          chapters: chapters,
          chapter: chapter,
          chapterText: chapterText,
          fontSize: savedFontSize ?? ReaderConstants.defaultFontSize,
          nightMode: savedNightMode,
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

  Future<Novel> _getNovel(int id) async {
    try {
      return await _getNovelDetails(id);
    } catch (_) {
      final page = await _getPopularNovels();
      for (final novel in page.novels) {
        if (novel.id == id) return novel;
      }
      throw StateError('Novel $id was not found in the popular list.');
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
        chapter: chapter,
      ),
    );
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (request != _chapterRequest || _disposed) return;
      final chapterText = await compute(extractChapter, [
        content,
        range.start,
        range.end,
      ]);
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
    await _saveReadingProgress(novelId, chapter);
    await _saveRecentProgress(chapter);
  }

  Future<void> _saveRecentProgress(int chapter) async {
    final novel = _currentNovel;
    if (novel == null || _chapterCount == 0) return;
    final raw = await _storage.readString('reader.recent');
    final List<Object?> recent = raw == null
        ? <Object?>[]
        : (jsonDecode(raw) as List<Object?>);
    recent.removeWhere((item) => (item as Map)['novelId'] == novel.id);
    recent.insert(0, {
      'novelId': novel.id,
      'novel': NovelStorageMapper.toMap(novel),
      'chapter': chapter,
      'totalChapters': _chapterCount,
    });
    await _storage.writeString(
      'reader.recent',
      jsonEncode(recent.take(20).toList()),
    );
  }

  Future<void> changeFont(double amount) async {
    final fontSize = (_state.fontSize + amount)
        .clamp(ReaderConstants.minimumFontSize, ReaderConstants.maximumFontSize)
        .toDouble();
    _setState(_state.copyWith(fontSize: fontSize));
    await _storage.writeString(ReaderConstants.fontSizeStorageKey, '$fontSize');
  }

  Future<void> toggleNightMode() async {
    final nightMode = !_state.nightMode;
    _setState(_state.copyWith(nightMode: nightMode));
    await _storage.writeString(
      ReaderConstants.nightModeStorageKey,
      '$nightMode',
    );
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
