import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../../../shared/domain/entities/Novel.dart';
import '../../../../shared/widgets/NovelCover.dart';
import '../../../novel_detail/consts/Constants.dart';

class HomeNovelCard extends StatelessWidget {
  const HomeNovelCard({super.key, required this.novel});

  final Novel novel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return InkWell(
      onTap: () =>
          context.push(NovelDetailConstants.location(novel.id), extra: novel),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.7,
            child: NovelCover(
              novel: novel,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            novel.title == 'Untitled book' ? l10n.untitledBook : novel.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
          ),
          const SizedBox(height: 3),
          Text(
            novel.authors.isEmpty ? l10n.unknownAuthor : novel.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
