import '../repositories/ReaderRepository.dart';
import 'LoadBookTextUseCase.dart';

class LoadBookTextUseCaseImpl implements LoadBookTextUseCase {
  const LoadBookTextUseCaseImpl(this.repository);

  final ReaderRepository repository;

  @override
  Future<String> call(int id, String? url) => repository.load(id, url);
}
