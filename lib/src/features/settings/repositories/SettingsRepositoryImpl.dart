import '../models/AppLanguage.dart';
import '../models/AppThemeMode.dart';
import '../services/SettingsService.dart';
import 'SettingsRepository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._service);

  final SettingsService _service;

  @override
  Future<AppThemeMode> getThemeMode() async =>
      AppThemeMode.fromStorage(await _service.getThemeMode());

  @override
  Future<void> saveThemeMode(AppThemeMode mode) =>
      _service.saveThemeMode('${mode.storageValue}');

  @override
  Future<AppLanguage> getLanguage() async {
    final languageCode = await _service.getLanguage();
    return AppLanguage.values.firstWhere(
      (language) => language.languageCode == languageCode,
      orElse: () => AppLanguage.english,
    );
  }

  @override
  Future<void> saveLanguage(AppLanguage language) =>
      _service.saveLanguage(language.languageCode);
}
