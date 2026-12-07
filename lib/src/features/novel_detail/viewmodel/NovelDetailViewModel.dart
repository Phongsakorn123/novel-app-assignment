import 'package:flutter/foundation.dart';

import '../../../core/error/AppErrorHandler.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../../home/usecases/GetPopularNovelsUseCase.dart';
import '../usecases/GetNovelDetailsUseCase.dart';

class NovelDetailViewModel extends ChangeNotifier {
  NovelDetailViewModel(
    this._getNovelDetails,
    this._getPopularNovels,
    this._errorHandler, {
    Novel? initialNovel,
  }) : _novel = initialNovel;

  final GetNovelDetailsUseCase _getNovelDetails;
  final GetPopularNovelsUseCase _getPopularNovels;
  final AppErrorHandler _errorHandler;

  Novel? _novel;
  Novel? get novel => _novel;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasError = false;
  bool get hasError => _hasError;

  int _request = 0;
  bool _disposed = false;

  Future<void> load(int id) async {
    final request = ++_request;
    final hasCachedNovel = _novel?.id == id;
    if (!hasCachedNovel) _novel = null;
    _isLoading = !hasCachedNovel;
    _hasError = false;
    _notify();

    try {
      final novel = await _getNovel(id);
      if (request != _request) return;
      _novel = novel;
    } catch (error, stackTrace) {
      if (request != _request) return;
      _errorHandler.handle(error, stackTrace, operation: 'NovelDetail.load');
      _hasError = _novel == null;
    }

    if (request != _request) return;
    _isLoading = false;
    _notify();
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

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _request++;
    super.dispose();
  }
}
