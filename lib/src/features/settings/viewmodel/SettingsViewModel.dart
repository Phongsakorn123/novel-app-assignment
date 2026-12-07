import 'package:flutter/foundation.dart';

import '../models/AppThemeMode.dart';
import '../usecases/ManageSettingsUseCase.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._settings);

  final ManageSettingsUseCase _settings;
  AppThemeMode _state = AppThemeMode.system;
  int _changeVersion = 0;

  AppThemeMode get state => _state;

  Future<void> load() => _load();

  Future<void> _load() async {
    final version = _changeVersion;
    final mode = await _settings.getThemeMode();
    if (version != _changeVersion) return;
    _state = mode;
    notifyListeners();
  }

  Future<void> set(AppThemeMode mode) async {
    _changeVersion++;
    _state = mode;
    notifyListeners();
    await _settings.setThemeMode(mode);
  }
}
