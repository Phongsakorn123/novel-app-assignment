abstract interface class LoadBookTextUseCase {
  Future<String> call(int id, String? url);
}
