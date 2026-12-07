import '../HomePage.dart';

abstract interface class HomeRepository {
  Future<HomePage> getPopular({String? topic, String? nextUrl});
}
