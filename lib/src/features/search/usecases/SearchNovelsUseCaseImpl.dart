import '../repositories/SearchRepository.dart';
import '../SearchPage.dart';
import 'SearchNovelsUseCase.dart';

class SearchNovelsUseCaseImpl implements SearchNovelsUseCase {
  SearchNovelsUseCaseImpl(this._repository);

  final SearchRepository _repository;

  @override
  Future<SearchPage> call({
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
