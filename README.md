# Papertrail

Papertrail is a Flutter novel reader for public-domain books from Project Gutenberg using Gutendex. It keeps browsing, searching, saved books, and reading in one app.

## Run the app

Requirements: Flutter 3.50.1 / Dart 3.14.0, plus an iOS Simulator or Android emulator.

```sh
flutter pub get
flutter run
```

The default build loads `env/.env.dev`. To use the production configuration, pass `--dart-define=APP_ENV=prod`. These files only contain non-secret API base URL and timeout settings. Copy the values from `.env.example` when setting up a local configuration.

## Verify

```sh
dart format lib test
flutter analyze
flutter test
flutter build ios --simulator --no-codesign
```

Tests use fakes and do not call Gutendex. They cover DTO mapping and storage conversion, Home and Search repository caching, chapter splitting, stale-search protection, and Home/Bookshelf widget rendering.

## Source layout

All app implementation code lives in `lib/src/`; `lib/main.dart` loads the environment, creates the app dependencies, and starts `NovelApp`.

```text
lib/src/
  app/       App root, GoRouter, manual dependency composition, themes and localization
  core/      Dio client, network errors/connectivity, logging, key-value/file storage
  shared/    Novel domain entity, API DTOs, mappers, reusable cover and tile widgets
  features/
    home/          popular books, genre selection, cached fallback
    search/        debounced query, topic and sort filters, stale request guard, pagination
    novel_detail/  API detail and add/remove bookshelf actions
    bookshelf/     persisted saved book list
    reader/        cached text download, chapter table of contents, progress and reading controls
    settings/      persisted appearance and language selection
```

Each feature separates its main screens in `ui/screens/` from supporting widgets in `ui/widgets/`. ViewModels own mutable feature state with `ChangeNotifier`; screens listen with `ListenableBuilder` and receive use cases or shared ViewModels through their constructors.
Feature-wide enums and configuration values live in each feature's `consts/` folder.

English and Thai translations live in `lib/l10n/`; `AppLocalization.dart` loads the selected language and manages the persisted language choice.

Feature data services have interfaces and implementations. Repositories map DTOs into shared domain entities and hide storage formats. Use cases are exposed to ViewModels through interfaces. `AppDependencies` composes concrete implementations and injects them through constructors, so tests can replace them with fakes. Dio is shared across features and uses centralized timeouts and error mapping.

## Behavior and known limits

- Gutendex supplies metadata, cover URLs, and public-domain text files. Some books have no readable text or cover; the UI shows a fallback and explains when reading is unavailable.
- Home and Search cache their last successful results. Home identifies a cached list as possibly out of date when a refresh fails.
- Saved book metadata and reading positions persist across app launches. Opening a book downloads and caches its text under app-private documents storage so that it can be reopened offline.
- Reader chapter detection recognizes headings beginning with “Chapter” and Roman, Arabic, or written number labels. If no headings are found, it groups paragraphs into manageable sections. Chapter splitting runs in a background isolate.
- Font size and night reading mode persist. The reader also respects the platform text scaling setting.
- Search uses a 350 ms debounce, ignores stale responses, and follows Gutendex's `next` URL when the list approaches its end.
- There is no account, cloud sync, annotation, or cross-device text transfer.

## Dependencies

- Flutter `ChangeNotifier` and `ListenableBuilder` for state updates; app dependencies are composed manually.
- `go_router` for deep links, including `/book/:id`.
- `dio` for the shared HTTP client and timeouts.
- `shared_preferences` for small persistent state, `path_provider` for cached book text.
- `connectivity_plus` for connectivity status and `flutter_dotenv` for environment configuration.
