import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../../../app/router/AppRouteObserver.dart';
import '../../consts/Constants.dart';
import '../../viewmodel/HomeViewModel.dart';
import '../widgets/ContinueReadingSection.dart';
import '../widgets/HomeGenreFilter.dart';
import '../widgets/HomeNovelResults.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> with RouteAware {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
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
  void didPopNext() => widget.viewModel.loadRecentReadings();

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) widget.viewModel.load();
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.viewModel,
    builder: (context, _) {
      final l10n = AppLocalization.of(context)!;
      final home = widget.viewModel.state;

      return RefreshIndicator(
        onRefresh: widget.viewModel.refresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.axis == Axis.vertical &&
                notification.metrics.extentAfter <=
                    HomeConstants.loadMoreExtentThreshold) {
              widget.viewModel.loadMore();
            }
            return false;
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                floating: false,
                automaticallyImplyLeading: false,
                toolbarHeight: 58,
                titleSpacing: 22,
                centerTitle: false,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 2,
                title: Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(52),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: HomeGenreFilter(
                      topic: home.topic,
                      genres: widget.viewModel.genres,
                      onTopicSelected: widget.viewModel.selectTopic,
                    ),
                  ),
                ),
              ),
              if (home.collection?.isStale == true)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Text(l10n.staleBooksNotice),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: ContinueReadingSection(
                    shelf: widget.viewModel.continueReadingBooks,
                    progress: widget.viewModel.readingProgress,
                    isLoading: widget.viewModel.isLoadingRecentReadings,
                  ),
                ),
              ),
              HomeNovelResults(
                state: home,
                onLoadMore: widget.viewModel.loadMore,
              ),
            ],
          ),
        ),
      );
    },
  );
}
