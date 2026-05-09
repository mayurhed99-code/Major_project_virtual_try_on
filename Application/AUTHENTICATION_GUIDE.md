# SmartWear Authentication System - Implementation Guide

## Overview

This document provides a complete guide to the production-level authentication system implemented in the SmartWear Flutter app. The system supports:

- ✅ **Phone Number OTP Authentication** (Firebase)
- ✅ **Google Sign-In** (Firebase)
- ✅ **Role-Based Access Control** (User/Admin)
- ✅ **Session Persistence** (Secure Storage)
- ✅ **Error Handling** (Production-ready)
- ✅ **Input Validation** (Phone, Email, Password)
- ✅ **Android-Only Deployment**

---

## Architecture Overview

### Clean Architecture Layers

```
Presentation Layer (UI)
  ↓
  SignInPage → AuthController (State Management with Riverpod)
  ↓
Domain Layer (Business Rules)
  ↓
  AuthRepository (Abstract Interface)
  ↓
Data Layer (Implementation)
  ↓
  AuthRepositoryImpl → FirebaseAuthService
  ↓
External Services
  ↓
  Firebase Authentication + Google Sign-In
```

### Folder Structure

```
lib/
├── main.dart                          # Firebase initialization
├── firebase_options.dart              # Firebase config (auto-generated)
├── src/
│   ├── app/
│   │   ├── app.dart                   # Main app widget
│   │   └── router/
│   │       └── app_router.dart        # GoRouter with role-based guards
│   ├── core/
│   │   ├── di/
│   │   │   └── providers.dart         # Riverpod providers (DI)
│   │   ├── errors/
│   │   │   └── auth_errors.dart       # Custom exceptions & error handling
│   │   ├── services/
│   │   │   ├── firebase_auth_service.dart  # Firebase integration
│   │   │   └── validation_service.dart     # Input validation
│   │   └── ...other services
│   └── features/
│       └── auth/
│           ├── domain/
│           │   ├── app_user.dart              # User model with role
│           │   └── auth_repository.dart       # Abstract interface
│           ├── data/
│           │   └── auth_repository_impl.dart  # Firebase implementation
│           └── presentation/
│               ├── auth_controller.dart       # State management
│               └── sign_in_page.dart         # UI with all auth methods
```

---

## Key Components

### 1. **AppUser Model** (`app_user.dart`)

Stores authenticated user information:

```dart
class AppUser {
  final String id;              // Firebase UID
  final String name;            // Display name
  final String email;           // Email address
  final String phone;           // Phone number
  final UserRole role;          // User or Admin
  final String? photoUrl;       // Profile picture from Google
}

enum UserRole { user, admin }
```

### 2. **AuthRepository Interface** (`auth_repository.dart`)

Defines all authentication operations:

```dart
abstract class AuthRepository {
  Future<AppUser?> restoreSession();
  Future<void> sendOtp({required String phoneNumber});
  Future<AppUser> verifyOtpAndSignIn({...});
  Future<AppUser> signInWithGoogle({required UserRole selectedRole});
  Future<void> signOut();
  // ... other methods
}
```

### 3. **FirebaseAuthService** (`firebase_auth_service.dart`)

Handles Firebase operations:

- **OTP**: `sendOTP()` → `verifyOTP()`
- **Google**: `signInWithGoogle()`
- **Email**: `signInWithEmail()`
- **Logout**: `signOut()`

### 4. **AuthController** (`auth_controller.dart`)

Riverpod AsyncNotifier managing authentication state:

```dart
class AuthController extends AsyncNotifier<AppUser?> {
  Future<void> sendOTP({required String phoneNumber});
  Future<void> verifyOtpAndSignIn({required String phoneNumber, ...});
  Future<void> signInWithGoogle({required UserRole selectedRole});
  Future<void> signOut();
}
```

### 5. **SignInPage UI** (`sign_in_page.dart`)

Three authentication tabs:

1. **Email Tab**: Email/password sign-in
2. **Phone OTP Tab**: 
   - Country code picker
   - Send OTP button
   - 60-second resend timer
   - OTP input verification
3. **Google Tab**: One-click Google Sign-In

All tabs support **role selection** (User/Admin).

### 6. **Role-Based Routing** (`app_router.dart`)

- `/sign-in`: Authentication page
- `/`: User dashboard
- `/admin`: Admin-only dashboard (role protected)
- Auto-redirect based on auth state and role

---

## Firebase Setup (CRITICAL)

### Complete Checklist

1. **Create Firebase Project**
   - Go to: https://console.firebase.google.com/
   - Create new project "SmartWear"

