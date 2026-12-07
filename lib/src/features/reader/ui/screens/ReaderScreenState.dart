import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../widgets/ReaderContent.dart';
import '../widgets/ReaderError.dart';
import 'ReaderScreen.dart';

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
        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: background,
            title: Text(
              l10n.readerChapterOf(state.chapter + 1, state.chapters.length),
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
              ? const Center(child: CircularProgressIndicator())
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

  String _chapterTitle(AppLocalization l10n, String chapter, int index) {
    final title = chapter.split('\n').first.trim();
    return title.isEmpty ? l10n.readerChapter(index + 1) : title;
  }
}
