import 'package:material_ui/material_ui.dart';

class HomeNovelSkeletonCard extends StatelessWidget {
  const HomeNovelSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 0.7,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _skeletonBar(width: double.infinity, color: color),
        const SizedBox(height: 5),
        _skeletonBar(width: 54, color: color),
      ],
    );
  }

  Widget _skeletonBar({required double width, required Color color}) =>
      Container(
        width: width,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
        ),
      );
}
