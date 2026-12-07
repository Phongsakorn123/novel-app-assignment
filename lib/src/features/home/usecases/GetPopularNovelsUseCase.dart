import '../models/HomePageModel.dart';

abstract interface class GetPopularNovelsUseCase {
  Future<HomePageModel> call({String? topic, String? nextUrl});
}
