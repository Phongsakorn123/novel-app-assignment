import 'package:material_ui/material_ui.dart';

class ReaderError extends StatelessWidget {
  const ReaderError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}
