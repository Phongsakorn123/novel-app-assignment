import '../../../shared/domain/entities/Novel.dart';

class HomePageModel {
  const HomePageModel({
    required this.novels,
    this.nextUrl,
    this.isStale = false,
    this.paginationKnown = true,
  });

  final List<Novel> novels;
  final String? nextUrl;
  final bool isStale;
  final bool paginationKnown;
}
