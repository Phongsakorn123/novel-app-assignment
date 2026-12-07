import '../domain/entities/Novel.dart';

abstract interface class NovelCacheLookup {
  Future<Novel?> findCachedNovel(int id);
}
