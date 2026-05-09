import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../domain/app_user.dart';

class AuthController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() {
    return ref.read(authRepositoryProvider).restoreSession();
  }

  // Phone OTP Flow
  Future<void> sendOTP({required String phoneNumber}) async {
    try {
      await ref.read(authRepositoryProvider).sendOtp(phoneNumber: phoneNumber);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> verifyOtpAndSignIn({
    required String phoneNumber,
    required String otp,
    required UserRole selectedRole,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .verifyOtpAndSignIn(
            phoneNumber: phoneNumber,
            otp: otp,
            selectedRole: selectedRole,
          ),
    );
  }

  // Google Authentication
  Future<void> signInWithGoogle({required UserRole selectedRole}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .signInWithGoogle(selectedRole: selectedRole),
    );
  }

  // Email Authentication (Legacy)
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .signInWithEmail(email: email, password: password),
    );
  }

  // Logout
  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(null);
  }

  // Role Management
  Future<void> updateUserRole({
    required String userId,
    required UserRole role,
  }) async {
    try {
      await ref
          .read(authRepositoryProvider)
          .updateUserRole(userId: userId, role: role);

      // Update the current state
      final currentUser = state.maybeWhen(
        data: (user) => user,
        orElse: () => null,
      );

      if (currentUser != null) {
        state = AsyncData(currentUser.copyWith(role: role));
      }
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }
}
