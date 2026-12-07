abstract interface class ApiClientInterface {
  Future<Object?> get(String path, {Map<String, Object?>? queryParameters});
  Future<String> getText(
    String url, {
    void Function(int received, int total)? onReceiveProgress,
  });
}
