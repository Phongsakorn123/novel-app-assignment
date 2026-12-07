import '../repositories/SearchRepository.dart';
import '../models/SearchPageModel.dart';
import 'SearchNovelsUseCase.dart';

class SearchNovelsUseCaseImpl implements SearchNovelsUseCase {
  SearchNovelsUseCaseImpl(this._repository);

  final SearchRepository _repository;

  @override
  Future<SearchPageModel> call({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  }) => _repository.search(
    query: query,
    topic: topic,
    sort: sort,
    nextUrl: nextUrl,
  );
}
