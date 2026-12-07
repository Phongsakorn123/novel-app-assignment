import '../../../shared/domain/entities/Novel.dart';

class RecentReadingModel {
  const RecentReadingModel({
    required this.novel,
    required this.chapter,
    required this.totalChapters,
  });

  final Novel novel;
  final int chapter;
  final int totalChapters;

  double get progress => totalChapters == 0
      ? 0
      : ((chapter + 1) / totalChapters).clamp(0, 1).toDouble();
}
