import '../domain/entities/Novel.dart';

abstract interface class NovelRepository {
  Future<Novel> getNovel(int id);
}
