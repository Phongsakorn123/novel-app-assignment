import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../../core/error/AppErrorHandler.dart';
import '../../../../app/localization/AppLocalization.dart';
import '../../../../app/router/AppRouteObserver.dart';
import '../../../../shared/domain/entities/Novel.dart';
import '../../../../shared/data/mappers/NovelStorageMapper.dart';
import '../../../../core/storage/interfaces/KeyValueStorage.dart';
import '../../consts/Constants.dart';
import '../../usecases/GetPopularNovelsUseCase.dart';
import '../../viewmodel/HomeViewModel.dart';
import '../widgets/ContinueReadingSection.dart';
import '../widgets/HomeGenreFilter.dart';
import '../widgets/HomeNovelResults.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.useCase,
    required this.errorHandler,
    required this.shelf,
    this.storage,
  });

  final GetPopularNovelsUseCase useCase;
  final AppErrorHandler errorHandler;
  final List<Novel> shelf;
  final KeyValueStorage? storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  late HomeViewModel _homeViewModel;
  List<Novel> _recentlyRead = const [];
  final Map<int, double> _progress = {};

  @override
  void initState() {
    super.initState();
    _createViewModel();
    _loadRecentReadings();
  }

  Future<void> _loadRecentReadings() async {
    final raw = await widget.storage?.readString('reader.recent');
    if (!mounted || raw == null) return;
    try {
      final entries = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      final novels = <Novel>[];
      _progress.clear();
      for (final entry in entries) {
        final novelMap = Map<String, Object?>.from(entry['novel'] as Map);
        final novel = NovelStorageMapper.fromMap(novelMap);
        novels.add(novel);
        final total = (entry['totalChapters'] as num?)?.toInt() ?? 0;
        final chapter = (entry['chapter'] as num?)?.toInt() ?? 0;
        _progress[novel.id] = total == 0
            ? 0
            : ((chapter + 1) / total).clamp(0, 1).toDouble();
      }
      setState(() => _recentlyRead = novels);
    } catch (_) {
      setState(() => _recentlyRead = const []);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic>) {
      appRouteObserver.unsubscribe(this);
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() => _loadRecentReadings();

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.useCase != widget.useCase ||
        oldWidget.errorHandler != widget.errorHandler) {
      _homeViewModel.dispose();
      _createViewModel();
    }
  }

  void _createViewModel() {
    _homeViewModel = HomeViewModel(widget.useCase, widget.errorHandler);
    _homeViewModel.load();
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _homeViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _homeViewModel,
    builder: (context, _) {
      final l10n = AppLocalization.of(context)!;
      final home = _homeViewModel.state;

      return RefreshIndicator(
        onRefresh: _homeViewModel.refresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.axis == Axis.vertical &&
                notification.metrics.extentAfter <=
                    HomeConstants.loadMoreExtentThreshold) {
              _homeViewModel.loadMore();
            }
            return false;
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (home.collection?.isStale == true)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Text(l10n.staleBooksNotice),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: HomeGenreFilter(
                    topic: home.topic,
                    genres: _homeViewModel.genres,
                    onTopicSelected: _homeViewModel.selectTopic,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: ContinueReadingSection(
                    shelf: widget.storage == null
                        ? widget.shelf
                        : _recentlyRead,
                    progress: _progress,
                  ),
                ),
              ),
              HomeNovelResults(
                state: home,
                onLoadMore: _homeViewModel.loadMore,
              ),
            ],
          ),
        ),
      );
    },
  );
}
