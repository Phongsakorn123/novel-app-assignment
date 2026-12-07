import 'package:novel_app/src/features/home/usecases/GetPopularNovelsUseCase.dart';
import 'package:novel_app/src/features/home/HomePage.dart';
import 'package:novel_app/src/shared/domain/entities/Novel.dart';

class FakePopularNovelsUseCase implements GetPopularNovelsUseCase {
  FakePopularNovelsUseCase(this.novel);

  final Novel novel;
  final requestedTopics = <String?>[];

  @override
  Future<HomePage> call({String? topic, String? nextUrl}) async {
    requestedTopics.add(topic);
    return HomePage(novels: [novel]);
  }
}
