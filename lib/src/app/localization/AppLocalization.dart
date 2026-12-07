import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/interfaces/KeyValueStorage.dart';

class AppLocalization {
  AppLocalization._(this.locale, this._translations);

  static final _translationCache = <String, Map<String, String>>{};

  static const supportedLocales = [Locale('en'), Locale('th')];
  static const LocalizationsDelegate<AppLocalization> delegate =
      _AppLocalizationDelegate();

  final Locale locale;
  final Map<String, String> _translations;

  static AppLocalization? of(BuildContext context) =>
      Localizations.of<AppLocalization>(context, AppLocalization);

  static Future<AppLocalization> load(Locale locale) async {
    final languageCode = locale.languageCode;
    final assetPath = switch (languageCode) {
      'en' => 'lib/l10n/app_en.arb',
      'th' => 'lib/l10n/app_th.arb',
      _ => throw UnsupportedError('Unsupported localization: $languageCode'),
    };
    final cached = _translationCache[languageCode];
    if (cached != null) return AppLocalization._(locale, cached);

    final source = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('Expected a JSON object in $assetPath.', source);
    }

    final translations = <String, String>{};
    for (final entry in decoded.entries) {
      if (entry.key.startsWith('@')) continue;
      final value = entry.value;
      if (value is! String) {
        throw FormatException(
          'Expected a string for "${entry.key}" in $assetPath.',
          source,
        );
      }
      translations[entry.key] = value;
    }
    _translationCache[languageCode] = translations;
    return AppLocalization._(locale, translations);
  }

  String _text(String key) =>
      _translations[key] ??
      (throw StateError(
        'Missing localization key "$key" for ${locale.languageCode}.',
      ));

  String _format(String key, Map<String, Object> values) {
    var result = _text(key);
    for (final entry in values.entries) {
      result = result.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return result;
  }

  String get appTitle => _text('appTitle');
  String get homeHeadline => _text('homeHeadline');
  String get searchLibrary => _text('searchLibrary');
  String get staleBooksNotice => _text('staleBooksNotice');
  String get continueReading => _text('continueReading');
  String get homeLoadFailure => _text('homeLoadFailure');
  String get homeLoadMoreFailure => _text('homeLoadMoreFailure');
  String get homeListEnd => _text('homeListEnd');
  String get retry => _text('retry');
  String get noBooksFound => _text('noBooksFound');
  String get search => _text('search');
  String get searchQueryHint => _text('searchQueryHint');
  String get topicAll => _text('topicAll');
  String get topicRomance => _text('topicRomance');
  String get topicMystery => _text('topicMystery');
  String get topicAdventure => _text('topicAdventure');
  String get topicFantasy => _text('topicFantasy');
  String get topicHistory => _text('topicHistory');
  String get sort => _text('sort');
  String get sortPopular => _text('sortPopular');
  String get sortTitleAscending => _text('sortTitleAscending');
  String get sortTitleDescending => _text('sortTitleDescending');
  String get searchPrompt => _text('searchPrompt');
  String get searchFailure => _text('searchFailure');
  String get showingCachedResults => _text('showingCachedResults');
  String get bookshelf => _text('bookshelf');
  String savedBooks(int count) => _format(
    count == 1 ? 'savedBooksOne' : 'savedBooksOther',
    {'count': count},
  );
  String get bookshelfEmpty => _text('bookshelfEmpty');
  String get bookDetails => _text('bookDetails');
  String get bookDetailsUnavailable => _text('bookDetailsUnavailable');
  String get unknownAuthor => _text('unknownAuthor');
  String get unknownLanguage => _text('unknownLanguage');
  String get classicGenre => _text('classicGenre');
  String downloadsCount(int count) => _format(
    count == 1 ? 'downloadsCountOne' : 'downloadsCountOther',
    {'count': count},
  );
  String get publicDomainBookDescription =>
      _text('publicDomainBookDescription');
  String get readNow => _text('readNow');
  String get removeFromBookshelf => _text('removeFromBookshelf');
  String get addToBookshelf => _text('addToBookshelf');
  String readerChapterOf(int chapter, int total) =>
      _format('readerChapterOf', {'chapter': chapter, 'total': total});
  String readerChapter(int chapter) =>
      _format('readerChapter', {'chapter': chapter});
  String get readerUnavailable => _text('readerUnavailable');
  String get readerDownloading => _text('readerDownloading');
  String get readerPreparing => _text('readerPreparing');
  String get settings => _text('settings');
  String get appearance => _text('appearance');
  String get themeSystem => _text('themeSystem');
  String get themeLight => _text('themeLight');
  String get themeDark => _text('themeDark');
  String get language => _text('language');
  String get languageEnglish => _text('languageEnglish');
  String get languageThai => _text('languageThai');
  String get publicDomainLibrary => _text('publicDomainLibrary');
  String get libraryDescription => _text('libraryDescription');
  String get papertrailAbout => _text('papertrailAbout');
  String get appDescription => _text('appDescription');
  String get navigationHome => _text('navigationHome');
  String get navigationSearch => _text('navigationSearch');
  String get navigationBookshelf => _text('navigationBookshelf');
  String get navigationSettings => _text('navigationSettings');
  String get untitledBook => _text('untitledBook');
}

class _AppLocalizationDelegate extends LocalizationsDelegate<AppLocalization> {
  const _AppLocalizationDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'th';

  @override
  Future<AppLocalization> load(Locale locale) => AppLocalization.load(locale);

  @override
  bool shouldReload(_AppLocalizationDelegate old) => false;
}

enum AppLanguage {
  english('en'),
  thai('th');

  const AppLanguage(this.languageCode);

  final String languageCode;

  Locale get locale => Locale(languageCode);
}

class AppLanguageViewModel extends ChangeNotifier {
  AppLanguageViewModel(this._storage);

  final KeyValueStorage _storage;
  AppLanguage _state = AppLanguage.english;
  int _changeVersion = 0;

  AppLanguage get state => _state;

  Future<void> load() async {
    final version = _changeVersion;
    final storedCode = await _storage.readString('app.language');
    if (version != _changeVersion) return;
    _state = AppLanguage.values.firstWhere(
      (language) => language.languageCode == storedCode,
      orElse: () => AppLanguage.english,
    );
    notifyListeners();
  }

  Future<void> set(AppLanguage language) async {
    _changeVersion++;
    _state = language;
    notifyListeners();
    await _storage.writeString('app.language', language.languageCode);
  }
}

const appLocalizationsDelegates = [
  AppLocalization.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
