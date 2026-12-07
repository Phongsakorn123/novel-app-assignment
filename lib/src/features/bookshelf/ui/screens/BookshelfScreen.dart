import 'package:material_ui/material_ui.dart';

import '../../viewmodel/BookshelfViewModel.dart';
import '../widgets/BookshelfContent.dart';
import '../widgets/BookshelfHeader.dart';

class BookshelfScreen extends StatelessWidget {
  const BookshelfScreen({super.key, required this.viewModel});

  final BookshelfViewModel viewModel;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) =>
            BookshelfHeader(bookCount: viewModel.books.length),
      ),
      ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => BookshelfContent(
          books: viewModel.books,
          onRemove: viewModel.toggle,
        ),
      ),
    ],
  );
}
