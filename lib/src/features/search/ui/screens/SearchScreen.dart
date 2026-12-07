import 'package:material_ui/material_ui.dart';

import 'dart:async';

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
    this.isActive = false,
  });

  final SearchNovelsUseCase searchNovels;
  final AppErrorHandler errorHandler;
  final bool isActive;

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
    if (widget.isActive) {
      unawaited(_viewModel.activate());
    }
  }

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final dependenciesChanged =
        oldWidget.searchNovels != widget.searchNovels ||
        oldWidget.errorHandler != widget.errorHandler;
    if (dependenciesChanged) {
      _viewModel.dispose();
      _viewModel = SearchViewModel(widget.searchNovels, widget.errorHandler);
    }
    if (widget.isActive && (dependenciesChanged || !oldWidget.isActive)) {
      unawaited(_viewModel.activate());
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
    builder: (context, _) => RefreshIndicator(
      onRefresh: () => _viewModel.search(),
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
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
    ),
  );
}
