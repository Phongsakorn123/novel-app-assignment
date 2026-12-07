import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../../../shared/domain/entities/Novel.dart';
import '../../../../shared/widgets/NovelCover.dart';

class NovelDetailContent extends StatelessWidget {
  const NovelDetailContent({
    super.key,
    required this.novel,
    required this.isSaved,
    required this.onRead,
    required this.onToggleSaved,
  });

  final Novel novel;
  final bool isSaved;
  final VoidCallback onRead;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(child: NovelCover(novel: novel, width: 150, height: 220)),
        const SizedBox(height: 20),
        Text(
          novel.title == 'Untitled book' ? l10n.untitledBook : novel.title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          novel.authors.isEmpty ? l10n.unknownAuthor : novel.author,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            Chip(
              label: Text(
                novel.languages.isEmpty ? l10n.unknownLanguage : novel.language,
              ),
            ),
            Chip(
              label: Text(
                novel.subjects.isEmpty ? l10n.classicGenre : novel.genre,
              ),
            ),
            Chip(label: Text(l10n.downloadsCount(novel.downloadCount))),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          novel.description ?? l10n.publicDomainBookDescription,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: onRead,
          icon: const Icon(Icons.menu_book),
          label: Text(l10n.readNow),
        ),
        OutlinedButton.icon(
          onPressed: onToggleSaved,
          icon: Icon(isSaved ? Icons.bookmark_remove : Icons.bookmark_add),
          label: Text(isSaved ? l10n.removeFromBookshelf : l10n.addToBookshelf),
        ),
      ],
    );
  }
}
