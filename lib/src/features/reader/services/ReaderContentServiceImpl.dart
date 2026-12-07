import '../../../core/network/interfaces/ApiClientInterface.dart';
import '../../../core/storage/interfaces/FileStorage.dart';
import 'ReaderContentService.dart';

class ReaderContentServiceImpl implements ReaderContentService {
  ReaderContentServiceImpl(this.api, this.files);

  final ApiClientInterface api;
  final FileStorage files;

  @override
  Future<String> load(int id, String? url) async {
    final cached = await files.readText('$id');
    if (cached != null && cached.isNotEmpty) return cached;
    if (url == null) throw StateError('This book has no readable text file.');
    final text = await api.getText(url);
    await files.writeText('$id', text);
    return text;
  }
}
