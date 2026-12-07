import '../../../shared/domain/entities/Novel.dart';

class HomeCollection {
  const HomeCollection(
    this.novels, {
    this.isStale = false,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<Novel> novels;
  final bool isStale;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;
}
