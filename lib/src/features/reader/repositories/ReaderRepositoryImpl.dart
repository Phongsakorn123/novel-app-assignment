import 'ReaderRepository.dart';
import '../services/ReaderContentService.dart';
import '../services/ReadingProgressService.dart';

class ReaderRepositoryImpl implements ReaderRepository {
  const ReaderRepositoryImpl(this.service, this.progress);
  final ReaderContentService service;
  final ReadingProgressService progress;
  @override
  Future<String> load(int id, String? url) => service.load(id, url);
  @override
  Future<int> getChapter(int novelId) => progress.getChapter(novelId);
  @override
  Future<void> saveChapter(int novelId, int chapter) =>
      progress.saveChapter(novelId, chapter);
}
