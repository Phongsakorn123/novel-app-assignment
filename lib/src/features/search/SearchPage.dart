import '../../shared/domain/entities/Novel.dart';
import 'consts/Constants.dart';

class SearchPage {
  const SearchPage({required this.novels, this.nextUrl, this.error});

  final List<Novel> novels;
  final String? nextUrl;
  final SearchFailure? error;
}
