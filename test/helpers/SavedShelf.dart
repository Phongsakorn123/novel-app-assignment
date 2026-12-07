import 'package:novel_app/src/features/bookshelf/usecases/ManageBookshelfUseCase.dart';
import 'package:novel_app/src/shared/domain/entities/Novel.dart';

class SavedShelf implements ManageBookshelfUseCase {
  SavedShelf(this.novel);

  final Novel novel;

  @override
  Future<List<Novel>> load() async => [novel];

  @override
  Future<List<Novel>> toggle(Novel novel, List<Novel> current) async =>
      current.where((item) => item.id != novel.id).toList();
}
