import 'package:novel_app/src/features/reader/models/RecentReadingModel.dart';
import 'package:novel_app/src/features/reader/usecases/ReaderUseCases.dart';

class FakeRecentReadingsUseCase implements ReaderUseCases {
  FakeRecentReadingsUseCase([this.readings = const []]);

  final List<RecentReadingModel> readings;
  int calls = 0;

  @override
  Future<List<RecentReadingModel>> getRecentReadings() async {
    calls++;
    return readings;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
