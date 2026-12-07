import 'Novel.dart';

class NovelPage {
  const NovelPage({required this.novels, this.nextUrl});

  final List<Novel> novels;
  final String? nextUrl;
}
