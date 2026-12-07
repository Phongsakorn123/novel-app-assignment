import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../features/bookshelf/viewmodel/BookshelfViewModel.dart';
import '../features/settings/models/AppThemeMode.dart';
import '../features/settings/viewmodel/SettingsViewModel.dart';
import 'di/AppDependencies.dart';
import 'localization/AppLocalization.dart';
import 'localization/AppLocalizationDelegate.dart';
import 'router/AppRouter.dart';
import 'theme/AppTheme.dart';
import '../features/settings/viewmodel/AppLanguageViewModel.dart';

class NovelApp extends StatefulWidget {
  const NovelApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<NovelApp> createState() => NovelAppState();
}

class NovelAppState extends State<NovelApp> {
  late final AppLanguageViewModel _languageViewModel = AppLanguageViewModel(
    widget.dependencies.manageSettings,
  );
  late final SettingsViewModel _settingsViewModel = SettingsViewModel(
    widget.dependencies.manageSettings,
  );
  late final BookshelfViewModel _bookshelfViewModel = BookshelfViewModel(
    widget.dependencies.manageBookshelf,
    widget.dependencies.appErrorHandler,
  );
  late final _router = createAppRouter(
    dependencies: widget.dependencies,
    bookshelf: _bookshelfViewModel,
    settingsViewModel: _settingsViewModel,
    languageViewModel: _languageViewModel,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_languageViewModel.load());
    unawaited(_settingsViewModel.load());
    unawaited(_bookshelfViewModel.load());
  }

  @override
  void dispose() {
    _router.dispose();
    _bookshelfViewModel.dispose();
    _settingsViewModel.dispose();
    _languageViewModel.dispose();
    widget.dependencies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_settingsViewModel, _languageViewModel]),
    builder: (context, _) => MaterialApp.router(
      onGenerateTitle: (context) => AppLocalization.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (_settingsViewModel.state) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      locale: Locale(_languageViewModel.languageCode),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalization.supportedLocales,
      routerConfig: _router,
    ),
  );
}
