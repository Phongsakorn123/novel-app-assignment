import '../domain/entities/Novel.dart';
import '../repositories/NovelRepository.dart';
import 'GetNovelUseCase.dart';

class GetNovelUseCaseImpl implements GetNovelUseCase {
  const GetNovelUseCaseImpl(this._repository);

  final NovelRepository _repository;

  @override
  Future<Novel> call(int id) => _repository.getNovel(id);
}
