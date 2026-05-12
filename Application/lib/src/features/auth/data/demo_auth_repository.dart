import 'dart:async';
import 'dart:math';

import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/secure_storage_service.dart';

/// Demo/Mock auth repository that works without valid Firebase credentials.
/// Used when the Firebase API key is a placeholder or when running in demo mode.
///
/// Behavior:
///   - Email: accepts any email/password, creates a user instantly.
///   - Phone OTP: sends a mock OTP (always 123456), verifies it properly.
///   - Google: creates a demo user instantly.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository({
    required LocalStorageService storage,
    required SecureStorageService secureStorage,
  })  : _storage = storage,
        _secureStorage = secureStorage;

  final LocalStorageService _storage;
  final SecureStorageService _secureStorage;

  static const String _sessionKey = 'auth_session';
  static const String _roleKey = 'user_role';

  /// The demo OTP code (users see a snackbar with this code in demo mode)
  static const String demoOtpCode = '123456';

  // Track verification state
  bool _otpSent = false;

  @override
  Future<AppUser?> restoreSession() async {
    try {
      final json = _storage.getJsonMap(_sessionKey);
      if (json == null) return null;
      return AppUser.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> sendOtp({required String phoneNumber}) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    _otpSent = true;
  }

  @override
  Future<AppUser> verifyOtpAndSignIn({
    required String phoneNumber,
    required String otp,
    required UserRole selectedRole,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    // Validate OTP in demo mode
    if (!_otpSent) {
      throw Exception('Please request an OTP first');
    }

    if (otp != demoOtpCode) {
      throw Exception('Invalid OTP. Demo OTP is: $demoOtpCode');
    }

    _otpSent = false;

    final appUser = AppUser(
      id: 'user_${phoneNumber.hashCode.abs()}',
      name: 'SmartWear User',
      email: '',
      phone: phoneNumber,
      role: selectedRole,
    );

    await _saveSession(appUser);
    return appUser;
  }

  @override
  Future<AppUser> signInWithGoogle({required UserRole selectedRole}) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final appUser = AppUser(
      id: 'google_${Random().nextInt(99999)}',
      name: 'SmartWear User',
      email: 'user@smartwear.app',
      phone: '',
      role: selectedRole,
      photoUrl: null,
    );

    await _saveSession(appUser);
    return appUser;
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (email.isEmpty) {
      throw Exception('Please enter your email address');
    }
    if (password.isEmpty || password.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    final appUser = AppUser(
      id: 'email_${email.hashCode.abs()}',
      name: _nameFromEmail(email),
      email: email,
      phone: '',
      role: UserRole.user,
    );

    await _saveSession(appUser);
    return appUser;
  }

  @override
  Future<void> signOut() async {
    await _storage.remove(_sessionKey);
    await _storage.remove(_roleKey);
    await _secureStorage.clearToken();
  }

  @override
  Future<void> updateUserRole({
    required String userId,
    required UserRole role,
  }) async {
    _storage.setString(_roleKey, role.value);
    final json = _storage.getJsonMap(_sessionKey);
    if (json != null && json['id'] == userId) {
      final currentUser = AppUser.fromJson(json);
      final updatedUser = currentUser.copyWith(role: role);
      _storage.setJsonMap(_sessionKey, updatedUser.toJson());
    }
  }

  @override
  Future<bool> isPhoneNumberRegistered(String phoneNumber) async => false;

  @override
  Future<bool> isEmailRegistered(String email) async => false;

  // -- Helpers --

  Future<void> _saveSession(AppUser user) async {
    _storage.setJsonMap(_sessionKey, user.toJson());
    _storage.setString(_roleKey, user.role.value);
    await _secureStorage.writeToken('demo_token_${user.id}');
  }

  String _nameFromEmail(String email) {
    final localPart = email.split('@').first;
    return localPart
        .replaceAll(RegExp(r'[._-]'), ' ')
        .split(' ')
        .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
        .join(' ');
  }
}
