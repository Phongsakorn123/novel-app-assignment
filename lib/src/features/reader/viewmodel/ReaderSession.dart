import '../../../shared/domain/entities/Novel.dart';
import 'ReaderState.dart';

class ReaderSession {
  const ReaderSession({
    required this.novel,
    required this.state,
    required this.bookText,
  });

  final Novel novel;
  final ReaderState state;
  final String bookText;
}
