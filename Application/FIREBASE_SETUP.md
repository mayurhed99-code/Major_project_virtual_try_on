# Firebase Authentication Setup Guide for Flutter

Complete production-level Firebase Authentication setup for the SmartWear Fashion App with OTP and Google Sign-In.

## Table of Contents
1. [Firebase Project Creation](#firebase-project-creation)
2. [OTP Authentication Setup](#otp-authentication-setup)
3. [Google Sign-In Setup](#google-sign-in-setup)
4. [Android Configuration](#android-configuration)
5. [Deployment & Testing](#deployment--testing)
6. [Troubleshooting](#troubleshooting)

---

## Firebase Project Creation

### Step 1: Create a Firebase Project

1. **Go to Firebase Console**: https://console.firebase.google.com/
2. **Click "Add project"**
3. **Project Name**: Enter "SmartWear" (or your app name)
4. **Accept terms** and click "Create project"
5. **Wait** for project initialization (~2-3 minutes)

### Step 2: Register Your Android App

1. **In Firebase Console**, click **Project Settings** (gear icon)
2. **Go to "Your apps" section**
3. **Click "Add app"** → Select **Android**
4. **Enter Package Name**: `com.example.fashion_store`
5. **App Nickname** (optional): "SmartWear Android"
6. **Click "Register app"**

---

## OTP Authentication Setup

### Step 1: Enable Phone Authentication

1. **In Firebase Console**, go to **Authentication** (left sidebar)
2. **Click "Get started"** (if first time)
3. **Go to "Sign-in method" tab**
4. **Click "Phone"**
5. **Enable Phone** → Click **Save**

### Step 2: Configure Android Phone Authentication

1. **Still in "Sign-in method" tab**, find **Phone** method
2. **Click the settings icon (if available)**
3. **Enable "Safety Net" (for Android security)**
4. **Note**: OTP will be delivered via SMS to real phone numbers

### Step 3: Allow Test Phone Numbers (Development Only)

1. **Go to Authentication** → **Phone numbers for testing**
2. **Add test phone numbers:**
   - Country: India (+91)
   - Phone: `9876543210`
   - One-time password: `123456`
3. **Click "Add"**
4. **Repeat for other test numbers as needed**

---

## Google Sign-In Setup

### Step 1: Get SHA-1 and SHA-256 Certificates

These are required for Google authentication security.

**Option A: Using Android Studio**
1. **Open Project** in Android Studio
2. **File** → **Project Structure** → **Modules** → **app**
3. **Tasks** → **android** → **signingReport**
4. **Run** (Shift+F10 or Run button)
5. **Copy SHA-1 and SHA-256** from build output

**Option B: Using Keytool (Command Line)**
```bash
# For debug key
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

# For release key (if you have one)
keytool -list -v -keystore /path/to/keystore.jks
```

**Example Output:**
```
SHA1: AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD
SHA-256: AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99
```

### Step 2: Add SHA Certificates to Firebase

1. **Go to Firebase Console** → **Project Settings**
2. **Go to "Your apps"** → Select your Android app
3. **Scroll down to "SHA certificate fingerprints"**
4. **Click "Add fingerprint"**
5. **Paste your SHA-1** → **Save**
6. **Click "Add fingerprint"** again
7. **Paste your SHA-256** → **Save**

### Step 3: Enable Google Sign-In Provider

1. **In Firebase Console**, go to **Authentication**
2. **Click "Sign-in method"** tab
3. **Find "Google"** in the list
4. **Click the Google option**
5. **Enable it** (toggle switch)
6. **Select a "Support email"** (your email)
7. **Click "Save"**

---

## Android Configuration

### Step 1: Download google-services.json

1. **In Firebase Console**, go to **Project Settings**
2. **Select your Android app**
3. **Look for "google-services.json"** download button at the bottom
4. **Click "Download google-services.json"**

### Step 2: Place google-services.json

1. **Navigate to your project**: `android/app/`
2. **Paste `google-services.json`** into `android/app/`
3. **File structure should be:**
   ```
   android/
   └── app/
       ├── build.gradle.kts
       ├── google-services.json  ← HERE
       └── src/
   ```

### Step 3: Verify Android Manifest Permissions

Check that these permissions exist in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.READ_SMS" />
<uses-permission android:name="android.permission.RECEIVE_SMS" />
```

### Step 4: Configure Firebase SDK Version (Optional)

If you encounter dependency issues, you can pin Firebase versions in `android/app/build.gradle.kts`:

```gradle
android {
    // ... existing config
}

dependencies {
    // Firebase versions can be pinned here if needed
    // implementation 'com.google.firebase:firebase-auth:4.15.3'
    // implementation 'com.google.firebase:firebase-core:4.8.1'
}
```

---

## Flutter Setup

### Step 1: Generate firebase_options.dart

Run FlutterFire CLI to auto-generate Firebase configuration:

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Generate Firebase config
flutterfire configure --project=your-firebase-project-id
```

**This will:**
- Create `lib/firebase_options.dart` automatically
- Configure Android with correct Firebase credentials
- Set up iOS (if multi-platform)

### Step 2: Run the App

```bash
flutter pub get
flutter run
```

---

## Deployment & Testing

### Testing OTP Authentication

1. **Open app** on Android device/emulator
2. **Enter a test phone number** (e.g., `+919876543210`)
3. **Click "Send OTP"**
4. **You'll receive SMS** (or see prompt on test device)
5. **Enter test OTP**: `123456`
6. **Select role** (User/Admin)
7. **Click "Sign In"**

### Testing Google Sign-In

1. **Open app**
2. **Click "Continue with Google"**
3. **Select your Google account**
4. **Select role** (User/Admin)
5. **You'll be signed in**

### Testing with Real Phone Numbers

1. **Skip adding to test numbers**
2. **Enter a real phone number** with country code
3. **Click "Send OTP"**
4. **You'll receive real SMS** (costs apply based on Firebase plan)
5. **Enter the OTP received**
6. **Sign in**

---

## Troubleshooting

### Issue 1: "google-services.json not found"

**Solution:**
```bash
# Make sure file is in correct location
# File should be at: android/app/google-services.json

# If missing, download from Firebase Console again
# Then run:
flutter clean
flutter pub get
flutter run
```

### Issue 2: "Invalid API key" Error

**Solution:**
- Re-download `google-services.json`
- Ensure you downloaded from the correct Firebase project
- Delete old file and place new one
- Run `flutter clean`

### Issue 3: "OTP not received"

**Solutions:**
- Check if phone number includes country code (e.g., `+91` for India)
- Ensure number is in E.164 format
- If using test number, verify it's added in Firebase Console
- Check device SMS permissions
- Verify SMS isn't being blocked by device security

### Issue 4: "Google Sign-In shows authentication error"

**Solutions:**
- Verify **SHA-1 fingerprint** is added to Firebase
- Check if Google Sign-In is **enabled** in Firebase Console
- Clear app data and try again:
  ```bash
  adb shell pm clear com.example.fashion_store
  ```
- Ensure `google-services.json` is correct

### Issue 5: "Firebase not initializing"

**Solution:**
- Verify Firebase initialization in `main.dart`:
  ```dart
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  ```
- Check `firebase_options.dart` has correct credentials
- Run `flutterfire configure` again

### Issue 6: "Too many requests" Error

**Reason**: Firebase limits OTP requests (10 per minute per phone number by default)

**Solution:**
- Wait before sending another OTP
- Implement UI timer to prevent rapid requests
- For production, contact Firebase support to increase limits

---

## Common Firebase Mistakes

### ❌ **Mistake 1**: SHA-1 not added to Firebase

**Impact**: Google Sign-In fails silently

**Fix**: Add both SHA-1 and SHA-256 fingerprints

### ❌ **Mistake 2**: Permissions not added to AndroidManifest

**Impact**: OTP and network operations fail

**Fix**: Ensure `INTERNET` and SMS permissions are present

### ❌ **Mistake 3**: Forgetting to download google-services.json

**Impact**: Firebase initialization fails with cryptic errors

**Fix**: Download from Firebase Console and place in `android/app/`

### ❌ **Mistake 4**: Using wrong package name

**Impact**: google-services.json won't work

**Fix**: Register app with exact package name: `com.example.fashion_store`

### ❌ **Mistake 5**: Not enabling authentication methods

**Impact**: Sign-in methods not available

**Fix**: Enable Phone and Google in Firebase Console → Authentication → Sign-in methods

---

## Production Checklist

- [ ] Firebase project created
- [ ] Android app registered with correct package name
- [ ] SHA-1 and SHA-256 fingerprints added
- [ ] google-services.json downloaded and placed
- [ ] Phone authentication enabled in Firebase
- [ ] Google Sign-In enabled in Firebase
- [ ] AndroidManifest.xml permissions updated
- [ ] firebase_options.dart generated via flutterfire CLI
- [ ] main.dart initializes Firebase
- [ ] OTP tested with test number
- [ ] Google Sign-In tested
- [ ] Real phone OTP tested (optional)
- [ ] Error handling tested
- [ ] Role-based routing working

---

## Additional Resources

- **Firebase Console**: https://console.firebase.google.com/
- **FlutterFire Docs**: https://firebase.flutter.dev/
- **Firebase Auth Docs**: https://firebase.google.com/docs/auth
- **Google Sign-In Docs**: https://pub.dev/packages/google_sign_in
- **E.164 Phone Format**: https://en.wikipedia.org/wiki/E.164

---

## Support

For issues with:
- **Firebase**: Go to Firebase Console → Support
- **Flutter**: Check https://stackoverflow.com with tag `flutter`
- **Google Sign-In**: Check pub.dev/packages/google_sign_in issues
