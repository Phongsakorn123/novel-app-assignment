enum AppThemeMode {
  system(0),
  light(1),
  dark(2);

  const AppThemeMode(this.storageValue);

  final int storageValue;

  static AppThemeMode fromStorage(String? value) {
    final modeValue = int.tryParse(value ?? '');
    return AppThemeMode.values.firstWhere(
      (mode) => mode.storageValue == modeValue,
      orElse: () => AppThemeMode.system,
    );
  }
}

abstract final class SettingsConstants {
  static const themeStorageKey = 'theme.mode';
}
