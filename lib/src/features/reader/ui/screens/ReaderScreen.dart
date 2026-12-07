import 'package:material_ui/material_ui.dart';

import '../../viewmodel/ReaderViewModel.dart';
import 'ReaderScreenState.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.id, required this.viewModel});

  final int id;
  final ReaderViewModel viewModel;

  @override
  State<ReaderScreen> createState() => ReaderScreenState();
}
