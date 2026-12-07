import 'package:flutter_test/flutter_test.dart';
import 'package:novel_app/src/core/error/AppErrorHandler.dart';
import 'package:novel_app/src/core/error/AppException.dart';

import 'helpers/MemoryAppLogger.dart';

void main() {
  test('normalizes and reports unexpected errors', () {
    final logger = MemoryAppLogger();
    final errorHandler = AppErrorHandler(logger);
    final error = StateError('storage failed');
    final stackTrace = StackTrace.current;

    final exception = errorHandler.handle(
      error,
      stackTrace,
      operation: 'Bookshelf.load',
    );

    expect(exception.message, 'An unexpected error occurred.');
    expect(exception.cause, same(error));
    expect(logger.operations, ['Bookshelf.load']);
    expect(logger.errors, [error]);
    expect(logger.stackTraces, [stackTrace]);
  });

  test('does not re-report an already normalized exception', () {
    final logger = MemoryAppLogger();
    final errorHandler = AppErrorHandler(logger);
    const exception = AppException('No network connection is available.');

    expect(
      errorHandler.handle(
        exception,
        StackTrace.current,
        operation: 'Home.load',
      ),
      same(exception),
    );
    expect(logger.operations, isEmpty);
  });
}
