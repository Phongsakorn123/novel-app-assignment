import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:novel_app/src/app/localization/AppLocalization.dart';
import 'package:novel_app/src/app/localization/AppLocalizationDelegate.dart';
import 'package:novel_app/src/core/error/AppErrorHandler.dart';
import 'package:novel_app/src/features/bookshelf/ui/screens/BookshelfScreen.dart';
import 'package:novel_app/src/features/bookshelf/viewmodel/BookshelfViewModel.dart';
import 'package:novel_app/src/features/home/repositories/HomeRepositoryImpl.dart';
import 'package:novel_app/src/features/home/models/HomePageModel.dart';
import 'package:novel_app/src/features/home/ui/screens/HomeScreen.dart';
import 'package:novel_app/src/features/home/viewmodel/HomeViewModel.dart';
import 'package:novel_app/src/features/reader/utils/ChapterParser.dart';
import 'package:novel_app/src/features/reader/models/RecentReadingModel.dart';
import 'package:novel_app/src/features/reader/repositories/ReaderRepositoryImpl.dart';
import 'package:novel_app/src/features/reader/services/ReaderServiceImpl.dart';
import 'package:novel_app/src/features/reader/usecases/ReaderUseCasesImpl.dart';
import 'package:novel_app/src/features/search/repositories/SearchRepositoryImpl.dart';
import 'package:novel_app/src/features/search/models/SearchFailure.dart';
import 'package:novel_app/src/features/search/models/SearchPageModel.dart';
import 'package:novel_app/src/features/search/models/SearchSort.dart';
import 'package:novel_app/src/features/search/models/SearchTopic.dart';
import 'package:novel_app/src/features/search/ui/screens/SearchScreen.dart';
import 'package:novel_app/src/features/search/ui/widgets/SearchResults.dart';
import 'package:novel_app/src/features/search/viewmodel/SearchState.dart';
import 'package:novel_app/src/features/search/viewmodel/SearchViewModel.dart';
import 'package:novel_app/src/features/settings/ui/screens/SettingsScreen.dart';
import 'package:novel_app/src/features/settings/viewmodel/AppLanguageViewModel.dart';
import 'package:novel_app/src/features/settings/repositories/SettingsRepositoryImpl.dart';
import 'package:novel_app/src/features/settings/usecases/ManageSettingsUseCaseImpl.dart';
import 'package:novel_app/src/features/settings/viewmodel/SettingsViewModel.dart';
import 'package:novel_app/src/shared/data/dtos/NovelDto.dart';
import 'package:novel_app/src/shared/data/dtos/NovelPageDto.dart';
import 'package:novel_app/src/shared/data/mappers/NovelStorageMapper.dart';
import 'package:novel_app/src/shared/domain/entities/Novel.dart';
import 'package:novel_app/src/shared/repositories/NovelRepositoryImpl.dart';

import 'helpers/DeferredSearchUseCase.dart';
import 'helpers/DeferredPopularNovelsUseCase.dart';
import 'helpers/FakeApiClient.dart';
import 'helpers/FakeRecentReadingsUseCase.dart';
import 'helpers/FakeHomeService.dart';
import 'helpers/FakeNovelLookupService.dart';
import 'helpers/FakePopularNovelsUseCase.dart';
import 'helpers/FakeSearchService.dart';
import 'helpers/MemoryAppLogger.dart';
import 'helpers/MemoryFileStorage.dart';
import 'helpers/MemoryStorage.dart';
import 'helpers/SavedShelf.dart';

