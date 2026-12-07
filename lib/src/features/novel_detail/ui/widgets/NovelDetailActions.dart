import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';

class NovelDetailActions extends StatelessWidget {
  const NovelDetailActions({
    super.key,
    required this.isSaved,
    required this.onRead,
    required this.onToggleSaved,
  });

  final bool isSaved;
  final VoidCallback onRead;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: Row(
          children: [
            IconButton.filledTonal(
              tooltip: isSaved ? l10n.removeFromBookshelf : l10n.addToBookshelf,
              onPressed: onToggleSaved,
              icon: Icon(
                isSaved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onRead,
                icon: const Icon(Icons.menu_book_rounded),
                label: Text(l10n.readNow),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
