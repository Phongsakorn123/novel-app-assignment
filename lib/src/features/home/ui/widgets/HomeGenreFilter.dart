import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../consts/Constants.dart';

class HomeGenreFilter extends StatelessWidget {
  const HomeGenreFilter({
    super.key,
    required this.topic,
    required this.genres,
    required this.onTopicSelected,
  });

  final String? topic;
  final List<HomeGenre> genres;
  final ValueChanged<String?> onTopicSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final genre in genres)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(_labelFor(l10n, genre)),
                selected: topic == genre.topic,
                onSelected: (_) => onTopicSelected(genre.topic),
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                selectedColor: Theme.of(context).colorScheme.primaryContainer,
                side: BorderSide(
                  color: topic == genre.topic
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                ),
                shape: const StadiumBorder(),
                labelStyle: TextStyle(
                  color: topic == genre.topic
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: topic == genre.topic
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _labelFor(AppLocalization l10n, HomeGenre genre) => switch (genre) {
    HomeGenre.all => l10n.topicAll,
    HomeGenre.romance => l10n.topicRomance,
    HomeGenre.mystery => l10n.topicMystery,
    HomeGenre.adventure => l10n.topicAdventure,
    HomeGenre.fantasy => l10n.topicFantasy,
    HomeGenre.history => l10n.topicHistory,
  };
}
