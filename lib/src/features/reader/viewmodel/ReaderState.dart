import '../consts/Constants.dart';

class ReaderState {
  const ReaderState({
    this.loading = true,
    this.error,
    this.chapters = const [],
    this.chapter = 0,
    this.fontSize = ReaderConstants.defaultFontSize,
    this.nightMode = false,
  });

  final bool loading;
  final ReaderFailure? error;
  final List<String> chapters;
  final int chapter;
  final double fontSize;
  final bool nightMode;

  ReaderState copyWith({int? chapter, double? fontSize, bool? nightMode}) =>
      ReaderState(
        loading: loading,
        error: error,
        chapters: chapters,
        chapter: chapter ?? this.chapter,
        fontSize: fontSize ?? this.fontSize,
        nightMode: nightMode ?? this.nightMode,
      );
}
