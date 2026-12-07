import 'package:material_ui/material_ui.dart';

import '../../features/bookshelf/ui/screens/BookshelfScreen.dart';
import '../../features/home/ui/screens/HomeScreen.dart';
import '../../features/search/ui/screens/SearchScreen.dart';
import '../../features/settings/ui/screens/SettingsScreen.dart';
import '../localization/AppLocalization.dart';
import 'MainShell.dart';

class MainShellState extends State<MainShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    final pages = [
      HomeScreen(
        useCase: widget.dependencies.getPopularNovels,
        errorHandler: widget.dependencies.appErrorHandler,
        shelf: widget.bookshelf.books,
        storage: widget.dependencies.keyValueStorage,
      ),
      SearchScreen(
        searchNovels: widget.dependencies.searchNovels,
        errorHandler: widget.dependencies.appErrorHandler,
      ),
      BookshelfScreen(viewModel: widget.bookshelf),
      SettingsScreen(
        settingsViewModel: widget.settingsViewModel,
        languageViewModel: widget.languageViewModel,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navigationHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search),
            label: l10n.navigationSearch,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bookmark_border),
            selectedIcon: const Icon(Icons.bookmark),
            label: l10n.navigationBookshelf,
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune),
            label: l10n.navigationSettings,
          ),
        ],
      ),
    );
  }
}
