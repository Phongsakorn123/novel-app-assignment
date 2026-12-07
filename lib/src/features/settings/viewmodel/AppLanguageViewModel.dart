import 'package:flutter/foundation.dart';

import '../models/AppLanguage.dart';
import '../usecases/ManageSettingsUseCase.dart';

class AppLanguageViewModel extends ChangeNotifier {
  AppLanguageViewModel(this._settings);

  final ManageSettingsUseCase _settings;
  AppLanguage _state = AppLanguage.english;
  int _changeVersion = 0;

  AppLanguage get state => _state;
  String get languageCode => _state.languageCode;

  Future<void> load() async {
    final version = _changeVersion;
    final language = await _settings.getLanguage();
    if (version != _changeVersion) return;
    _state = language;
    notifyListeners();
  }

  Future<void> set(AppLanguage language) async {
    _changeVersion++;
    _state = language;
    notifyListeners();
    await _settings.setLanguage(language);
  }
}
