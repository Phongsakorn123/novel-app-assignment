import '../../../shared/domain/entities/Novel.dart';
import '../repositories/NovelDetailRepository.dart';
import 'GetNovelDetailsUseCase.dart';

class GetNovelDetailsUseCaseImpl implements GetNovelDetailsUseCase {
  GetNovelDetailsUseCaseImpl(this._repository);

  final NovelDetailRepository _repository;

  @override
  Future<Novel> call(int id) => _repository.getNovel(id);
}
