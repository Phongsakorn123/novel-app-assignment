import 'package:material_ui/material_ui.dart';

import 'MainShellState.dart';
import '../di/AppDependencies.dart';
import '../localization/AppLocalization.dart';
import '../../features/bookshelf/viewmodel/BookshelfViewModel.dart';
import '../../features/settings/viewmodel/SettingsViewModel.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.dependencies,
    required this.bookshelf,
    required this.settingsViewModel,
    required this.languageViewModel,
  });

  final AppDependencies dependencies;
  final BookshelfViewModel bookshelf;
  final SettingsViewModel settingsViewModel;
  final AppLanguageViewModel languageViewModel;

  @override
  State<MainShell> createState() => MainShellState();
}
