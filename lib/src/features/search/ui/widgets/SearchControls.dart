import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../models/SearchSort.dart';
import '../../models/SearchTopic.dart';
import '../../viewmodel/SearchState.dart';

class SearchControls extends StatelessWidget {
  const SearchControls({
    super.key,
    required this.state,
    required this.input,
    required this.onQueryChanged,
    required this.onTopicSelected,
    required this.onSortSelected,
  });

  final SearchState state;
  final TextEditingController input;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<SearchTopic> onTopicSelected;
  final ValueChanged<SearchSort> onSortSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.search,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: input,
              onChanged: onQueryChanged,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchQueryHint,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final topic in SearchTopic.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(_topicLabel(l10n, topic)),
                        selected: state.topic == topic,
                        onSelected: (_) => onTopicSelected(topic),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(l10n.sort),
                const SizedBox(width: 8),
                DropdownButton<SearchSort>(
                  value: state.sort,
                  items: [
                    for (final sort in SearchSort.values)
                      DropdownMenuItem(
                        value: sort,
                        child: Text(_sortLabel(l10n, sort)),
                      ),
                  ],
                  onChanged: (sort) {
                    if (sort != null) onSortSelected(sort);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _topicLabel(AppLocalization l10n, SearchTopic topic) =>
      switch (topic) {
        SearchTopic.all => l10n.topicAll,
        SearchTopic.romance => l10n.topicRomance,
        SearchTopic.mystery => l10n.topicMystery,
        SearchTopic.adventure => l10n.topicAdventure,
        SearchTopic.fantasy => l10n.topicFantasy,
      };

  String _sortLabel(AppLocalization l10n, SearchSort sort) => switch (sort) {
    SearchSort.popular => l10n.sortPopular,
    SearchSort.ascending => l10n.sortTitleAscending,
    SearchSort.descending => l10n.sortTitleDescending,
  };
}