2. **Register Android App**
   - Package name: `com.example.fashion_store`
   - App nickname: "SmartWear Android"
   - Download `google-services.json`
   - Place in: `android/app/google-services.json`

3. **Enable Phone Authentication**
   - Firebase Console → Authentication → Sign-in method
   - Enable "Phone"
   - Optional: Add test phone numbers

4. **Enable Google Sign-In**
   - Firebase Console → Authentication → Sign-in method
   - Enable "Google"
   - Get SHA-1 and SHA-256 fingerprints
   - Add fingerprints to Firebase

5. **Get SHA Fingerprints** (Android Studio)
   ```bash
   # Or use Gradle
   ./gradlew signingReport
   
   # Copy SHA1 and SHA-256 to Firebase Console
   ```

6. **Generate firebase_options.dart**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=your-project-id
   ```

7. **Build and Run**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

---

## Testing Guide

### Test OTP Authentication

1. **Add test phone number (optional)**
   - Firebase Console → Authentication → Phone numbers for testing
   - Add: `+919876543210` with OTP `123456`

2. **Send OTP**
   - Open app → Phone OTP tab
   - Select country: India 🇮🇳
   - Enter phone: `9876543210`
   - Click "Send OTP"

3. **Verify OTP**
   - Receive SMS with OTP
   - Enter OTP in app
   - Select role (User/Admin)
   - Click "Verify & Continue"
   - ✅ Logged in!

### Test Google Sign-In

1. **Open app** → Google tab
2. **Click "Continue with Google"**
3. **Select your Google account**
4. **Select role** (User/Admin)
5. **✅ Logged in!**

### Test Role-Based Access

**As User:**
- Can access `/` (home)
- Can access `/cart`, `/profile`, etc.
- ❌ CANNOT access `/admin` (redirect to home)

**As Admin:**
- Can access `/` (home)
- Can access `/admin` (admin dashboard)
- Full access to all user routes

### Test Session Persistence

1. **Sign in**
2. **Close and reopen app**
3. **✅ Still logged in** (session restored from secure storage)

### Test Logout

1. **Go to Profile page**
2. **Tap Logout button**
3. **✅ Redirected to sign-in**
4. **✅ Session cleared**

---

## Validation Rules

### Phone Number Validation

- **Format**: E.164 (e.g., `+919876543210`)
- **Length**: 7-15 digits after country code
- **Auto-formatting**: `9876543210` + `91` = `+919876543210`

### Email Validation

- Standard email format with regex
- Required for email sign-in

### Password Validation (Optional)

- Minimum 8 characters
- At least one uppercase letter
- At least one lowercase letter
- At least one digit
- At least one special character

---

## Error Handling

### Common Firebase Error Codes

| Error Code | User Message | Solution |
|-----------|-----------------|----------|
| `invalid-phone-number` | Invalid phone format | Use E.164 format with country code |
| `session-expired` | Session expired | Request new OTP |
| `invalid-verification-code` | Invalid OTP | Check OTP and retry |
| `too-many-requests` | Too many requests | Wait before retrying |
| `network-request-failed` | Network error | Check internet connection |
| `cancelled-popup-request` | Sign-in cancelled | User cancelled Google sign-in |
| `wrong-password` | Incorrect password | Check password |
| `email-already-in-use` | Email already registered | Use different email or sign in |

### Error Display

- **Snackbar**: Bottom alert with error message
- **Text field**: Error text in OTP field
- **Helper text**: Resend timer countdown

---

## Security Features

### 1. **Secure Token Storage**
```dart
// Tokens stored in Android Keystore (encrypted)
await secureStorage.writeToken(idToken);
await secureStorage.readToken();
```

### 2. **Session Persistence**
```dart
// User data + role stored in SharedPreferences
// Token in FlutterSecureStorage
// Auto-restore on app launch
```

### 3. **Input Validation**
```dart
// Phone number validated before sending to Firebase
// Email format checked
// OTP must be 6 digits
```

### 4. **Role-Based Access Control**
```dart
// Admin routes protected in router
// Redirect non-admins to home
// Role checked on every navigation
```

### 5. **Firebase Security Rules**
(Configure in Firebase Console)

```json
{
  "rules": {
    "users": {
      "$uid": {
        ".read": "$uid === auth.uid",
        ".write": "$uid === auth.uid"
      }
    }
  }
}
```

---

## Deployment Configuration

### Android Manifest (`AndroidManifest.xml`)

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.READ_SMS" />
<uses-permission android:name="android.permission.RECEIVE_SMS" />
```

### Build Configuration (`build.gradle.kts`)

