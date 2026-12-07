import '../models/AppLanguage.dart';
import '../models/AppThemeMode.dart';

abstract interface class ManageSettingsUseCase {
  Future<AppThemeMode> getThemeMode();
  Future<void> setThemeMode(AppThemeMode mode);
  Future<AppLanguage> getLanguage();
  Future<void> setLanguage(AppLanguage language);
}
