abstract interface class SaveReadingProgressUseCase {
  Future<void> call(int novelId, int chapter);
}
