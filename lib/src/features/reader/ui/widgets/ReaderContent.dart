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
        child: SelectionArea(
          child: SingleChildScrollView(
            key: ValueKey(state.chapter),
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 36),
            child: Text(
              state.chapters[state.chapter],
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
