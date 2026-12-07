abstract interface class ReaderContentService {
  Future<String> load(int id, String? url);
}
