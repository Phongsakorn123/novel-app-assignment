import 'dart:async';

import 'package:novel_app/src/features/search/models/SearchPageModel.dart';
import 'package:novel_app/src/features/search/repositories/SearchRepositoryImpl.dart';
import 'package:novel_app/src/features/search/usecases/SearchNovelsUseCaseImpl.dart';

import 'FakeSearchService.dart';
import 'MemoryStorage.dart';

class DeferredSearchUseCase extends SearchNovelsUseCaseImpl {
  DeferredSearchUseCase()
    : super(SearchRepositoryImpl(FakeSearchService(), MemoryStorage()));

  final responses = <Completer<SearchPageModel>>[];
  final requests =
      <({String query, String? topic, String sort, String? nextUrl})>[];

  @override
  Future<SearchPageModel> call({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  }) {
    requests.add((query: query, topic: topic, sort: sort, nextUrl: nextUrl));
    final response = Completer<SearchPageModel>();
    responses.add(response);
    return response.future;
  }
}
