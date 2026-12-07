import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../../../shared/widgets/NovelTile.dart';
import '../../consts/Constants.dart';
import '../../viewmodel/SearchState.dart';

class SearchResults {
  const SearchResults({required this.state});

  final SearchState state;

  List<Widget> build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return [
      if (state.error case final error?)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(_messageFor(l10n, error)),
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
      if (state.items.isEmpty && !state.loading)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.searchPrompt),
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
      if (state.loading && state.items.isNotEmpty)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
    ];
  }

  String _messageFor(AppLocalization l10n, SearchFailure error) =>
      switch (error) {
        SearchFailure.unavailable => l10n.searchFailure,
        SearchFailure.showingCachedResults => l10n.showingCachedResults,
      };
}
