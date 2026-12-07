import '../../../core/error/AppException.dart';
import 'HomeCollection.dart';

class HomeState {
  const HomeState({
    this.topic,
    this.collection,
    this.error,
    this.isLoading = true,
  });

  final String? topic;
  final HomeCollection? collection;
  final AppException? error;
  final bool isLoading;
}
