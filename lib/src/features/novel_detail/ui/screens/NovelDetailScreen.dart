import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../../bookshelf/viewmodel/BookshelfViewModel.dart';
import '../../../reader/consts/Constants.dart';
import '../../viewmodel/NovelDetailViewModel.dart';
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
  State<NovelDetailScreen> createState() => _NovelDetailScreenState();
}

class _NovelDetailScreenState extends State<NovelDetailScreen> {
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
      final body = widget.viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : novel == null
          ? Center(child: Text(l10n.bookDetailsUnavailable))
          : NovelDetailContent(
              novel: novel,
              isSaved: widget.bookshelf.books.any(
                (savedNovel) => savedNovel.id == widget.id,
              ),
              onRead: () => context.push(
                ReaderConstants.location(widget.id),
                extra: novel,
              ),
              onToggleSaved: () => widget.bookshelf.toggle(novel),
            );
      return Scaffold(
        appBar: AppBar(title: Text(l10n.bookDetails)),
        body: body,
      );
    },
  );
}
