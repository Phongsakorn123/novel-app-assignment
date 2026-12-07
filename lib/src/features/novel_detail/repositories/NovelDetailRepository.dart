import '../../../shared/domain/entities/Novel.dart';

abstract interface class NovelDetailRepository {
  Future<Novel> getNovel(int id);
}
