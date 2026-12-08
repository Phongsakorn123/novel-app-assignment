# Papertrail

Papertrail is a Flutter app for browsing and reading public-domain books from Project Gutenberg. It gets book details and text-file links from [Gutendex](https://gutendex.com/); no API key is needed.

## What it does

- Browse popular books by genre and pick up where you left off.
- Search by title, author, or subject. Search waits briefly while you type, supports filters and sorting, and loads more results as you scroll.
- Open a book by its ID, view its details, and save it to your bookshelf.
- Read by chapter, use the table of contents, change text size, and switch to night mode.
- Keep saved books, reading chapters, and reader preferences between app launches.
- Reopen downloaded book text without a network connection. Home and Search also fall back to cached lists when a request fails and label them as possibly out of date.
- Choose light, dark, or system appearance and English or Thai. The reader respects the system text-size setting.

## Run it

This project uses Flutter 3.50.1 and Dart 3.14.0. Use an Android device/emulator or an iOS device/Simulator.

```sh
flutter pub get
flutter run
```

By default, the app loads `env/.env.dev`. To use `env/.env.prod`, run:

```sh
flutter run --dart-define=APP_ENV=prod
```

The environment files contain the Gutendex URL and request timeouts, not secrets. `.env.example` lists the available settings.

## Run the checks

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

The tests use fakes and local storage, so they do not call the live API. They cover data mapping, repository caching, state changes and stale search responses, offline reader text, chapter splitting, and widgets for Home, Search, Bookshelf, and Settings.

To build for the iOS Simulator on macOS:

```sh
flutter build ios --simulator --no-codesign
```

## How the code is organized

App code is under `lib/src/`; `lib/main.dart` loads the environment and starts the app.

```text
lib/src/
  app/       App setup, dependency wiring, routes, themes, localization
  core/      Networking, errors, logging, connectivity, storage
  shared/    Novel entity, API/storage mapping, shared widgets
  features/
    home/          Popular books and continue reading
    search/        Search, filters, sorting, pagination
    novel_detail/  Book details and bookshelf actions
    bookshelf/     Saved books
    reader/        Text caching, chapters, progress, reader settings
    settings/      Appearance and language
test/              Unit and widget tests
```

Each feature keeps its UI, ViewModel, use case, repository, and service code separate. ViewModels use `ChangeNotifier`; screens listen with `ListenableBuilder`. `AppDependencies` wires the real implementations, while the repository and service interfaces let tests substitute fakes.

## A few implementation choices

- `go_router` handles navigation and direct routes such as `/book/1342`.
- `dio` is the shared HTTP client. It centralizes timeouts and error handling and reports download progress to the reader.
- `shared_preferences` stores small values such as saved books and preferences. `path_provider` provides a location for downloaded book text.
- `flutter_dotenv` loads the API URL and timeout settings for the selected environment.
- Chapter indexing and text extraction use Flutter's `compute` so large books do not hold up the UI.
- State uses Flutter's `ChangeNotifier` rather than an additional state-management package; dependencies are wired manually instead of using code generation.

## Not included

- Text is cached after its first successful download. A book that has never been opened, or has no readable text URL, is not available offline.
- Cover images are loaded from their remote URLs and are not saved locally.
- The reader saves the current chapter, but not the exact scroll position within that chapter.
- There are no accounts, cloud sync, annotations, or cross-device progress.
- There is no separate online/offline indicator; the app relies on request errors and cached results.
