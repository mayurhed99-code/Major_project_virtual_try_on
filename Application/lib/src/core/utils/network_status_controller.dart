import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/providers.dart';

class NetworkStatusController extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(networkServiceProvider).isOnline;
  }

  void setOnline(bool value) {
    ref.read(networkServiceProvider).setOnline(value);
    state = value;
  }
}
