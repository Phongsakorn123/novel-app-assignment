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
import '../../features/novel_detail/repositories/NovelDetailRepositoryImpl.dart';
import '../../features/novel_detail/services/NovelDetailServiceImpl.dart';
import '../../features/novel_detail/usecases/GetNovelDetailsUseCase.dart';
import '../../features/novel_detail/usecases/GetNovelDetailsUseCaseImpl.dart';
import '../../features/reader/repositories/ReaderRepositoryImpl.dart';
import '../../features/reader/viewmodel/ReaderSessionCache.dart';
import '../../features/reader/services/ReaderContentServiceImpl.dart';
import '../../features/reader/services/ReadingProgressServiceImpl.dart';
import '../../features/reader/usecases/GetReadingProgressUseCase.dart';
import '../../features/reader/usecases/GetReadingProgressUseCaseImpl.dart';
import '../../features/reader/usecases/LoadBookTextUseCase.dart';
import '../../features/reader/usecases/LoadBookTextUseCaseImpl.dart';
import '../../features/reader/usecases/SaveReadingProgressUseCase.dart';
import '../../features/reader/usecases/SaveReadingProgressUseCaseImpl.dart';
import '../../features/search/repositories/SearchRepositoryImpl.dart';
import '../../features/search/services/SearchServiceImpl.dart';
import '../../features/search/usecases/SearchNovelsUseCase.dart';
import '../../features/search/usecases/SearchNovelsUseCaseImpl.dart';

class AppDependencies {
  AppDependencies() {
    appLogger = const DebugAppLogger();
    appErrorHandler = AppErrorHandler(appLogger);
    _dioApiClient = DioApiClient(errorHandler: appErrorHandler);
    apiClient = _dioApiClient;
    keyValueStorage = SharedPreferencesStorage();
    fileStorage = PathProviderFileStorage();
    final homeRepository = HomeRepositoryImpl(
      HomeServiceImpl(apiClient),
      keyValueStorage,
    );
    getPopularNovels = GetPopularNovelsUseCaseImpl(homeRepository);
    homeViewModel = HomeViewModel(
      getPopularNovels,
      appErrorHandler,
      shelf: const [],
      storage: keyValueStorage,
    );

    final detailRepository = NovelDetailRepositoryImpl(
      NovelDetailServiceImpl(apiClient),
    );
    getNovelDetails = GetNovelDetailsUseCaseImpl(detailRepository);

    final searchRepository = SearchRepositoryImpl(
      SearchServiceImpl(apiClient),
      keyValueStorage,
    );
    searchNovels = SearchNovelsUseCaseImpl(searchRepository);

    final bookshelfRepository = BookshelfRepositoryImpl(
      BookshelfServiceImpl(keyValueStorage),
    );
    manageBookshelf = ManageBookshelfUseCaseImpl(bookshelfRepository);

    final readerRepository = ReaderRepositoryImpl(
      ReaderContentServiceImpl(apiClient, fileStorage),
      ReadingProgressServiceImpl(keyValueStorage),
    );
    loadBookText = LoadBookTextUseCaseImpl(readerRepository);
    readerSessionCache = ReaderSessionCache(capacity: 1);
    getReadingProgress = GetReadingProgressUseCaseImpl(readerRepository);
    saveReadingProgress = SaveReadingProgressUseCaseImpl(readerRepository);
  }

  late final AppLogger appLogger;
  late final AppErrorHandler appErrorHandler;
  late final DioApiClient _dioApiClient;
  late final ApiClientInterface apiClient;
  late final KeyValueStorage keyValueStorage;
  late final FileStorage fileStorage;
  late final GetPopularNovelsUseCase getPopularNovels;
  late final HomeViewModel homeViewModel;
  late final GetNovelDetailsUseCase getNovelDetails;
  late final SearchNovelsUseCase searchNovels;
  late final ManageBookshelfUseCase manageBookshelf;
  late final LoadBookTextUseCase loadBookText;
  late final ReaderSessionCache readerSessionCache;
  late final GetReadingProgressUseCase getReadingProgress;
  late final SaveReadingProgressUseCase saveReadingProgress;

  void dispose() {
    homeViewModel.dispose();
    _dioApiClient.close();
  }
}
