import '../domain/entities/Novel.dart';

abstract interface class GetNovelUseCase {
  Future<Novel> call(int id);
}
