abstract interface class NetworkConnectivityService {
  Future<bool> get hasNetworkConnection;
  Stream<bool> get changes;
}
