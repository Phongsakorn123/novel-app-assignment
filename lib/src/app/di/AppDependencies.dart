import '../../core/logging/AppLogger.dart';
import '../../core/logging/DebugAppLogger.dart';
import '../../core/error/AppErrorHandler.dart';
import '../../core/network/implementations/DioApiClient.dart';
import '../../core/network/interfaces/ApiClientInterface.dart';
import '../../core/storage/implementations/PathProviderFileStorage.dart';
import '../../core/storage/implementations/SharedPreferencesStorage.dart';
import '../../core/storage/interfaces/FileStorage.dart';
import '../../core/storage/interfaces/KeyValueStorage.dart';
import '../../features/bookshelf/repositories/BookshelfRepositoryImpl.dart';
import '../../features/bookshelf/services/BookshelfServiceImpl.dart';
import '../../features/bookshelf/usecases/ManageBookshelfUseCase.dart';
import '../../features/bookshelf/usecases/ManageBookshelfUseCaseImpl.dart';
import '../../features/home/repositories/HomeRepositoryImpl.dart';
import '../../features/home/services/HomeServiceImpl.dart';
import '../../features/home/usecases/GetPopularNovelsUseCase.dart';
import '../../features/home/usecases/GetPopularNovelsUseCaseImpl.dart';
import '../../features/home/viewmodel/HomeViewModel.dart';
import '../../features/reader/repositories/ReaderRepositoryImpl.dart';
import '../../features/reader/viewmodel/ReaderSessionCache.dart';
import '../../features/reader/services/ReaderServiceImpl.dart';
import '../../features/reader/usecases/ReaderUseCases.dart';
import '../../features/reader/usecases/ReaderUseCasesImpl.dart';
import '../../features/search/repositories/SearchRepositoryImpl.dart';
import '../../features/search/services/SearchServiceImpl.dart';
import '../../features/search/usecases/SearchNovelsUseCase.dart';
import '../../features/search/usecases/SearchNovelsUseCaseImpl.dart';
import '../../features/settings/repositories/SettingsRepositoryImpl.dart';
import '../../features/settings/services/SettingsServiceImpl.dart';
import '../../features/settings/usecases/ManageSettingsUseCase.dart';
import '../../features/settings/usecases/ManageSettingsUseCaseImpl.dart';
import '../../shared/repositories/NovelRepositoryImpl.dart';
import '../../shared/services/NovelLookupServiceImpl.dart';
import '../../shared/usecases/GetNovelUseCase.dart';
import '../../shared/usecases/GetNovelUseCaseImpl.dart';

class AppDependencies {
  AppDependencies() {
    appLogger = const DebugAppLogger();
    appErrorHandler = AppErrorHandler(appLogger);
    _dioApiClient = DioApiClient(errorHandler: appErrorHandler);
    apiClient = _dioApiClient;
    keyValueStorage = SharedPreferencesStorage();
    fileStorage = PathProviderFileStorage();

    final settingsRepository = SettingsRepositoryImpl(
      SettingsServiceImpl(keyValueStorage),
    );
    manageSettings = ManageSettingsUseCaseImpl(settingsRepository);

    final readerRepository = ReaderRepositoryImpl(
      ReaderServiceImpl(apiClient, fileStorage, keyValueStorage),
    );
    readerUseCases = ReaderUseCasesImpl(readerRepository);
    readerSessionCache = ReaderSessionCache(capacity: 1);

    final homeRepository = HomeRepositoryImpl(
      HomeServiceImpl(apiClient),
      keyValueStorage,
    );
    final novelRepository = NovelRepositoryImpl(
      NovelLookupServiceImpl(apiClient),
      homeRepository,
    );
    getNovel = GetNovelUseCaseImpl(novelRepository);
    getPopularNovels = GetPopularNovelsUseCaseImpl(homeRepository);
    homeViewModel = HomeViewModel(
      getPopularNovels,
      appErrorHandler,
      readerUseCases: readerUseCases,
    );

    final searchRepository = SearchRepositoryImpl(
      SearchServiceImpl(apiClient),
      keyValueStorage,
    );
    searchNovels = SearchNovelsUseCaseImpl(searchRepository);

    final bookshelfRepository = BookshelfRepositoryImpl(
      BookshelfServiceImpl(keyValueStorage),
    );
    manageBookshelf = ManageBookshelfUseCaseImpl(bookshelfRepository);
  }

  late final AppLogger appLogger;
  late final AppErrorHandler appErrorHandler;
  late final DioApiClient _dioApiClient;
  late final ApiClientInterface apiClient;
  late final KeyValueStorage keyValueStorage;
  late final FileStorage fileStorage;
  late final GetPopularNovelsUseCase getPopularNovels;
  late final HomeViewModel homeViewModel;
  late final GetNovelUseCase getNovel;
  late final SearchNovelsUseCase searchNovels;
  late final ManageBookshelfUseCase manageBookshelf;
  late final ReaderUseCases readerUseCases;
  late final ReaderSessionCache readerSessionCache;
  late final ManageSettingsUseCase manageSettings;

  void dispose() {
    homeViewModel.dispose();
    _dioApiClient.close();
  }
}
