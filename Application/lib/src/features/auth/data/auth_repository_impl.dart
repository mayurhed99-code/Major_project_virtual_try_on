import 'dart:async';

import '../../../core/services/local_storage_service.dart';
import '../../../core/services/secure_storage_service.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required LocalStorageService storage,
    required SecureStorageService secureStorage,
  }) : _storage = storage,
       _secureStorage = secureStorage;

  final LocalStorageService _storage;
  final SecureStorageService _secureStorage;

  @override
  Future<AppUser?> restoreSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final token = await _secureStorage.readToken();
    if (token == null) {
      return null;
    }
    final json = _storage.getJsonMap(LocalStorageService.sessionKey);
    if (json == null) {
      return null;
    }
    return AppUser.fromJson(json);
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final user = AppUser(
      id: 'u_email',
      name: 'Ananya Mehta',
      email: email,
      phone: '+91 98765 43210',
    );
    await _storage.setJsonMap(LocalStorageService.sessionKey, user.toJson());
    await _secureStorage.writeToken(
      'email_token_${DateTime.now().millisecondsSinceEpoch}',
    );
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    const user = AppUser(
      id: 'u_google',
      name: 'Ananya Mehta',
      email: 'ananya.meh@gmail.com',
      phone: '+91 98765 43210',
    );
    await _storage.setJsonMap(LocalStorageService.sessionKey, user.toJson());
    await _secureStorage.writeToken(
      'google_token_${DateTime.now().millisecondsSinceEpoch}',
    );
    return user;
  }

  @override
  Future<AppUser> signInWithPhone({
    required String phone,
    required String otp,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    final user = AppUser(
      id: 'u_phone',
      name: 'Ananya Mehta',
      email: 'ananya.mehta@example.com',
      phone: phone,
    );
    await _storage.setJsonMap(LocalStorageService.sessionKey, user.toJson());
    await _secureStorage.writeToken(
      'phone_token_${DateTime.now().millisecondsSinceEpoch}',
    );
    return user;
  }

  @override
  Future<void> signOut() async {
    await _storage.remove(LocalStorageService.sessionKey);
    await _secureStorage.clearToken();
  }
}
