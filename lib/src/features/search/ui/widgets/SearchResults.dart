import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../../../shared/widgets/NovelTile.dart';
import '../../models/SearchFailure.dart';
import '../../viewmodel/SearchState.dart';

class SearchResults {
  const SearchResults({required this.state, required this.onRetry});

  final SearchState state;
  final VoidCallback onRetry;

  List<Widget> build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return [
      if (state.error == SearchFailure.showingCachedResults)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Material(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline),
                    const SizedBox(width: 10),
                    Expanded(child: Text(l10n.showingCachedResults)),
                    TextButton(onPressed: onRetry, child: Text(l10n.retry)),
                  ],
                ),
              ),
            ),
          ),
        ),
      if (state.error == SearchFailure.unavailable)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(l10n.searchFailure, textAlign: TextAlign.center),
                TextButton(onPressed: onRetry, child: Text(l10n.retry)),
              ],
            ),
          ),
        ),
      if (state.items.isEmpty && state.loading)
        const SliverToBoxAdapter(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      if (state.items.isEmpty &&
          !state.loading &&
          (state.error == null ||
              state.error == SearchFailure.showingCachedResults))
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              state.hasSearched ? l10n.noBooksFound : l10n.searchPrompt,
            ),
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => NovelTile(novel: state.items[index]),
            childCount: state.items.length,
          ),
        ),
      ),
      if (state.loadingMore)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
    ];
  }
}
