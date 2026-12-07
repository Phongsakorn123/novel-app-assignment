import 'dart:async';

import 'package:novel_app/src/features/home/models/HomePageModel.dart';
import 'package:novel_app/src/features/home/usecases/GetPopularNovelsUseCase.dart';

class DeferredPopularNovelsUseCase implements GetPopularNovelsUseCase {
  final requestedTopics = <String?>[];
  final requests = <Completer<HomePageModel>>[];

  @override
  Future<HomePageModel> call({String? topic, String? nextUrl}) {
    requestedTopics.add(topic);
    final request = Completer<HomePageModel>();
    requests.add(request);
    return request.future;
  }
}
