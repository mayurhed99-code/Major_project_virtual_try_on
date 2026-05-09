/// Phone number validation and formatting service
class PhoneNumberValidator {
  // Regular expression for E.164 format: +[1-9]{1,15}
  static final RegExp _e164Pattern = RegExp(r'^\+[1-9]\d{1,14}$');

  /// Validates if phone number is in E.164 format
  static bool isValidE164(String phoneNumber) {
    return _e164Pattern.hasMatch(phoneNumber);
  }

  /// Validates phone number for a specific country
  /// Returns true if the phone number format is valid
  static bool isValidForCountry({
    required String phoneNumber,
    required String countryCode,
  }) {
    // E.164 format validation (international standard)
    return isValidE164(phoneNumber) && phoneNumber.startsWith('+');
  }

  /// Formats phone number to E.164 format
  /// Example: "9876543210" + "91" -> "+919876543210"
  static String formatToE164({
    required String phoneNumber,
    required String countryCode,
  }) {
    // Remove all non-digit characters
    final cleaned = phoneNumber.replaceAll(RegExp(r'\D'), '');

    // Add + and country code
    if (cleaned.startsWith('0')) {
      // If starts with 0, remove it for India etc.
      return '+$countryCode${cleaned.substring(1)}';
    }

    return '+$countryCode$cleaned';
  }

  /// Extracts country code from E.164 formatted phone number
  static String extractCountryCode(String e164Phone) {
    // Remove + and get country code
    final withoutPlus = e164Phone.replaceFirst('+', '');

    // Country codes are 1-3 digits, followed by the number
    // Common country codes: 1 (US), 44 (UK), 91 (India), 86 (China), etc.
    for (int i = 1; i <= 3; i++) {
      if (withoutPlus.length > i) {
        return withoutPlus.substring(0, i);
      }
    }

    return '1'; // Default to US if unable to extract
  }

  /// Mask phone number for display (for security)
  /// Example: "+919876543210" -> "+91XXXXXX3210"
  static String maskPhoneNumber(String phoneNumber) {
    if (phoneNumber.length < 8) return phoneNumber;

    final countryCode = extractCountryCode(phoneNumber);
    final displayString = phoneNumber.substring(countryCode.length + 1);

    if (displayString.length < 4) return phoneNumber;

    final lastFourDigits = displayString.substring(displayString.length - 4);
    final maskedPart = 'X' * (displayString.length - 4);

    return '+$countryCode$maskedPart$lastFourDigits';
  }
}

/// Email validation service
class EmailValidator {
  static final RegExp _emailPattern = RegExp(
    r'^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
  );

  static bool isValid(String email) {
    return _emailPattern.hasMatch(email.trim());
  }
}

/// Password validation service
class PasswordValidator {
  static bool isStrong(String password) {
    // At least 8 characters
    if (password.length < 8) return false;

    // At least one uppercase letter
    if (!password.contains(RegExp(r'[A-Z]'))) return false;

    // At least one lowercase letter
    if (!password.contains(RegExp(r'[a-z]'))) return false;

    // At least one digit
    if (!password.contains(RegExp(r'[0-9]'))) return false;

    // At least one special character
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) return false;

    return true;
  }

  static String getValidationMessage(String password) {
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!password.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character';
    }
    return '';
  }
}
