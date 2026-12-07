import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../../../shared/domain/entities/Novel.dart';
import '../../../../shared/widgets/NovelCover.dart';
import 'NovelDetailTag.dart';

class NovelDetailContent extends StatelessWidget {
  const NovelDetailContent({super.key, required this.novel});

  final Novel novel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            height: 272,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primaryContainer, colors.surfaceContainerLow],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  right: -22,
                  top: -46,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: -28,
                  bottom: -58,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: colors.tertiary.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Material(
                  elevation: 7,
                  shadowColor: colors.shadow.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(14),
                  child: NovelCover(novel: novel, width: 160, height: 230),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          novel.title == 'Untitled book' ? l10n.untitledBook : novel.title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800, height: 1.15),
        ),
        const SizedBox(height: 9),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.person_outline_rounded, size: 19, color: colors.primary),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                novel.authors.isEmpty ? l10n.unknownAuthor : novel.author,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            NovelDetailTag(
              icon: Icons.language_rounded,
              label: novel.languages.isEmpty
                  ? l10n.unknownLanguage
                  : novel.language,
            ),
            NovelDetailTag(
              icon: Icons.auto_stories_rounded,
              label: novel.subjects.isEmpty ? l10n.classicGenre : novel.genre,
            ),
            NovelDetailTag(
              icon: Icons.trending_up_rounded,
              label: l10n.downloadsCount(novel.downloadCount),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Icon(Icons.notes_rounded, size: 20, color: colors.primary),
            const SizedBox(width: 8),
            Text(
              l10n.aboutBook,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Text(
            novel.description ?? l10n.publicDomainBookDescription,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(height: 1.55),
          ),
        ),
      ],
    );
  }
}
