import 'package:material_ui/material_ui.dart';

import '../../../../core/error/AppErrorHandler.dart';
import '../../consts/Constants.dart';
import '../../usecases/SearchNovelsUseCase.dart';
import '../../viewmodel/SearchViewModel.dart';
import '../widgets/SearchControls.dart';
import '../widgets/SearchResults.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.searchNovels,
    required this.errorHandler,
  });

  final SearchNovelsUseCase searchNovels;
  final AppErrorHandler errorHandler;

  @override
  State<SearchScreen> createState() => SearchScreenState();
}

class SearchScreenState extends State<SearchScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  late SearchViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SearchViewModel(widget.searchNovels, widget.errorHandler);
    _scroll.addListener(_loadMoreWhenNearEnd);
  }

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchNovels != widget.searchNovels ||
        oldWidget.errorHandler != widget.errorHandler) {
      _viewModel.dispose();
      _viewModel = SearchViewModel(widget.searchNovels, widget.errorHandler);
    }
  }

  void _loadMoreWhenNearEnd() {
    if (_scroll.hasClients &&
        _scroll.position.extentAfter <
            SearchConstants.loadMoreExtentThreshold) {
      _viewModel.loadMore();
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, _) => CustomScrollView(
      controller: _scroll,
      slivers: [
        SearchControls(
          state: _viewModel.state,
          input: _input,
          onQueryChanged: _viewModel.setQuery,
          onTopicSelected: _viewModel.selectTopic,
          onSortSelected: _viewModel.setSort,
        ),
        ...SearchResults(
          state: _viewModel.state,
          onRetry: _viewModel.retry,
        ).build(context),
      ],
    ),
  );
}
