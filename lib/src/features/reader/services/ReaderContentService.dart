abstract interface class ReaderContentService {
  Future<String> load(
    int id,
    String? url, {
    void Function(int received, int total)? onReceiveProgress,
  });
}
