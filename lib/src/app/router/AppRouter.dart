import 'package:go_router/go_router.dart';

import '../../features/bookshelf/viewmodel/BookshelfViewModel.dart';
import '../../features/home/consts/Constants.dart';
import '../../features/novel_detail/consts/Constants.dart';
import '../../features/novel_detail/ui/screens/NovelDetailScreen.dart';
import '../../features/novel_detail/viewmodel/NovelDetailViewModel.dart';
import '../../shared/domain/entities/Novel.dart';
import '../../features/reader/consts/Constants.dart';
import '../../features/reader/ui/screens/ReaderScreen.dart';
import '../../features/reader/viewmodel/ReaderViewModel.dart';
import '../di/AppDependencies.dart';
import 'AppRouteObserver.dart';
import '../localization/AppLanguageViewModel.dart';
import '../ui/MainShell.dart';
import '../../features/settings/viewmodel/SettingsViewModel.dart';

GoRouter createAppRouter({
  required AppDependencies dependencies,
  required BookshelfViewModel bookshelf,
  required SettingsViewModel settingsViewModel,
  required AppLanguageViewModel languageViewModel,
}) => GoRouter(
  initialLocation: HomeConstants.routePath,
  observers: [appRouteObserver],
  routes: [
    GoRoute(
      path: HomeConstants.routePath,
      builder: (context, state) => MainShell(
        dependencies: dependencies,
        bookshelf: bookshelf,
        settingsViewModel: settingsViewModel,
        languageViewModel: languageViewModel,
      ),
    ),
    GoRoute(
      path: NovelDetailConstants.routePath,
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        final initialNovel = state.extra is Novel ? state.extra as Novel : null;
        return NovelDetailScreen(
          id: id,
          viewModel: NovelDetailViewModel(
            dependencies.getNovelDetails,
            dependencies.getPopularNovels,
            dependencies.appErrorHandler,
            initialNovel: initialNovel,
          ),
          bookshelf: bookshelf,
        );
      },
    ),
    GoRoute(
      path: NovelDetailConstants.legacyRoutePath,
      redirect: (context, state) =>
          NovelDetailConstants.location(int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(
      path: ReaderConstants.routePath,
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        final initialNovel = state.extra is Novel ? state.extra as Novel : null;
        return ReaderScreen(
          id: id,
          viewModel: ReaderViewModel(
            loadBookText: dependencies.loadBookText,
            getNovelDetails: dependencies.getNovelDetails,
            getPopularNovels: dependencies.getPopularNovels,
            getReadingProgress: dependencies.getReadingProgress,
            saveReadingProgress: dependencies.saveReadingProgress,
            bookshelf: bookshelf,
            storage: dependencies.keyValueStorage,
            errorHandler: dependencies.appErrorHandler,
            sessionCache: dependencies.readerSessionCache,
            initialNovel: initialNovel,
          ),
        );
      },
    ),
  ],
);
