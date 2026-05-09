import 'app_user.dart';

abstract class AuthRepository {
  // Session Management
  Future<AppUser?> restoreSession();

  // Phone OTP Authentication (Firebase)
  Future<String> sendOtp({required String phoneNumber});

  Future<AppUser> verifyOtpAndSignIn({
    required String phoneNumber,
    required String otp,
    required UserRole selectedRole,
  });

  // Google Authentication (Firebase)
  Future<AppUser> signInWithGoogle({required UserRole selectedRole});

  // Email Authentication (Legacy - kept for compatibility)
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  // Logout
  Future<void> signOut();

  // Role Management
  Future<void> updateUserRole({required String userId, required UserRole role});

  // Check if phone number is already registered
  Future<bool> isPhoneNumberRegistered(String phoneNumber);

  // Check if email is already registered
  Future<bool> isEmailRegistered(String email);
}
