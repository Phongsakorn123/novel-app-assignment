import 'package:material_ui/material_ui.dart';

import 'AppLocalization.dart';

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalization> {
  const AppLocalizationDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'th';

  @override
  Future<AppLocalization> load(Locale locale) => AppLocalization.load(locale);

  @override
  bool shouldReload(AppLocalizationDelegate old) => false;
}

const appLocalizationsDelegates = [
  AppLocalizationDelegate(),
  ...GlobalMaterialLocalizations.delegates,
];
