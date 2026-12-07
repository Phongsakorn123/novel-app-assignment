import '../../../shared/domain/entities/Novel.dart';

abstract interface class BookshelfService {
  Future<List<Novel>> load();
  Future<void> save(List<Novel> novels);
}
