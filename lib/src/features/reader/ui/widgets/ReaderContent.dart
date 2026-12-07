import 'package:material_ui/material_ui.dart';

import '../../consts/Constants.dart';
import '../../viewmodel/ReaderState.dart';

class ReaderContent extends StatelessWidget {
  const ReaderContent({
    super.key,
    required this.state,
    required this.foreground,
    required this.onChapterChanged,
    required this.onFontChanged,
    required this.onNightModeToggled,
  });

  final ReaderState state;
  final Color foreground;
  final ValueChanged<int> onChapterChanged;
  final ValueChanged<double> onFontChanged;
  final VoidCallback onNightModeToggled;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            final isAdvancingPastBottom = switch (notification) {
              OverscrollNotification(:final metrics, :final overscroll) =>
                metrics.axis == Axis.vertical && overscroll > 0,
              ScrollUpdateNotification(:final metrics, :final scrollDelta) =>
                metrics.axis == Axis.vertical &&
                    (scrollDelta ?? 0) > 0 &&
                    metrics.extentAfter <= 0,
              _ => false,
            };
            if (isAdvancingPastBottom &&
                !state.loading &&
                state.chapter + 1 < state.chapters.length) {
              onChapterChanged(state.chapter + 1);
            }
            return false;
          },
          child: SelectionArea(
            child: SingleChildScrollView(
              key: ValueKey(state.chapter),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 36),
              child: Text(
                state.chapterText,
                style: TextStyle(
                  fontSize: state.fontSize,
                  height: 1.75,
                  color: foreground,
                  fontFamily: state.nightMode ? 'serif' : null,
                ),
              ),
            ),
          ),
        ),
      ),
      SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              onPressed: state.chapter > 0
                  ? () => onChapterChanged(state.chapter - 1)
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              onPressed: () => onFontChanged(-ReaderConstants.fontSizeStep),
              icon: const Icon(Icons.text_decrease),
            ),
            IconButton(
              onPressed: () => onFontChanged(ReaderConstants.fontSizeStep),
              icon: const Icon(Icons.text_increase),
            ),
            IconButton(
              onPressed: onNightModeToggled,
              icon: Icon(state.nightMode ? Icons.light_mode : Icons.dark_mode),
            ),
            IconButton(
              onPressed: state.chapter + 1 < state.chapters.length
                  ? () => onChapterChanged(state.chapter + 1)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    ],
  );
}
