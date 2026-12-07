import 'package:flutter/foundation.dart';

import '../../../core/error/AppErrorHandler.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../../../shared/usecases/GetNovelUseCase.dart';

class NovelDetailViewModel extends ChangeNotifier {
  NovelDetailViewModel(
    this._getNovel,
    this._errorHandler, {
    Novel? initialNovel,
  }) : _novel = initialNovel;

  final GetNovelUseCase _getNovel;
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
