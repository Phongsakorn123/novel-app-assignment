import '../models/AppLanguage.dart';
import '../models/AppThemeMode.dart';
import '../repositories/SettingsRepository.dart';
import 'ManageSettingsUseCase.dart';

class ManageSettingsUseCaseImpl implements ManageSettingsUseCase {
  const ManageSettingsUseCaseImpl(this._repository);

  final SettingsRepository _repository;

  @override
  Future<AppThemeMode> getThemeMode() => _repository.getThemeMode();

  @override
  Future<void> setThemeMode(AppThemeMode mode) =>
      _repository.saveThemeMode(mode);

  @override
  Future<AppLanguage> getLanguage() => _repository.getLanguage();

  @override
  Future<void> setLanguage(AppLanguage language) =>
      _repository.saveLanguage(language);
}
