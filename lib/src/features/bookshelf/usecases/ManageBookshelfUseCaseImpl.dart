import '../../../shared/domain/entities/Novel.dart';
import '../repositories/BookshelfRepository.dart';
import 'ManageBookshelfUseCase.dart';

class ManageBookshelfUseCaseImpl implements ManageBookshelfUseCase {
  ManageBookshelfUseCaseImpl(this.repository);

  final BookshelfRepository repository;

  @override
  Future<List<Novel>> load() => repository.load();

  @override
  Future<List<Novel>> toggle(Novel novel, List<Novel> current) async {
    final next = [...current];
    final index = next.indexWhere((item) => item.id == novel.id);
    if (index >= 0) {
      next.removeAt(index);
    } else {
      next.insert(0, novel);
    }
    await repository.save(next);
    return next;
  }
}
