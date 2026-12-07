import '../../../shared/domain/entities/Novel.dart';

abstract interface class ManageBookshelfUseCase {
  Future<List<Novel>> load();
  Future<List<Novel>> toggle(Novel novel, List<Novel> current);
}
