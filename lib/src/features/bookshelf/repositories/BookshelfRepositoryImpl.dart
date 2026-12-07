import 'BookshelfRepository.dart';
import '../services/BookshelfService.dart';
import '../../../shared/domain/entities/Novel.dart';

class BookshelfRepositoryImpl implements BookshelfRepository {
  BookshelfRepositoryImpl(this.service);
  final BookshelfService service;
  @override
  Future<List<Novel>> load() => service.load();
  @override
  Future<void> save(List<Novel> novels) => service.save(novels);
}
