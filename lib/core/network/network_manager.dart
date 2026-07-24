import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Singleton NetworkManager checking device connectivity.
class NetworkManager {
  NetworkManager._internal();
  static final NetworkManager _instance = NetworkManager._internal();
  factory NetworkManager() => _instance;

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _subscription;
  ConnectivityResult _currentStatus = ConnectivityResult.none;

  void initialize(Function(bool isConnected) onStatusChanged) {
    _connectivity.checkConnectivity().then((result) {
      _currentStatus = result;
      onStatusChanged(result != ConnectivityResult.none);
    });

    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      _currentStatus = result;
      onStatusChanged(result != ConnectivityResult.none);
    });
  }

  Future<bool> hasConnection() async {
    final result = await _connectivity.checkConnectivity();
    _currentStatus = result;
    return result != ConnectivityResult.none;
  }

  bool get isConnected => _currentStatus != ConnectivityResult.none;

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}
