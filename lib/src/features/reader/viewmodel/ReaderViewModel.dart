import 'package:flutter/foundation.dart';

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
import 'ReaderState.dart';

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
  }) => ReaderViewModel._(
    loadBookText,
    getNovelDetails,
    getPopularNovels,
    getReadingProgress,
    saveReadingProgress,
    bookshelf,
    storage,
    errorHandler,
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
  );

  final LoadBookTextUseCase _loadBookText;
  final GetNovelDetailsUseCase _getNovelDetails;
  final GetPopularNovelsUseCase _getPopularNovels;
  final GetReadingProgressUseCase _getReadingProgress;
  final SaveReadingProgressUseCase _saveReadingProgress;
  final BookshelfViewModel _bookshelf;
  final KeyValueStorage _storage;
  final AppErrorHandler _errorHandler;

  ReaderState _state = const ReaderState();
  ReaderState get state => _state;

  int _request = 0;
  int? _novelId;
  Novel? _currentNovel;
  int _chapterCount = 0;
  bool _disposed = false;

  Future<void> load(int novelId) async {
    final request = ++_request;
    _novelId = novelId;
    _setState(const ReaderState());

    try {
      Novel? novel;
      for (final savedNovel in _bookshelf.books) {
        if (savedNovel.id == novelId) {
          novel = savedNovel;
          break;
        }
      }
      novel ??= await _getNovel(novelId);
      _currentNovel = novel;
      final content = await _loadBookText(novelId, novel.textUrl);
      final chapters = await compute(splitChapters, content);
      if (chapters.isEmpty) throw StateError('The book contains no chapters.');
      final savedChapter = await _getReadingProgress(novelId);
      final savedFontSize = double.tryParse(
        await _storage.readString(ReaderConstants.fontSizeStorageKey) ?? '',
      );
      final savedNightMode =
          await _storage.readString(ReaderConstants.nightModeStorageKey) ==
          'true';
      if (request != _request) return;
      _chapterCount = chapters.length;
      _setState(
        ReaderState(
          loading: false,
          chapters: chapters,
          chapter: savedChapter.clamp(0, chapters.length - 1),
          fontSize: savedFontSize ?? ReaderConstants.defaultFontSize,
          nightMode: savedNightMode,
        ),
      );
      await _saveRecentProgress(savedChapter.clamp(0, chapters.length - 1));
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
    if (_state.chapters.isEmpty || _novelId == null) return;
    final chapter = value.clamp(0, _state.chapters.length - 1);
    _setState(_state.copyWith(chapter: chapter));
    await _saveReadingProgress(_novelId!, chapter);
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
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _request++;
    super.dispose();
  }
}
