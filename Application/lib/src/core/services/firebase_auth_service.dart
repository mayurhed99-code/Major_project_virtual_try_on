import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../errors/auth_errors.dart';
import 'validation_service.dart';

/// Firebase Authentication Service
/// Handles all Firebase Auth operations
class FirebaseAuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  // OTP verification ID storage
  String? _verificationId;

  /// Send OTP to phone number
  /// Returns: verification ID (for testing only, not used in production)
  Future<void> sendOTP({required String phoneNumber}) async {
    try {
      // Validate phone number format
      if (!PhoneNumberValidator.isValidE164(phoneNumber)) {
        throw AuthException(
          message: 'Invalid phone number format. Please use E.164 format.',
          code: 'invalid-phone-number',
        );
      }

      // Send verification code
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) {
          // Auto-complete on Android (rarely triggered)
          // You can auto-sign in here
        },
        verificationFailed: (FirebaseAuthException e) {
          throw _handleFirebaseException(e);
        },
        codeSent: (String verificationId, int? resendToken) {
          // Store verification ID for later use
          _verificationId = verificationId;
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(minutes: 2),
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: 'Failed to send OTP. Please try again.',
        originalError: e as Exception?,
      );
    }
  }

  /// Verify OTP and return Firebase user
  Future<User> verifyOTP({required String otp, String? verificationId}) async {
    try {
      if ((verificationId ?? _verificationId) == null) {
        throw AuthException(
          message: 'Session expired. Please request OTP again.',
          code: 'session-expired',
        );
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId ?? _verificationId!,
        smsCode: otp,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      return userCredential.user!;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseException(e);
    } catch (e) {
      throw AuthException(
        message: 'Failed to verify OTP. Please try again.',
        originalError: e as Exception?,
      );
    }
  }

  /// Sign in with Google
  Future<User> signInWithGoogle() async {
    try {
      // Trigger Google Sign-In
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw AuthException(
          message: 'Google sign-in cancelled',
          code: 'cancelled-popup-request',
        );
      }

      // Get Google Auth token
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      return userCredential.user!;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: 'Failed to sign in with Google',
        originalError: e as Exception?,
      );
    }
  }

  /// Sign in with email and password
  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      if (!EmailValidator.isValid(email)) {
        throw AuthException(
          message: 'Invalid email format',
          code: 'invalid-email',
        );
      }

      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return userCredential.user!;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseException(e);
    } catch (e) {
      throw AuthException(
        message: 'Failed to sign in',
        originalError: e as Exception?,
      );
    }
  }

  /// Get current Firebase user
  User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
      _verificationId = null;
    } catch (e) {
      throw AuthException(
        message: 'Failed to sign out',
        originalError: e as Exception?,
      );
    }
  }

  /// Handle Firebase exceptions and convert to AuthException
  AuthException _handleFirebaseException(FirebaseAuthException e) {
    final message = AuthErrorHandler.getErrorMessage(e.code);
    return AuthException(message: message, code: e.code, originalError: e);
  }

  /// Get user's ID token
  Future<String?> getIdToken() async {
    return _firebaseAuth.currentUser?.getIdToken();
  }

  /// Reload user
  Future<void> reloadUser() async {
    await _firebaseAuth.currentUser?.reload();
  }
}
