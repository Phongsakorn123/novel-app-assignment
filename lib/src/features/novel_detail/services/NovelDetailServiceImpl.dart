import '../../../core/network/interfaces/ApiClientInterface.dart';
import '../../../shared/data/dtos/NovelDto.dart';
import '../consts/Constants.dart';
import 'NovelDetailService.dart';

class NovelDetailServiceImpl implements NovelDetailService {
  NovelDetailServiceImpl(this._apiClient);

  final ApiClientInterface _apiClient;

  @override
  Future<NovelDto> getNovel(int id) async {
    final response = await _apiClient.get(NovelDetailConstants.apiPath(id));
    if (response is! Map) {
      throw const FormatException('Invalid book detail response.');
    }
    return NovelDto.fromJson(response.cast<String, Object?>());
  }
}
