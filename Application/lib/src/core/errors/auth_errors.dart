/// Custom authentication exceptions
class AuthException implements Exception {
  const AuthException({required this.message, this.code, this.originalError});

  final String message;
  final String? code;
  final Exception? originalError;

  @override
  String toString() => message;
}

/// Firebase-specific error codes mapping to user-friendly messages
class AuthErrorHandler {
  static String getErrorMessage(String? errorCode) {
    return switch (errorCode) {
      'invalid-phone-number' =>
        'Please enter a valid phone number with country code',
      'phone-number-already-exists' =>
        'This phone number is already registered',
      'too-many-requests' => 'Too many OTP requests. Please try again later',
      'session-expired' => 'Session expired. Please request a new OTP',
      'invalid-verification-code' => 'Invalid OTP. Please check and try again',
      'network-request-failed' =>
        'Network error. Please check your internet connection',
      'invalid-api-key' =>
        'Application configuration error. Please contact support',
      'operation-not-allowed' => 'This authentication method is not enabled',
      'user-disabled' =>
        'Your account has been disabled. Please contact support',
      'user-not-found' => 'User not found. Please sign up first',
      'wrong-password' => 'Incorrect password',
      'email-already-in-use' =>
        'Email is already registered. Please sign in or use another email',
      'invalid-email' => 'Please enter a valid email address',
      'weak-password' => 'Password should be at least 6 characters long',
      'account-exists-with-different-credential' =>
        'Account already exists with a different sign-in method',
      'cancelled-popup-request' => 'Google sign-in was cancelled',
      'popup-closed-by-user' => 'Sign-in window was closed',
      null => 'An error occurred. Please try again',
      '' => 'An error occurred. Please try again',
      _ => 'Authentication error: $errorCode',
    };
  }

  static String? getErrorCode(String message) {
    if (message.contains('invalid-phone-number')) {
      return 'invalid-phone-number';
    } else if (message.contains('phone-number-already-exists')) {
      return 'phone-number-already-exists';
    } else if (message.contains('too-many-requests')) {
      return 'too-many-requests';
    } else if (message.contains('session-expired')) {
      return 'session-expired';
    } else if (message.contains('invalid-verification-code')) {
      return 'invalid-verification-code';
    } else if (message.contains('network')) {
      return 'network-request-failed';
    }
    return null;
  }
}
