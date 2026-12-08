import 'package:novel_app/src/features/home/usecases/GetPopularNovelsUseCase.dart';
import 'package:novel_app/src/features/home/models/HomePageModel.dart';
import 'package:novel_app/src/shared/domain/entities/Novel.dart';

class FakePopularNovelsUseCase implements GetPopularNovelsUseCase {
  FakePopularNovelsUseCase(
    this.novel, {
    this.nextPageUrl,
    this.nextPageNovel,
    this.isStale = false,
  });

  final Novel novel;
  final String? nextPageUrl;
  final Novel? nextPageNovel;
  final bool isStale;
  final requestedTopics = <String?>[];
  final requestedNextUrls = <String?>[];

  @override
  Future<HomePageModel> call({String? topic, String? nextUrl}) async {
    requestedTopics.add(topic);
    requestedNextUrls.add(nextUrl);
    return HomePageModel(
      novels: [if (nextUrl != null) nextPageNovel ?? novel else novel],
      nextUrl: nextUrl == null ? nextPageUrl : null,
      isStale: isStale,
    );
  }
}
