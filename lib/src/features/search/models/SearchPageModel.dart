import '../../../shared/domain/entities/Novel.dart';
import 'SearchFailure.dart';

class SearchPageModel {
  const SearchPageModel({required this.novels, this.nextUrl, this.error});

  final List<Novel> novels;
  final String? nextUrl;
  final SearchFailure? error;
}
