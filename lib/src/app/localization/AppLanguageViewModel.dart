import 'package:material_ui/material_ui.dart';

import '../../core/storage/interfaces/KeyValueStorage.dart';

enum AppLanguage {
  english('en'),
  thai('th');

  const AppLanguage(this.languageCode);

  final String languageCode;

  Locale get locale => Locale(languageCode);
}

class AppLanguageViewModel extends ChangeNotifier {
  AppLanguageViewModel(this._storage);

  final KeyValueStorage _storage;
  AppLanguage _state = AppLanguage.english;
  int _changeVersion = 0;

  AppLanguage get state => _state;

  Future<void> load() async {
    final version = _changeVersion;
    final storedCode = await _storage.readString('app.language');
    if (version != _changeVersion) return;
    _state = AppLanguage.values.firstWhere(
      (language) => language.languageCode == storedCode,
      orElse: () => AppLanguage.english,
    );
    notifyListeners();
  }

  Future<void> set(AppLanguage language) async {
    _changeVersion++;
    _state = language;
    notifyListeners();
    await _storage.writeString('app.language', language.languageCode);
  }
}
