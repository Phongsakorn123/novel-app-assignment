import '../../../shared/data/dtos/NovelPageDto.dart';

abstract interface class HomeService {
  Future<NovelPageDto> getPopular({String? topic, String? nextUrl});
}
