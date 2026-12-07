import 'package:material_ui/material_ui.dart';

import '../../viewmodel/BookshelfViewModel.dart';
import '../widgets/BookshelfContent.dart';
import '../widgets/BookshelfHeader.dart';

class BookshelfScreen extends StatelessWidget {
  const BookshelfScreen({super.key, required this.viewModel});

  final BookshelfViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => CustomScrollView(
      slivers: [
        BookshelfHeader(bookCount: viewModel.books.length),
        BookshelfContent(books: viewModel.books, onRemove: viewModel.toggle),
      ],
    ),
  );
}
