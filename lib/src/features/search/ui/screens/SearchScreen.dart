import 'package:material_ui/material_ui.dart';

import '../../../../core/error/AppErrorHandler.dart';
import '../../usecases/SearchNovelsUseCase.dart';
import 'SearchScreenState.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.searchNovels,
    required this.errorHandler,
  });

  final SearchNovelsUseCase searchNovels;
  final AppErrorHandler errorHandler;

  @override
  State<SearchScreen> createState() => SearchScreenState();
}
