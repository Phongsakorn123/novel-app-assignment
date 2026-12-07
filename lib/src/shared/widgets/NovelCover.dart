import 'package:material_ui/material_ui.dart';

import '../domain/entities/Novel.dart';

class NovelCover extends StatelessWidget {
  const NovelCover({
    super.key,
    required this.novel,
    this.width = 100,
    this.height = 145,
  });
  final Novel novel;
  final double width, height;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: SizedBox(
      width: width,
      height: height,
      child: novel.coverUrl == null
          ? _placeholder(context)
          : Image.network(
              novel.coverUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _placeholder(context),
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
                  frame != null || wasSynchronouslyLoaded
                  ? child
                  : _placeholder(context),
            ),
    ),
  );
  Widget _placeholder(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.primaryContainer,
    child: Center(
      child: Icon(
        Icons.auto_stories,
        size: 36,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
