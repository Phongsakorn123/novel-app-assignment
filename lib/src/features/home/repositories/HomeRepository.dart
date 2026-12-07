import '../../../shared/repositories/NovelCacheLookup.dart';
import '../models/HomePageModel.dart';

abstract interface class HomeRepository implements NovelCacheLookup {
  Future<HomePageModel> getPopular({String? topic, String? nextUrl});
}
