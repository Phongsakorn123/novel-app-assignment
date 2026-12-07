abstract interface class LoadBookTextUseCase {
  Future<String> call(
    int id,
    String? url, {
    void Function(int received, int total)? onReceiveProgress,
  });
}
