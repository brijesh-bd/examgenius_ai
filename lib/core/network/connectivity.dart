import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_config.dart';

/// Is the device online? Wi-Fi / mobile data being on is not enough (captive
/// portals, no data plan), so a network change is confirmed with a DNS
/// lookup. While offline it re-checks every 10 s. Tests and the in-app mock
/// backend are always "online".
class ConnectivityNotifier extends Notifier<bool> {
  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _retry;

  @override
  bool build() {
    if (ref.watch(useMockBackendProvider) || kIsWeb) return true;
    final connectivity = Connectivity();
    _sub = connectivity.onConnectivityChanged.listen(_onChange);
    connectivity.checkConnectivity().then(_onChange, onError: (_) {});
    ref.onDispose(() {
      _sub?.cancel();
      _retry?.cancel();
    });
    return true; // optimistic until the first check
  }

  Future<void> _onChange(List<ConnectivityResult> r) async {
    final hasLink = r.any((c) => c != ConnectivityResult.none);
    _set(hasLink && await _reachable());
  }

  void _set(bool online) {
    if (!ref.mounted) return;
    state = online;
    _retry?.cancel();
    if (!online) {
      _retry = Timer.periodic(const Duration(seconds: 10), (_) async {
        if (await _reachable()) _set(true);
      });
    }
  }

  static Future<bool> _reachable() async {
    try {
      final r = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 4));
      return r.isNotEmpty && r.first.rawAddress.isNotEmpty;
    } on Object {
      return false;
    }
  }
}

final connectivityProvider = NotifierProvider<ConnectivityNotifier, bool>(
  ConnectivityNotifier.new,
);
