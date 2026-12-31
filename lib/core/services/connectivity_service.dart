import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Lightweight connectivity signal for UI (banner / no-internet state).
/// It is intentionally non-intrusive: no dialogs, no navigation.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final ValueNotifier<bool> isOffline = ValueNotifier<bool>(false);
  StreamSubscription<List<ConnectivityResult>>? _sub;

  Future<void> initialize() async {
    final results = await _connectivity.checkConnectivity();
    isOffline.value = _isOffline(results);
    _sub = _connectivity.onConnectivityChanged.listen((results) {
      isOffline.value = _isOffline(results);
    });
  }

  bool _isOffline(List<ConnectivityResult> results) {
    if (results.isEmpty) return true;
    return results.every((r) => r == ConnectivityResult.none);
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    isOffline.dispose();
  }
}
