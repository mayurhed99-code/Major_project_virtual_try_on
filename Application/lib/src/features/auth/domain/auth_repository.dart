import 'app_user.dart';

abstract class AuthRepository {
  Future<AppUser?> restoreSession();

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AppUser> signInWithPhone({required String phone, required String otp});

  Future<AppUser> signInWithGoogle();

  Future<void> signOut();
}
