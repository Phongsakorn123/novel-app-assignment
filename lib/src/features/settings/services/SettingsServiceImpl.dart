import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../consts/Constants.dart';
import 'SettingsService.dart';

class SettingsServiceImpl implements SettingsService {
  SettingsServiceImpl(this._storage);

  final KeyValueStorage _storage;

  @override
  Future<String?> getThemeMode() =>
      _storage.readString(SettingsConstants.themeStorageKey);

  @override
  Future<void> saveThemeMode(String value) =>
      _storage.writeString(SettingsConstants.themeStorageKey, value);

  @override
  Future<String?> getLanguage() =>
      _storage.readString(SettingsConstants.languageStorageKey);

  @override
  Future<void> saveLanguage(String languageCode) =>
      _storage.writeString(SettingsConstants.languageStorageKey, languageCode);
}
