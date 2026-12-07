import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../models/ChapterRange.dart';
import '../../viewmodel/ReaderViewModel.dart';
import '../widgets/ReaderContent.dart';
import '../widgets/ReaderError.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.id, required this.viewModel});

  final int id;
  final ReaderViewModel viewModel;

  @override
  State<ReaderScreen> createState() => ReaderScreenState();
}

class ReaderScreenState extends State<ReaderScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load(widget.id);
  }

  @override
  void didUpdateWidget(covariant ReaderScreen oldWidget) {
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
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context)!;
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final state = widget.viewModel.state;
        final background = state.nightMode
            ? Colors.black
            : Theme.of(context).scaffoldBackgroundColor;
        final foreground = state.nightMode
            ? Colors.white
            : Theme.of(context).colorScheme.onSurface;
        final chapterLabel = state.chapters.isEmpty
            ? l10n.readerChapter(state.chapter + 1)
            : l10n.readerChapterOf(state.chapter + 1, state.chapters.length);
        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            centerTitle: false,
            titleSpacing: 22,
            backgroundColor: background,
            title: Text(
              chapterLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            actions: [
              PopupMenuButton<int>(
                onSelected: widget.viewModel.setChapter,
                itemBuilder: (context) => [
                  for (var index = 0; index < state.chapters.length; index++)
                    PopupMenuItem(
                      value: index,
                      child: Text(
                        _chapterTitle(l10n, state.chapters[index], index),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ],
          ),
          body: state.loading
              ? _loadingBody(
                  context,
                  state.downloadProgress,
                  state.preparingChapters,
                )
              : state.error != null
              ? ReaderError(message: l10n.readerUnavailable)
              : ReaderContent(
                  state: state,
                  foreground: foreground,
                  onChapterChanged: widget.viewModel.setChapter,
                  onFontChanged: widget.viewModel.changeFont,
                  onNightModeToggled: widget.viewModel.toggleNightMode,
                ),
        );
      },
    );
  }

  Widget _loadingBody(
    BuildContext context,
    double? progress,
    bool preparingChapters,
  ) {
    final l10n = AppLocalization.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              preparingChapters ? l10n.readerPreparing : l10n.readerDownloading,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 240,
              child: LinearProgressIndicator(
                value: preparingChapters ? null : progress,
              ),
            ),
            if (progress != null && !preparingChapters) ...[
              const SizedBox(height: 8),
              Text('${(progress * 100).round()}%'),
            ],
          ],
        ),
      ),
    );
  }

  String _chapterTitle(AppLocalization l10n, ChapterRange chapter, int index) {
    final title = chapter.title?.trim() ?? '';
    return title.isEmpty ? l10n.readerChapter(index + 1) : title;
  }
}
