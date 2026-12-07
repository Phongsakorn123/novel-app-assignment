import '../../../shared/domain/entities/Novel.dart';

abstract interface class GetNovelDetailsUseCase {
  Future<Novel> call(int id);
}
