import '../../shared/domain/entities/Novel.dart';

class HomePage {
  const HomePage({required this.novels, this.nextUrl, this.isStale = false});

  final List<Novel> novels;
  final String? nextUrl;
  final bool isStale;
}
