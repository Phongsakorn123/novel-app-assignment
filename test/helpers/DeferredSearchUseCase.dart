import 'dart:async';

import 'package:novel_app/src/features/search/usecases/SearchNovelsUseCase.dart';
import 'package:novel_app/src/features/search/SearchPage.dart';

class DeferredSearchUseCase implements SearchNovelsUseCase {
  final responses = <Completer<SearchPage>>[];

  @override
  Future<SearchPage> call({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  }) {
    final response = Completer<SearchPage>();
    responses.add(response);
    return response.future;
  }
}
