import '../HomePage.dart';

abstract interface class GetPopularNovelsUseCase {
  Future<HomePage> call({String? topic, String? nextUrl});
}
