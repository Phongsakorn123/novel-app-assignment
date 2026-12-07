import '../../../core/network/interfaces/ApiClientInterface.dart';
import '../../../shared/data/dtos/NovelPageDto.dart';
import '../consts/Constants.dart';
import 'HomeService.dart';

class HomeServiceImpl implements HomeService {
  HomeServiceImpl(this._apiClient);

  final ApiClientInterface _apiClient;

  @override
  Future<NovelPageDto> getPopular({String? topic, String? nextUrl}) async {
    final response = await _apiClient.get(
      nextUrl ?? HomeConstants.booksEndpoint,
      queryParameters: nextUrl == null
          ? {
              HomeConstants.sortParameter: HomeConstants.popularSort,
              HomeConstants.languageParameter: HomeConstants.apiLanguage,
              ...?topic == null ? null : {HomeConstants.topicParameter: topic},
            }
          : null,
    );
    if (response is! Map) {
      throw const FormatException('Invalid popular books response.');
    }
    return NovelPageDto.fromJson(response.cast<String, Object?>());
  }
}
