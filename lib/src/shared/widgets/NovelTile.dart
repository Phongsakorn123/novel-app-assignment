import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/AppLocalization.dart';
import '../domain/entities/Novel.dart';
import '../../features/novel_detail/consts/Constants.dart';
import 'NovelCover.dart';

class NovelTile extends StatelessWidget {
  const NovelTile({super.key, required this.novel});
  final Novel novel;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return InkWell(
      onTap: () =>
          context.push(NovelDetailConstants.location(novel.id), extra: novel),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NovelCover(novel: novel, width: 74, height: 108),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    novel.title == 'Untitled book'
                        ? l10n.untitledBook
                        : novel.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    novel.authors.isEmpty ? l10n.unknownAuthor : novel.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    novel.subjects.isEmpty ? l10n.classicGenre : novel.genre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.download_outlined, size: 14),
                      const SizedBox(width: 4),
                      Text('${novel.downloadCount}'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
