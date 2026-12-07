import 'package:shared_preferences/shared_preferences.dart';

import '../interfaces/KeyValueStorage.dart';

class SharedPreferencesStorage implements KeyValueStorage {
  SharedPreferencesStorage({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();
  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> readString(String key) => _preferences.getString(key);

  @override
  Future<void> writeString(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}
