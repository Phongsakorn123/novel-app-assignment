import 'dart:async';

import 'package:novel_app/src/features/search/usecases/SearchNovelsUseCase.dart';
import 'package:novel_app/src/features/search/models/SearchPageModel.dart';

class DeferredSearchUseCase implements SearchNovelsUseCase {
  final responses = <Completer<SearchPageModel>>[];

  @override
  Future<SearchPageModel> call({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  }) {
    final response = Completer<SearchPageModel>();
    responses.add(response);
    return response.future;
  }
}
