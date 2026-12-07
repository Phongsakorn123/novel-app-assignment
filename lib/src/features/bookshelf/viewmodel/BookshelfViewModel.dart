import 'package:flutter/foundation.dart';

import '../../../core/error/AppErrorHandler.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../usecases/ManageBookshelfUseCase.dart';

class BookshelfViewModel extends ChangeNotifier {
  BookshelfViewModel(this._useCase, this._errorHandler);

  final ManageBookshelfUseCase _useCase;
  final AppErrorHandler _errorHandler;
  List<Novel> _books = const [];
  List<Novel> get books => _books;

  Future<void>? _loadFuture;
  bool _disposed = false;

  Future<void> load() => _load();

  Future<void> _load() => _loadFuture ??= _loadBooks();

  Future<void> _loadBooks() async {
    try {
      _books = await _useCase.load();
      if (!_disposed) notifyListeners();
    } catch (error, stackTrace) {
      _loadFuture = null;
      final exception = _errorHandler.handle(
        error,
        stackTrace,
        operation: 'Bookshelf.load',
      );
      Error.throwWithStackTrace(exception, stackTrace);
    }
  }

  Future<void> toggle(Novel novel) async {
    await _load();
    _books = await _useCase.toggle(novel, _books);
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
