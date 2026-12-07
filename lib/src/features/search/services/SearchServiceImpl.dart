import '../../../core/network/interfaces/ApiClientInterface.dart';
import '../../../shared/data/dtos/NovelPageDto.dart';
import '../consts/Constants.dart';
import 'SearchService.dart';

class SearchServiceImpl implements SearchService {
  SearchServiceImpl(this._apiClient);

  final ApiClientInterface _apiClient;

  @override
  Future<NovelPageDto> search({
    required String query,
    String? topic,
    required String sort,
    String? nextUrl,
  }) async {
    final response = await _apiClient.get(
      nextUrl ?? SearchConstants.booksEndpoint,
      queryParameters: nextUrl == null
          ? {
              ...?query.trim().isEmpty
                  ? null
                  : {SearchConstants.queryParameter: query.trim()},
              ...?topic == null
                  ? null
                  : {SearchConstants.topicParameter: topic},
              SearchConstants.languageParameter: SearchConstants.apiLanguage,
              SearchConstants.sortParameter: sort,
            }
          : null,
    );
    if (response is! Map) {
      throw const FormatException('Invalid search response.');
    }
    return NovelPageDto.fromJson(response.cast<String, Object?>());
  }
}