void main() {
  const book = Novel(
    id: 1342,
    title: 'Pride and Prejudice',
    authors: ['Jane Austen'],
    subjects: ['Romance'],
    languages: ['en'],
    downloadCount: 120,
    textUrl: 'https://example.test/book.txt',
  );

  test('home repository caches pages and falls back to stale data', () async {
    final storage = MemoryStorage();
    final repo = HomeRepositoryImpl(
      FakeHomeService(
        firstPageNextUrl: '/books?page=2',
        nextPageResults: [
          NovelDto(
            id: 204,
            title: 'Emma',
            authors: const ['Jane Austen'],
            subjects: const ['Romance'],
            languages: const ['en'],
            downloadCount: 100,
          ),
        ],
      ),
      storage,
    );
    final firstPage = await repo.getPopular(topic: 'romance');
    expect(firstPage.novels.single.title, 'Pride and Prejudice');
    expect(firstPage.isStale, isFalse);
    final nextPage = await repo.getPopular(
      topic: 'romance',
      nextUrl: firstPage.nextUrl,
    );
    expect(nextPage.novels.single.title, 'Emma');

    final offlineRepo = HomeRepositoryImpl(
      FakeHomeService(error: StateError('offline')),
      storage,
    );
    final cachedPage = await offlineRepo.getPopular(topic: 'romance');
    expect(cachedPage.isStale, isTrue);
    expect(cachedPage.novels.map((novel) => novel.id), [1342, 204]);
    expect(cachedPage.nextUrl, isNull);
  });

  test('home repository rethrows errors when there is no cache', () async {
    final repo = HomeRepositoryImpl(
      FakeHomeService(error: StateError('offline')),
      MemoryStorage(),
    );
    await expectLater(repo.getPopular(), throwsA(isA<StateError>()));
  });

  test('novel lookup falls back to the cached home list', () async {
    final storage = MemoryStorage()
      ..values['home_cache_all'] = jsonEncode([NovelStorageMapper.toMap(book)]);
    final homeRepository = HomeRepositoryImpl(
      FakeHomeService(error: StateError('offline')),
      storage,
    );
    final novelRepository = NovelRepositoryImpl(
      FakeNovelLookupService(error: StateError('offline')),
      homeRepository,
    );

    expect((await novelRepository.getNovel(book.id)).id, book.id);
  });

  test('home view model loads recent reading history and progress', () async {
    final recentReadings = FakeRecentReadingsUseCase([
      RecentReadingModel(novel: book, chapter: 1, totalChapters: 4),
    ]);
    final viewModel = HomeViewModel(
      FakePopularNovelsUseCase(book),
      AppErrorHandler(MemoryAppLogger()),
      readerUseCases: recentReadings,
    );
    addTearDown(viewModel.dispose);

    await viewModel.loadRecentReadings();

    expect(viewModel.continueReadingBooks.single.id, book.id);
    expect(viewModel.readingProgress[book.id], 0.5);
  });

  test('reading progress service reads and updates recent history', () async {
    final storage = MemoryStorage()
      ..values['reader.recent'] = jsonEncode([
        {
          'novelId': book.id,
          'novel': NovelStorageMapper.toMap(book),
          'chapter': 1,
          'totalChapters': 4,
        },
      ]);
    final service = ReaderServiceImpl(
      FakeApiClient(),
      MemoryFileStorage(),
      storage,
    );

    final readings = await service.getRecentReadings();
    expect(readings.single.novel.id, book.id);
    expect(readings.single.progress, 0.5);

    await service.saveRecentReading(
      RecentReadingModel(novel: book, chapter: 2, totalChapters: 4),
    );
    final saved = jsonDecode(storage.values['reader.recent']!) as List;
    expect(saved, hasLength(1));
    expect(saved.single['chapter'], 2);
  });

  test(
    'home filter applies across loaded pages without querying by topic',
    () async {
      const mysteryNovel = Novel(
        id: 2,
        title: 'Mystery novel',
        authors: ['Author'],
        subjects: ['Mystery'],
        languages: ['en'],
        downloadCount: 1,
      );
      final useCase = FakePopularNovelsUseCase(
        book,
        nextPageUrl: 'page-2',
        nextPageNovel: mysteryNovel,
      );
      final viewModel = HomeViewModel(
        useCase,
        AppErrorHandler(MemoryAppLogger()),
        readerUseCases: FakeRecentReadingsUseCase(),
      );
      addTearDown(viewModel.dispose);

      await viewModel.refresh();
      await viewModel.selectTopic('mystery');
      expect(viewModel.state.collection?.novels, isEmpty);
      await viewModel.loadMore();

      expect(useCase.requestedTopics, [null, null]);
      expect(useCase.requestedNextUrls, [null, 'page-2']);
      expect(viewModel.state.collection?.novels.single.id, mysteryNovel.id);
    },
  );

  test('late home response uses the currently selected local filter', () async {
    final useCase = DeferredPopularNovelsUseCase();
    final viewModel = HomeViewModel(
      useCase,
      AppErrorHandler(MemoryAppLogger()),
      readerUseCases: FakeRecentReadingsUseCase(),
    );
    addTearDown(viewModel.dispose);

    final load = viewModel.refresh();
    await viewModel.selectTopic('mystery');
    useCase.requests.single.complete(HomePageModel(novels: [book]));
    await load;

    expect(viewModel.state.topic, 'mystery');
    expect(viewModel.state.collection?.novels, isEmpty);
    expect(useCase.requestedTopics, [null]);
  });

  test(
    'search repository caches loaded pages and returns them offline',
    () async {
      final storage = MemoryStorage();
      final onlineRepository = SearchRepositoryImpl(
        FakeSearchService(
          page: const NovelPageDto(
            results: [
              NovelDto(
                id: 1342,
                title: 'Pride and Prejudice',
                authors: ['Jane Austen'],
                subjects: ['Romance'],
                languages: ['en'],
                downloadCount: 120,
              ),
            ],
            nextUrl: '/books?page=2',
          ),
        ),
        storage,
      );
      final firstPage = await onlineRepository.search(
        query: 'austen',
        topic: 'romance',
        sort: 'popular',
      );
      expect(firstPage.nextUrl, '/books?page=2');

      final nextPageRepository = SearchRepositoryImpl(
        FakeSearchService(
          page: const NovelPageDto(
            results: [
              NovelDto(
                id: 204,
                title: 'Emma',
                authors: ['Jane Austen'],
                subjects: ['Romance'],
                languages: ['en'],
                downloadCount: 100,
              ),
            ],
            nextUrl: '/books?page=3',
          ),
        ),
        storage,
      );
      final nextPage = await nextPageRepository.search(
        query: 'austen',
        topic: 'romance',
        sort: 'popular',
        nextUrl: firstPage.nextUrl,
      );
      expect(nextPage.novels.single.title, 'Emma');

      final offlineRepository = SearchRepositoryImpl(
        FakeSearchService(error: StateError('offline')),
        storage,
      );
      final cachedPage = await offlineRepository.search(
        query: 'austen',
        topic: 'romance',
        sort: 'popular',
      );
      expect(cachedPage.error, SearchFailure.showingCachedResults);
      expect(cachedPage.novels.map((novel) => novel.title), [
        'Pride and Prejudice',
        'Emma',
      ]);
      expect(cachedPage.nextUrl, '/books?page=3');
      await expectLater(
        offlineRepository.search(
          query: 'austen',
          topic: 'romance',
          sort: 'popular',
          nextUrl: cachedPage.nextUrl,
        ),
        throwsA(isA<StateError>()),
      );
    },
  );

  test('search repository rethrows errors without a cached result', () async {
    final repository = SearchRepositoryImpl(
      FakeSearchService(error: StateError('offline')),
      MemoryStorage(),
    );
    await expectLater(
      repository.search(query: 'austen', sort: 'popular'),
      throwsA(isA<StateError>()),
    );
  });

  test('chapter parser splits heading-based chapters', () {
    final chapters = splitChapters(
      'Preface\n\nCHAPTER I\nFirst chapter.\n\nCHAPTER II\nSecond chapter.',
    );
    expect(chapters, hasLength(2));
    expect(chapters.first, contains('First chapter'));
    expect(chapters.last, contains('Second chapter'));
  });

  test(
    'reader use cases prepare chapter ranges and text off the main thread',
    () async {
      const content =
          'Preface\n\nCHAPTER I\nFirst chapter.\n\nCHAPTER II\nSecond chapter.';
      final useCases = ReaderUseCasesImpl(
        ReaderRepositoryImpl(
          ReaderServiceImpl(
            FakeApiClient(),
            MemoryFileStorage(),
            MemoryStorage(),
          ),
        ),
      );

      final chapters = await useCases.prepareChapters(content);

      expect(chapters, hasLength(2));
      expect(
        await useCases.extractChapterText(content, chapters.last),
        contains('Second chapter'),
      );
    },
  );

  test('a late search response cannot replace newer results', () async {
    final useCase = DeferredSearchUseCase();
    final viewModel = SearchViewModel(
      useCase,
      AppErrorHandler(MemoryAppLogger()),
    );
    addTearDown(viewModel.dispose);
    viewModel.setQuery('old query');
    final oldRequest = viewModel.search();
    viewModel.setQuery('new query');
    final newRequest = viewModel.search();
    useCase.responses[1].complete(
      SearchPageModel(
        novels: [
          const Novel(
            id: 2,
            title: 'New result',
            authors: [],
            subjects: [],
            languages: [],
            downloadCount: 0,
          ),
        ],
      ),
    );
    await newRequest;
    useCase.responses[0].complete(
      SearchPageModel(
        novels: [
          const Novel(
            id: 1,
            title: 'Old result',
            authors: [],
            subjects: [],
            languages: [],
            downloadCount: 0,
          ),
        ],
      ),
    );
    await oldRequest;
    expect(viewModel.state.items.single.title, 'New result');
  });

  test('search use case filters, sorts, and merges loaded items', () {
    const romanceZulu = Novel(
      id: 10,
      title: 'Zulu Romance',
      authors: ['Jane Austen'],
      subjects: ['Romance'],
      languages: ['en'],
      downloadCount: 20,
    );
    const romanceAlpha = Novel(
      id: 11,
      title: 'Alpha Romance',
      authors: ['Jane Austen'],
      subjects: ['Love stories'],
      languages: ['en'],
      downloadCount: 10,
    );
    const updatedRomanceAlpha = Novel(
      id: 11,
      title: 'Alpha Romance Revised',
      authors: ['Jane Austen'],
      subjects: ['Love stories'],
      languages: ['en'],
      downloadCount: 12,
    );
    const fantasyNovel = Novel(
      id: 12,
      title: 'Fantasy',
      authors: ['Another Author'],
      subjects: ['Fantasy'],
      languages: ['en'],
      downloadCount: 30,
    );
    final useCase = DeferredSearchUseCase();

    expect(useCase.normalizeQuery(' Jane Austen '), 'jane austen');
    expect(
      useCase.filterByQuery([
        romanceZulu,
        romanceAlpha,
        fantasyNovel,
      ], 'jane austen'),
      [romanceZulu, romanceAlpha],
    );
    expect(
      useCase.filterAndSortItems(
        [romanceZulu, fantasyNovel, romanceAlpha],
        topic: SearchTopic.romance,
        sort: SearchSort.ascending,
      ),
      [romanceAlpha, romanceZulu],
    );
    expect(
      useCase.mergeItems(
        [romanceZulu, romanceAlpha],
        [updatedRomanceAlpha, fantasyNovel],
      ),
      [romanceZulu, updatedRomanceAlpha, fantasyNovel],
    );
  });

  test('search view model filters and sorts loaded items locally', () async {
    const romanceZulu = Novel(
      id: 20,
      title: 'Zulu Romance',
      authors: ['Jane Austen'],
      subjects: ['Romance'],
      languages: ['en'],
      downloadCount: 20,
    );
    const romanceAlpha = Novel(
      id: 21,
      title: 'Alpha Romance',
      authors: ['Jane Austen'],
      subjects: ['Romance'],
      languages: ['en'],
      downloadCount: 10,
    );
    const fantasyNovel = Novel(
      id: 22,
      title: 'Fantasy',
      authors: ['Another Author'],
      subjects: ['Fantasy'],
      languages: ['en'],
      downloadCount: 30,
    );
    final useCase = DeferredSearchUseCase();
    final viewModel = SearchViewModel(
      useCase,
      AppErrorHandler(MemoryAppLogger()),
    );
    addTearDown(viewModel.dispose);

    final search = viewModel.search();
    useCase.responses.single.complete(
      const SearchPageModel(novels: [romanceZulu, romanceAlpha, fantasyNovel]),
    );
    await search;

    viewModel.selectTopic(SearchTopic.romance);
    expect(viewModel.state.items, [romanceZulu, romanceAlpha]);
    viewModel.setSort(SearchSort.ascending);
    expect(viewModel.state.items, [romanceAlpha, romanceZulu]);
    expect(useCase.requests, hasLength(1));
  });

  test(
    'search distinguishes empty results and blocks duplicate page loads',
    () async {
      final useCase = DeferredSearchUseCase();
      final viewModel = SearchViewModel(
        useCase,
        AppErrorHandler(MemoryAppLogger()),
      );
      addTearDown(viewModel.dispose);

      viewModel.setQuery('unmatched');
      final initialSearch = viewModel.search();
      expect(viewModel.state.loading, isTrue);
      useCase.responses.single.complete(
        const SearchPageModel(novels: [], nextUrl: '/books?page=2'),
      );
      await initialSearch;
      expect(viewModel.state.hasSearched, isTrue);
      expect(viewModel.state.items, isEmpty);
      expect(viewModel.state.loading, isFalse);

      final loadMore = viewModel.search(more: true);
      expect(viewModel.state.loadingMore, isTrue);
      final duplicateLoadMore = viewModel.search(more: true);
      await duplicateLoadMore;
      expect(useCase.responses, hasLength(2));

      useCase.responses[1].completeError(StateError('offline'));
      await loadMore;
      expect(viewModel.state.loadingMore, isFalse);
      expect(viewModel.state.error, SearchFailure.unavailable);
    },
  );

  testWidgets('search result distinguishes initial prompt from no results', (
    tester,
  ) async {
    Future<void> pumpResults(SearchState state) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        home: Builder(
          builder: (context) => CustomScrollView(
            slivers: SearchResults(state: state, onRetry: () {}).build(context),
          ),
        ),
      ),
    );

    await pumpResults(const SearchState());
    await tester.pumpAndSettle();
    expect(
      find.text('Type to search thousands of public domain books.'),
      findsOneWidget,
    );

    await pumpResults(const SearchState(hasSearched: true));
    await tester.pumpAndSettle();
    expect(find.text('No books found.'), findsOneWidget);
    expect(
      find.text('Type to search thousands of public domain books.'),
      findsNothing,
    );

    await pumpResults(
      const SearchState(
        hasSearched: true,
        error: SearchFailure.showingCachedResults,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No books found.'), findsOneWidget);
    expect(
      find.text('Showing saved results. This list may be out of date.'),
      findsOneWidget,
    );
  });

  testWidgets('search loads default filters on first activation only', (
    tester,
  ) async {
    final useCase = DeferredSearchUseCase();
    final errorHandler = AppErrorHandler(MemoryAppLogger());
    Widget buildScreen(bool isActive) => MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalization.supportedLocales,
      home: Scaffold(
        body: SearchScreen(
          key: const ValueKey('search-screen'),
          searchNovels: useCase,
          errorHandler: errorHandler,
          isActive: isActive,
        ),
      ),
    );
    await tester.pumpWidget(buildScreen(false));

    expect(useCase.requests, isEmpty);
    await tester.pumpWidget(buildScreen(true));
    await tester.pump();

    expect(useCase.requests, hasLength(1));
    expect(useCase.requests.single.query, isEmpty);
    expect(useCase.requests.single.topic, isNull);
    expect(useCase.requests.single.sort, 'popular');
    useCase.responses.single.complete(const SearchPageModel(novels: []));
    await tester.pump();

    await tester.pumpWidget(buildScreen(false));
    await tester.pumpWidget(buildScreen(true));
    await tester.pump();
    expect(useCase.requests, hasLength(1));
  });

  testWidgets('search result exposes loading, error and retry states', (
    tester,
  ) async {
    var retries = 0;

    Future<void> pumpResults(SearchState state) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => CustomScrollView(
              slivers: SearchResults(
                state: state,
                onRetry: () => retries++,
              ).build(context),
            ),
          ),
        ),
      ),
    );

    await pumpResults(const SearchState(loading: true));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await pumpResults(
      SearchState(items: [book], loadingMore: true, hasSearched: true),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await pumpResults(
      SearchState(
        items: [book],
        hasSearched: true,
        error: SearchFailure.showingCachedResults,
      ),
    );
    expect(
      find.text('Showing saved results. This list may be out of date.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    expect(retries, 1);

    await pumpResults(
      const SearchState(hasSearched: true, error: SearchFailure.unavailable),
    );
    expect(
      find.text('Search failed. Check your connection and try again.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    expect(retries, 2);
  });

  testWidgets('home screen shows popular books and genre controls', (
    tester,
  ) async {
    final useCase = FakePopularNovelsUseCase(book, isStale: true);
    final viewModel = HomeViewModel(
      useCase,
      AppErrorHandler(MemoryAppLogger()),
      readerUseCases: FakeRecentReadingsUseCase(),
    );
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        home: Scaffold(body: HomeScreen(viewModel: viewModel)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('PAPERTRAIL'), findsNothing);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Pride and Prejudice'), findsOneWidget);
    expect(
      find.text('Showing saved books. This list may be out of date.'),
      findsOneWidget,
    );
    expect(find.text('Romance'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Mystery'));
    await tester.pumpAndSettle();
    expect(useCase.requestedTopics, [null]);
    expect(find.text('No books found.'), findsOneWidget);
  });

  testWidgets('bookshelf screen renders saved offline books', (tester) async {
    final viewModel = BookshelfViewModel(
      SavedShelf(book),
      AppErrorHandler(MemoryAppLogger()),
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        home: Scaffold(body: BookshelfScreen(viewModel: viewModel)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pride and Prejudice'), findsOneWidget);
    expect(find.text('1 saved book'), findsOneWidget);
  });

  testWidgets('changing language updates the app and persists the selection', (
    tester,
  ) async {
    final storage = MemoryStorage();
    final settingsUseCase = ManageSettingsUseCaseImpl(
      SettingsRepositoryImpl(storage),
    );
    final languageViewModel = AppLanguageViewModel(settingsUseCase);
    final settingsViewModel = SettingsViewModel(settingsUseCase);
    addTearDown(languageViewModel.dispose);
    addTearDown(settingsViewModel.dispose);
    await languageViewModel.load();
    await settingsViewModel.load();
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: languageViewModel,
        builder: (context, _) => MaterialApp(
          locale: Locale(languageViewModel.languageCode),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalization.supportedLocales,
          home: Scaffold(
            body: SettingsScreen(
              settingsViewModel: settingsViewModel,
              languageViewModel: languageViewModel,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('ไทย'));
    await tester.pumpAndSettle();
    expect(find.text('การตั้งค่า'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(storage.values['app.language'], 'th');
  });
}
