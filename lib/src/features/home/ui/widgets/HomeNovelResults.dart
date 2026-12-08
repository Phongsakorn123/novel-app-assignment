import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../viewmodel/HomeCollection.dart';
import '../../viewmodel/HomeState.dart';
import 'HomeNovelCard.dart';
import 'HomeNovelSkeletonCard.dart';

class HomeNovelResults extends StatelessWidget {
  const HomeNovelResults({
    super.key,
    required this.state,
    required this.onLoadMore,
  });

  final HomeState state;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: _buildContent(context, l10n),
    );
  }

  Widget _buildContent(BuildContext context, AppLocalization l10n) {
    if (state.isLoading) {
      return SliverMainAxisGroup(
        slivers: [
          _heading(context, l10n),
          SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 18,
              childAspectRatio: 0.48,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => const HomeNovelSkeletonCard(),
              childCount: 6,
            ),
          ),
        ],
      );
    }

    final collection = state.collection;
    if (state.error != null || collection == null) {
      return SliverMainAxisGroup(
        slivers: [
          _heading(context, l10n),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(l10n.homeLoadFailure, textAlign: TextAlign.center),
              ),
            ),
          ),
        ],
      );
    }

    if (collection.novels.isEmpty) {
      return SliverMainAxisGroup(
        slivers: [
          _heading(context, l10n),
          if (collection.isStale) _staleNotice(context, l10n),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Text(l10n.noBooksFound, textAlign: TextAlign.center),
              ),
            ),
          ),
          _footer(collection, l10n),
        ],
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        _heading(context, l10n),
        if (collection.isStale) _staleNotice(context, l10n),
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 18,
            childAspectRatio: 0.48,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => HomeNovelCard(novel: collection.novels[index]),
            childCount: collection.novels.length,
          ),
        ),
        _footer(collection, l10n),
      ],
    );
  }

  SliverToBoxAdapter _staleNotice(BuildContext context, AppLocalization l10n) =>
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l10n.staleBooksNotice)),
                ],
              ),
            ),
          ),
        ),
      );

  SliverToBoxAdapter _heading(BuildContext context, AppLocalization l10n) =>
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 14),
          child: Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 21,
              ),
              const SizedBox(width: 7),
              Text(
                l10n.sortPopular,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Divider(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _footer(HomeCollection collection, AppLocalization l10n) {
    if (collection.isLoadingMore) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 28),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (collection.loadMoreFailed) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: Column(
              children: [
                Text(l10n.homeLoadMoreFailure),
                TextButton(onPressed: onLoadMore, child: Text(l10n.retry)),
              ],
            ),
          ),
        ),
      );
    }
    if (!collection.hasMore) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(child: Text(l10n.homeListEnd)),
        ),
      );
    }
    return const SliverToBoxAdapter(child: SizedBox(height: 20));
  }
}
