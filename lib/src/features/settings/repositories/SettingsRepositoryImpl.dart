import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../models/AppLanguage.dart';
import '../models/AppThemeMode.dart';
import '../consts/Constants.dart';
import 'SettingsRepository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._storage);

  final KeyValueStorage _storage;

  @override
  Future<AppThemeMode> getThemeMode() async => AppThemeMode.fromStorage(
    await _storage.readString(SettingsConstants.themeStorageKey),
  );

  @override
  Future<void> saveThemeMode(AppThemeMode mode) => _storage.writeString(
    SettingsConstants.themeStorageKey,
    '${mode.storageValue}',
  );

  @override
  Future<AppLanguage> getLanguage() async {
    final languageCode = await _storage.readString(
      SettingsConstants.languageStorageKey,
    );
    return AppLanguage.values.firstWhere(
      (language) => language.languageCode == languageCode,
      orElse: () => AppLanguage.english,
    );
  }

  @override
  Future<void> saveLanguage(AppLanguage language) => _storage.writeString(
    SettingsConstants.languageStorageKey,
    language.languageCode,
  );
}
