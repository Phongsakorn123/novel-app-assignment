import '../../../core/storage/interfaces/KeyValueStorage.dart';
import 'ReadingProgressService.dart';

class ReadingProgressServiceImpl implements ReadingProgressService {
  ReadingProgressServiceImpl(this.storage);

  final KeyValueStorage storage;

  @override
  Future<int> getChapter(int novelId) async =>
      int.tryParse(await storage.readString('progress.$novelId') ?? '') ?? 0;

  @override
  Future<void> saveChapter(int novelId, int chapter) =>
      storage.writeString('progress.$novelId', '$chapter');
}
