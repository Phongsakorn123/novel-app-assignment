import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';

class BookshelfHeader extends StatelessWidget {
  const BookshelfHeader({super.key, required this.bookCount});

  final int bookCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 14),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.bookshelf,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(l10n.savedBooks(bookCount)),
          ],
        ),
      ),
    );
  }
}
