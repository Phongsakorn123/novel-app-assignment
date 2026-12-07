import 'dart:convert';

import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../../../shared/data/mappers/NovelStorageMapper.dart';
import '../../../shared/domain/entities/Novel.dart';
import '../consts/Constants.dart';
import 'BookshelfService.dart';

class BookshelfServiceImpl implements BookshelfService {
  BookshelfServiceImpl(this.storage);

  final KeyValueStorage storage;

  @override
  Future<List<Novel>> load() async {
    final raw = await storage.readString(BookshelfConstants.storageKey);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List)
          .whereType<Map>()
          .map(
            (entry) =>
                NovelStorageMapper.fromMap(entry.cast<String, Object?>()),
          )
          .toList();
    } on FormatException {
      return const [];
    }
  }

  @override
  Future<void> save(List<Novel> novels) => storage.writeString(
    BookshelfConstants.storageKey,
    jsonEncode(novels.map(NovelStorageMapper.toMap).toList()),
  );
}
