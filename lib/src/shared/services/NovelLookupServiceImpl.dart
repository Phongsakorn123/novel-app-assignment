import '../../core/network/interfaces/ApiClientInterface.dart';
import '../data/dtos/NovelDto.dart';
import 'NovelLookupService.dart';

class NovelLookupServiceImpl implements NovelLookupService {
  NovelLookupServiceImpl(this._apiClient);

  final ApiClientInterface _apiClient;

  @override
  Future<NovelDto> getNovel(int id) async {
    final response = await _apiClient.get('/books/$id');
    if (response is! Map) {
      throw const FormatException('Invalid book detail response.');
    }
    return NovelDto.fromJson(response.cast<String, Object?>());
  }
}
