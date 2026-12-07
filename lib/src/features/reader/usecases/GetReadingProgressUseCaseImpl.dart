import '../repositories/ReaderRepository.dart';
import 'GetReadingProgressUseCase.dart';

class GetReadingProgressUseCaseImpl implements GetReadingProgressUseCase {
  const GetReadingProgressUseCaseImpl(this.repository);

  final ReaderRepository repository;

  @override
  Future<int> call(int novelId) => repository.getChapter(novelId);
}
