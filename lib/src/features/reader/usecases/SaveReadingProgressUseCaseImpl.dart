import '../repositories/ReaderRepository.dart';
import 'SaveReadingProgressUseCase.dart';

class SaveReadingProgressUseCaseImpl implements SaveReadingProgressUseCase {
  const SaveReadingProgressUseCaseImpl(this.repository);

  final ReaderRepository repository;

  @override
  Future<void> call(int novelId, int chapter) =>
      repository.saveChapter(novelId, chapter);
}
