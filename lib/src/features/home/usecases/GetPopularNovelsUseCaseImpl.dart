import '../models/HomePageModel.dart';
import '../repositories/HomeRepository.dart';
import 'GetPopularNovelsUseCase.dart';

class GetPopularNovelsUseCaseImpl implements GetPopularNovelsUseCase {
  GetPopularNovelsUseCaseImpl(this._repository);

  final HomeRepository _repository;

  @override
  Future<HomePageModel> call({String? topic, String? nextUrl}) =>
      _repository.getPopular(topic: topic, nextUrl: nextUrl);
}
