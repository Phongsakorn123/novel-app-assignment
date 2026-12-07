import 'package:material_ui/material_ui.dart';

class ContinueReadingEmptyCard extends StatelessWidget {
  const ContinueReadingEmptyCard({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    height: 94,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: Row(
      children: [
        const Icon(Icons.auto_stories_outlined, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
        Icon(
          Icons.arrow_forward_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
      ],
    ),
  );
}
