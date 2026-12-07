abstract interface class SettingsService {
  Future<String?> getThemeMode();
  Future<void> saveThemeMode(String value);
  Future<String?> getLanguage();
  Future<void> saveLanguage(String languageCode);
}
