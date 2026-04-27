import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService()
    : _storage = const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
      );

  final FlutterSecureStorage _storage;
  static String? _memoryToken;

  static const authTokenKey = 'auth_token';

  Future<void> writeToken(String token) async {
    _memoryToken = token;
    try {
      await _storage.write(key: authTokenKey, value: token);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  Future<String?> readToken() async {
    try {
      return await _storage.read(key: authTokenKey) ?? _memoryToken;
    } on PlatformException {
      return _memoryToken;
    } on MissingPluginException {
      return _memoryToken;
    }
  }

  Future<void> clearToken() async {
    _memoryToken = null;
    try {
      await _storage.delete(key: authTokenKey);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }
}
