import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../viewmodel/HomeCollection.dart';
import '../../viewmodel/HomeState.dart';
import 'HomeNovelCard.dart';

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
              (context, index) => const _HomeNovelSkeletonCard(),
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

  SliverToBoxAdapter _heading(BuildContext context, AppLocalization l10n) =>
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 12),
          child: Text(
            l10n.sortPopular,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      );

  Widget _footer(HomeCollection collection, AppLocalization l10n) {
    if (collection.isLoadingMore) {
      return SliverPadding(
        padding: const EdgeInsets.only(top: 18),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 18,
            childAspectRatio: 0.48,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => const _HomeNovelSkeletonCard(),
            childCount: 3,
          ),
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

class _HomeNovelSkeletonCard extends StatelessWidget {
  const _HomeNovelSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 0.7,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _SkeletonBar(width: double.infinity, color: color),
        const SizedBox(height: 5),
        _SkeletonBar(width: 54, color: color),
      ],
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 10,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(5),
    ),
  );
}
