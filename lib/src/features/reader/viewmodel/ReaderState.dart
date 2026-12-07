import '../consts/Constants.dart';
import '../models/ChapterRange.dart';
import '../models/ReaderFailure.dart';

class ReaderState {
  const ReaderState({
    this.loading = true,
    this.downloadProgress,
    this.preparingChapters = false,
    this.error,
    this.chapters = const [],
    this.chapter = 0,
    this.chapterText = '',
    this.fontSize = ReaderConstants.defaultFontSize,
    this.nightMode = false,
  });

  final bool loading;
  final double? downloadProgress;
  final bool preparingChapters;
  final ReaderFailure? error;
  final List<ChapterRange> chapters;
  final int chapter;
  final String chapterText;
  final double fontSize;
  final bool nightMode;

  ReaderState copyWith({
    bool? loading,
    double? downloadProgress,
    bool clearDownloadProgress = false,
    bool? preparingChapters,
    ReaderFailure? error,
    bool clearError = false,
    int? chapter,
    String? chapterText,
    double? fontSize,
    bool? nightMode,
  }) => ReaderState(
    loading: loading ?? this.loading,
    downloadProgress: clearDownloadProgress
        ? null
        : (downloadProgress ?? this.downloadProgress),
    preparingChapters: preparingChapters ?? this.preparingChapters,
    error: clearError ? null : (error ?? this.error),
    chapters: chapters,
    chapter: chapter ?? this.chapter,
    chapterText: chapterText ?? this.chapterText,
    fontSize: fontSize ?? this.fontSize,
    nightMode: nightMode ?? this.nightMode,
  );
}
