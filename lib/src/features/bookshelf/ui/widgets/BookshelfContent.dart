import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../../../shared/domain/entities/Novel.dart';
import '../../../../shared/widgets/NovelTile.dart';

class BookshelfContent extends StatelessWidget {
  const BookshelfContent({
    super.key,
    required this.books,
    required this.onRemove,
  });

  final List<Novel> books;
  final ValueChanged<Novel> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    if (books.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Text(l10n.bookshelfEmpty, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Dismissible(
            key: ValueKey(books[index].id),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.all(20),
              color: Theme.of(context).colorScheme.errorContainer,
              child: const Icon(Icons.delete_outline),
            ),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => onRemove(books[index]),
            child: NovelTile(novel: books[index]),
          ),
          childCount: books.length,
          findChildIndexCallback: (key) {
            if (key is! ValueKey<int>) return null;
            final index = books.indexWhere((book) => book.id == key.value);
            return index < 0 ? null : index;
          },
        ),
      ),
    );
  }
}
