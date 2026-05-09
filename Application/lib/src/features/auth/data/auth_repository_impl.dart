import 'dart:async';

import '../../../core/errors/auth_errors.dart';
import '../../../core/services/firebase_auth_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/secure_storage_service.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required LocalStorageService storage,
    required SecureStorageService secureStorage,
    required FirebaseAuthService firebaseAuthService,
  }) : _storage = storage,
       _secureStorage = secureStorage,
       _firebaseAuth = firebaseAuthService;

  final LocalStorageService _storage;
  final SecureStorageService _secureStorage;
  final FirebaseAuthService _firebaseAuth;

  static const String _sessionKey = 'auth_session';
  static const String _roleKey = 'user_role';

  @override
  Future<AppUser?> restoreSession() async {
    try {
      final token = await _secureStorage.readToken();
      if (token == null) {
        return null;
      }

      // Get user data from local storage
      final json = _storage.getJsonMap(_sessionKey);
      if (json == null) {
        return null;
      }

      return AppUser.fromJson(json);
    } catch (e) {
      // If restoration fails, clear session
      await signOut();
      return null;
    }
  }

  @override
  Future<void> sendOtp({required String phoneNumber}) async {
    try {
      await _firebaseAuth.sendOTP(phoneNumber: phoneNumber);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AppUser> verifyOtpAndSignIn({
    required String phoneNumber,
    required String otp,
    required UserRole selectedRole,
  }) async {
    try {
      // Verify OTP with Firebase
      final firebaseUser = await _firebaseAuth.verifyOTP(otp: otp);

      // Create AppUser from Firebase user
      final appUser = AppUser(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'User',
        email: firebaseUser.email ?? '',
        phone: phoneNumber,
        role: selectedRole,
        photoUrl: firebaseUser.photoURL,
      );

      // Save session
      await _saveSession(appUser);

      return appUser;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AppUser> signInWithGoogle({required UserRole selectedRole}) async {
    try {
      // Sign in with Google via Firebase
      final firebaseUser = await _firebaseAuth.signInWithGoogle();

      // Create AppUser from Firebase user
      final appUser = AppUser(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'User',
        email: firebaseUser.email ?? '',
        phone: firebaseUser.phoneNumber ?? '',
        role: selectedRole,
        photoUrl: firebaseUser.photoURL,
      );

      // Save session
      await _saveSession(appUser);

      return appUser;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final firebaseUser = await _firebaseAuth.signInWithEmail(
        email: email,
        password: password,
      );

      // For email sign-in, default to User role
      final appUser = AppUser(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'User',
        email: firebaseUser.email ?? '',
        phone: firebaseUser.phoneNumber ?? '',
        role: UserRole.user,
        photoUrl: firebaseUser.photoURL,
      );

      await _saveSession(appUser);

      return appUser;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      await _storage.remove(_sessionKey);
      await _storage.remove(_roleKey);
      await _secureStorage.clearToken();
    } catch (e) {
      // Continue with logout even if Firebase fails
      await _storage.remove(_sessionKey);
      await _storage.remove(_roleKey);
      await _secureStorage.clearToken();
    }
  }

  @override
  Future<void> updateUserRole({
    required String userId,
    required UserRole role,
  }) async {
    try {
      _storage.setString(_roleKey, role.value);

      // Update local session if user is logged in
      final json = _storage.getJsonMap(_sessionKey);
      if (json != null && json['id'] == userId) {
        final currentUser = AppUser.fromJson(json);
        final updatedUser = currentUser.copyWith(role: role);
        _storage.setJsonMap(_sessionKey, updatedUser.toJson());
      }
    } catch (e) {
      throw AuthException(
        message: 'Failed to update user role',
        originalError: e as Exception?,
      );
    }
  }

  @override
  Future<bool> isPhoneNumberRegistered(String phoneNumber) async {
    try {
      // This would typically query your backend/Firebase
      // For now, return false (can be implemented with Firestore)
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> isEmailRegistered(String email) async {
    try {
      // This would typically query your backend/Firebase
      // For now, return false (can be implemented with Firestore)
      return false;
    } catch (e) {
      return false;
    }
  }

  // Private helper methods

  Future<void> _saveSession(AppUser user) async {
    try {
      // Save user data to local storage
      _storage.setJsonMap(_sessionKey, user.toJson());

      // Save role
      _storage.setString(_roleKey, user.role.value);

      // Save auth token
      final idToken = await _firebaseAuth.getIdToken();
      if (idToken != null) {
        await _secureStorage.writeToken(idToken);
      }
    } catch (e) {
      throw AuthException(
        message: 'Failed to save session',
        originalError: e as Exception?,
      );
    }
  }
}