```gradle
android {
    minSdk = 21  // Firebase requirement
    targetSdk = 34
}

plugins {
    id("com.google.gms.google-services")
}
```

### Signing Configuration

Generate keystore for release:
```bash
keytool -genkey -v -keystore ~/key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias key -storepass PASSWORD -keypass PASSWORD
```

Update `android/app/build.gradle.kts`:
```gradle
signingConfigs {
    release {
        keyAlias = "key"
        keyPassword = "PASSWORD"
        storeFile = file("$HOME/key.jks")
        storePassword = "PASSWORD"
    }
}

buildTypes {
    release {
        signingConfig = signingConfigs.release
    }
}
```

---

## Environment Variables & Secrets

### Firebase Credentials

Store safely in Firebase Console:
- API Key
- App ID
- Messaging Sender ID
- Project ID

**Never commit** `google-services.json` to public repos!

### CI/CD Considerations

For GitHub Actions / CI:
```bash
# Encode google-services.json to base64
base64 -i android/app/google-services.json

# Store in GitHub Secrets
# Decode during build
echo $GOOGLE_SERVICES_JSON | base64 -d > android/app/google-services.json
```

---

## Troubleshooting

### Issue: "Firebase initialization failed"

**Solution:**
- Verify `firebase_options.dart` has correct credentials
- Run `flutterfire configure` again
- Check `google-services.json` is in `android/app/`

### Issue: "OTP not received"

**Solution:**
- Verify phone number includes country code
- Check SMS permissions in app settings
- Test with Firebase test number first
- Check device isn't blocking SMS

### Issue: "Google Sign-In not working"

**Solution:**
- Verify SHA-1 added to Firebase Console
- Check Google Sign-In enabled in Firebase
- Clear app data: `adb shell pm clear com.example.fashion_store`
- Rebuild APK with release key

### Issue: "Role not persisting after restart"

**Solution:**
- Verify role saved in `SharedPreferences`
- Check `AppUser.toJson()` includes role
- Verify `AppUser.fromJson()` reads role

### Issue: "Admin route accessible to users"

**Solution:**
- Check router redirect logic includes role check
- Verify `UserRole.admin` comparison works
- Test with both roles

---

## Production Checklist

- [ ] Firebase project created and configured
- [ ] `google-services.json` downloaded and placed in `android/app/`
- [ ] SHA-1 and SHA-256 fingerprints added to Firebase
- [ ] Phone authentication enabled in Firebase
- [ ] Google Sign-In enabled and configured
- [ ] `firebase_options.dart` generated via `flutterfire configure`
- [ ] AndroidManifest permissions added
- [ ] `minSdkVersion` set to 21
- [ ] Keystore created for release signing
- [ ] Tested OTP with real phone number
- [ ] Tested Google Sign-In with real Google account
- [ ] Tested role-based access control
- [ ] Tested session persistence
- [ ] Tested error scenarios
- [ ] Error messages are user-friendly
- [ ] No hardcoded credentials or secrets
- [ ] `google-services.json` excluded from version control
- [ ] Built release APK: `flutter build apk --release`

---

## Future Enhancements

1. **Biometric Authentication**
   - Face/Fingerprint unlock
   - Package: `local_auth`

2. **Email Verification**
   - Verify email with link
   - Prevent spam registrations

3. **Phone Number Verification**
   - Block unverified numbers
   - Re-verify periodically

4. **Multi-Factor Authentication (MFA)**
   - Require both OTP and password
   - Backup codes for account recovery

5. **Social Login**
   - Facebook, Apple, GitHub
   - Link multiple providers

6. **Admin Features**
   - User management dashboard
   - Analytics and reporting
   - Role-based permissions UI

---

## Useful Links

- **Firebase Console**: https://console.firebase.google.com/
- **FlutterFire Docs**: https://firebase.flutter.dev/
- **Firebase Auth Docs**: https://firebase.google.com/docs/auth
- **GoRouter Docs**: https://pub.dev/packages/go_router
- **Riverpod Docs**: https://riverpod.dev/
- **Android Permissions**: https://developer.android.com/training/permissions

---

## Support & Issues

### Firebase Issues
- Check Firebase Console for service status
- Review Firebase error messages in Logcat
- Enable Firebase Debug Logging: `FirebaseAuth.instance.setLanguageCode('en')`

### Flutter Issues
- Check Flutter logs: `flutter logs`
- Verify pubspec.yaml dependencies: `flutter pub get`
- Clear build: `flutter clean`

### Android Issues
- Check AndroidManifest.xml syntax
- Verify `google-services.json` content
- Check Android Studio build output

---

**Last Updated**: May 2026
**Status**: Production Ready ✅
