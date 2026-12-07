import 'package:connectivity_plus/connectivity_plus.dart';

import 'NetworkConnectivityService.dart';

class ConnectivityPlusService implements NetworkConnectivityService {
  ConnectivityPlusService(this._connectivity);

  final Connectivity _connectivity;

  @override
  Future<bool> get hasNetworkConnection async =>
      (await _connectivity.checkConnectivity()).any(
        (result) => result != ConnectivityResult.none,
      );

  @override
  Stream<bool> get changes => _connectivity.onConnectivityChanged.map(
    (results) => results.any((result) => result != ConnectivityResult.none),
  );
}
