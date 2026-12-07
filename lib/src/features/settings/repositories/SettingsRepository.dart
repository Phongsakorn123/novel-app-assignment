import '../models/AppLanguage.dart';
import '../models/AppThemeMode.dart';

abstract interface class SettingsRepository {
  Future<AppThemeMode> getThemeMode();
  Future<void> saveThemeMode(AppThemeMode mode);
  Future<AppLanguage> getLanguage();
  Future<void> saveLanguage(AppLanguage language);
}
