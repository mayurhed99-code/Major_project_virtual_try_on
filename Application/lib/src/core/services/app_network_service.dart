import 'package:flutter/foundation.dart';

class AppNetworkService {
  final ValueNotifier<bool> _isOnline = ValueNotifier<bool>(true);

  ValueListenable<bool> get listenable => _isOnline;

  bool get isOnline => _isOnline.value;

  void setOnline(bool value) {
    _isOnline.value = value;
  }
}
