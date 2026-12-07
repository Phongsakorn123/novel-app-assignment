import 'package:flutter/foundation.dart';

import '../../../core/storage/interfaces/KeyValueStorage.dart';
import '../consts/Constants.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._storage);

  final KeyValueStorage _storage;
  AppThemeMode _state = AppThemeMode.system;
  int _changeVersion = 0;

  AppThemeMode get state => _state;

  Future<void> load() => _load();

  Future<void> _load() async {
    final version = _changeVersion;
    final storedValue = await _storage.readString(
      SettingsConstants.themeStorageKey,
    );
    if (version != _changeVersion) return;
    _state = AppThemeMode.fromStorage(storedValue);
    notifyListeners();
  }

  Future<void> set(AppThemeMode mode) async {
    _changeVersion++;
    _state = mode;
    notifyListeners();
    await _storage.writeString(
      SettingsConstants.themeStorageKey,
      '${mode.storageValue}',
    );
  }
}
