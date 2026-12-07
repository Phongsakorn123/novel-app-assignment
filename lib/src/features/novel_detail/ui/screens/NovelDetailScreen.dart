import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../../bookshelf/viewmodel/BookshelfViewModel.dart';
import '../../../reader/consts/Constants.dart';
import '../../viewmodel/NovelDetailViewModel.dart';
import '../widgets/NovelDetailActions.dart';
import '../widgets/NovelDetailContent.dart';

class NovelDetailScreen extends StatefulWidget {
  const NovelDetailScreen({
    super.key,
    required this.id,
    required this.viewModel,
    required this.bookshelf,
  });

  final int id;
  final NovelDetailViewModel viewModel;
  final BookshelfViewModel bookshelf;

  @override
  State<NovelDetailScreen> createState() => NovelDetailScreenState();
}

class NovelDetailScreenState extends State<NovelDetailScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load(widget.id);
  }

  @override
  void didUpdateWidget(covariant NovelDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.viewModel != oldWidget.viewModel) {
      oldWidget.viewModel.dispose();
    }
    if (widget.id != oldWidget.id || widget.viewModel != oldWidget.viewModel) {
      widget.viewModel.load(widget.id);
    }
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.viewModel, widget.bookshelf]),
    builder: (context, _) {
      final l10n = AppLocalization.of(context)!;
      final novel = widget.viewModel.novel;
      final isSaved = widget.bookshelf.books.any(
        (savedNovel) => savedNovel.id == widget.id,
      );
      final body = widget.viewModel.isLoading && novel == null
          ? const Center(child: CircularProgressIndicator())
          : novel == null
          ? _UnavailableBook(
              message: l10n.bookDetailsUnavailable,
              retryLabel: l10n.retry,
              onRetry: () => widget.viewModel.load(widget.id),
            )
          : NovelDetailContent(novel: novel);

      return Scaffold(
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: 22,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 2,
          title: Text(l10n.bookDetails),
        ),
        body: body,
        bottomNavigationBar: novel == null
            ? null
            : NovelDetailActions(
                isSaved: isSaved,
                onRead: () => context.push(
                  ReaderConstants.location(widget.id),
                  extra: novel,
                ),
                onToggleSaved: () => widget.bookshelf.toggle(novel),
              ),
      );
    },
  );
}

class _UnavailableBook extends StatelessWidget {
  const _UnavailableBook({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 36,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}
