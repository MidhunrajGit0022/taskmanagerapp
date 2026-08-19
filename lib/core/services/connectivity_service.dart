import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:taskmanager/core/global/global.dart';

class ConnectivityService extends GetxService {
  final RxBool isOnline = true.obs;
  late final StreamSubscription<List<ConnectivityResult>> _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = Connectivity().onConnectivityChanged.listen(_updateStatus);
    checkConnectivity();
  }

  Future<void> checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    _updateStatus(results);
  }

  void _updateStatus(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    isOnline.value = online;
    pr('Connectivity changed: ${online ? "ONLINE" : "OFFLINE"}');
  }

  @override
  void onClose() {
    _subscription.cancel();
    super.onClose();
  }
}
