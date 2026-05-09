# 🎨 Authentication System Architecture & Diagrams

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      USER INTERFACE LAYER                       │
│                                                                 │
│  ┌──────────────────┬──────────────────┬──────────────────┐    │
│  │   Email Sign-in  │  Phone OTP Flow  │  Google Sign-in  │    │
│  │  (Simple form)   │  (Country picker)│  (One-click)     │    │
│  │                  │  (OTP timer)     │                  │    │
│  │                  │  (Resend btn)    │                  │    │
│  └────────┬─────────┴────────┬─────────┴────────┬─────────┘    │
│           │                  │                  │              │
│  ┌────────▼──────────────────▼──────────────────▼─────────┐    │
│  │         Role Selection (User/Admin)                    │    │
│  └──────────────────────────┬──────────────────────────────┘    │
│                             │                                   │
└─────────────────────────────┼───────────────────────────────────┘
                              │
┌─────────────────────────────┼───────────────────────────────────┐
│                    STATE MANAGEMENT LAYER                       │
│                    (Riverpod AsyncNotifier)                     │
│                                                                 │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │          AuthController (AsyncNotifier)                 │   │
│  │  • sendOTP(phoneNumber)                                 │   │
│  │  • verifyOtpAndSignIn(phone, otp, role)                │   │
│  │  • signInWithGoogle(role)                              │   │
│  │  • signInWithEmail(email, password)                    │   │
│  │  • signOut()                                           │   │
│  │  • updateUserRole(userId, role)                        │   │
│  └────────────────┬────────────────────────────────────────┘   │
│                   │ Manages                                     │
│  ┌────────────────▼────────────────────────────────────────┐   │
│  │        AuthState: AppUser? (nullable)                   │   │
│  │  • AsyncValue<AppUser?>                                │   │
│  │  • Loading, Error, Data states                         │   │
│  └────────────────────────────────────────────────────────┘   │
│                                                                 │
└─────────────────────────────┬───────────────────────────────────┘
                              │
┌─────────────────────────────┼───────────────────────────────────┐
│              DOMAIN LAYER (Business Rules)                      │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐    │
│  │  AppUser {id, name, email, phone, role, photoUrl}     │    │
│  │                                                        │    │
│  │  UserRole enum: user | admin                          │    │
│  └────────────────────────────────────────────────────────┘    │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐    │
│  │         AuthRepository (Abstract Interface)            │    │
│  │  • restoreSession()                                    │    │
│  │  • sendOtp()                                           │    │
│  │  • verifyOtpAndSignIn()                                │    │
│  │  • signInWithGoogle()                                  │    │
│  │  • signOut()                                           │    │
│  └──────────────┬───────────────────────────────────────┘    │
│                 │ Implemented by                               │
│                 │ DI Provider                                  │
│                 │ authRepositoryProvider                       │
│                                                                 │
└─────────────────┼──────────────────────────────────────────────┘
                  │
┌─────────────────┼──────────────────────────────────────────────┐
│              DATA LAYER (Implementation)                        │
│                                                                 │
│  ┌──────────────▼──────────────────────────────────────────┐   │
│  │      AuthRepositoryImpl (Firebase Impl)                  │   │
│  │  ✓ Implements AuthRepository                            │   │
│  │  ✓ Uses FirebaseAuthService                             │   │
│  │  ✓ Saves sessions to LocalStorage + SecureStorage       │   │
│  │  ✓ Handles role persistence                             │   │
│  └──────────────┬───────────────────────────────────────┬──┘   │
│                 │                                       │       │
│  ┌──────────────▼──────┐        ┌────────────────────┬─▼───┐   │
│  │ LocalStorageService │        │ SecureStorage      │     │   │
│  │ • SharedPreferences │        │ • Android Keystore │     │   │
│  │ • User data         │        │ • Auth tokens      │     │   │
│  │ • Role              │        │ • Encrypted        │     │   │
│  └─────────────────────┘        └────────────────────┘     │   │
│                                                             │   │
│  ┌────────────────────────────────────────────────────┐    │   │
│  │      FirebaseAuthService (Firebase SDK Wrapper)    │    │   │
│  │  ✓ sendOTP(phoneNumber)                            │    │   │
│  │  ✓ verifyOTP(otp)                                  │    │   │
│  │  ✓ signInWithGoogle()                              │    │   │
│  │  ✓ signInWithEmail(email, password)                │    │   │
│  │  ✓ signOut()                                       │    │   │
│  │  ✓ getIdToken()                                    │    │   │
│  └────────────────┬───────────────────────────────────┘    │   │
│                   │                                         │   │
└───────────────────┼──────────────────────────┬──────────────┘   │
                    │                          │                  │
┌───────────────────┼──────────────────────────┼────────────────┐ │
│    EXTERNAL SERVICES (Firebase + Google)     │                │ │
│                                              │                │ │
│  ┌──────────────────────────┐  ┌──────────┬─▼────────────┐   │ │
│  │  Firebase Authentication │  │ Google   │ OAuth 2.0    │   │ │
│  │  • Phone OTP via SMS     │  │ Sign-In  │ • Access      │   │ │
│  │  • Email/Password Auth   │  │ • Select │   Token      │   │ │
│  │  • ID Token management   │  │   Account│ • ID Token   │   │ │
│  │  • User Management       │  │ • Email  │ • Refresh    │   │ │
│  └──────────────────────────┘  │ • Photo  │   Token      │   │ │
│                                 └──────────┴──────────────┘   │ │
│                                                                │ │
└────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Flow - OTP Authentication

```
User taps "Send OTP"
    ↓
SignInPage calls sendOTP(phoneNumber)
    ↓
AuthController.sendOTP()
    ↓
AuthRepository.sendOtp()
    ↓
AuthRepositoryImpl.sendOtp()
    ↓
FirebaseAuthService.sendOTP()
    ↓
Firebase SMS Service (sends real SMS)
    ↓
User receives SMS with OTP
    ↓
User enters OTP in app
    ↓
User taps "Verify & Continue"
    ↓
SignInPage calls verifyOtpAndSignIn(phone, otp, role)
    ↓
AuthController.verifyOtpAndSignIn()
    ↓
AuthRepository.verifyOtpAndSignIn()
    ↓
AuthRepositoryImpl.verifyOtpAndSignIn()
    ↓
FirebaseAuthService.verifyOTP()
    ↓
Firebase verifies OTP → Creates Firebase User
    ↓
AuthRepositoryImpl creates AppUser(firebaseUser)
    ↓
Saves to SecureStorage (token) + LocalStorage (user data + role)
    ↓
Returns AppUser to AuthController
    ↓
AuthController updates state → AsyncData<AppUser>
    ↓
UI rebuilds → Shows logged in state
    ↓
Router detects auth state → Redirects to home (/)
    ✅ Logged in!
```

---

## Data Flow - Google Sign-In

```
User taps "Continue with Google"
    ↓
SignInPage calls signInWithGoogle(role)
    ↓
AuthController.signInWithGoogle()
    ↓
AuthRepository.signInWithGoogle()
    ↓
AuthRepositoryImpl.signInWithGoogle()
    ↓
FirebaseAuthService.signInWithGoogle()
    ↓
Google Sign-In SDK shows account picker
    ↓
User selects account
    ↓
Google returns credentials (access token, ID token)
    ↓
Firebase authenticates with Google credentials
    ↓
Firebase creates/updates user with Google account info
    ↓
Firebase returns authenticated user
    ↓
AuthRepositoryImpl creates AppUser(firebaseUser, role)
    ↓
Saves to storage (token + user data + role)
    ↓
Returns AppUser to AuthController
    ↓
AuthController updates state → AsyncData<AppUser>
    ↓
UI rebuilds
    ↓
Router redirects based on role
    ✅ Logged in!
```

---

## State Management Flow (Riverpod)

```
┌─────────────────────────────┐
│    authControllerProvider   │
│  (AsyncNotifierProvider)    │
└──────────────┬──────────────┘
               │ Creates
┌──────────────▼──────────────┐
│    AuthController           │
│  • build() - initial load   │
│  • sendOTP()                │
│  • verifyOtpAndSignIn()     │
│  • signInWithGoogle()       │
│  • signOut()                │
└──────────────┬──────────────┘
               │ Manages
┌──────────────▼──────────────┐
│  AppUser? (Async State)     │
├─ AsyncData<AppUser>         │
├─ AsyncError<AppUser>        │
└─ AsyncLoading<AppUser>      │
        │
        ├─ Data State:
        │  ✓ User logged in
        │  ✓ Display user info
        │  ✓ Allow auth actions
        │
        ├─ Error State:
        │  ✗ Show error message
        │  ✗ Disable buttons
        │  ✗ Allow retry
        │
        └─ Loading State:
           ⏳ Show spinner
           ⏳ Disable buttons
           ⏳ "Signing in..." text

               │
               ├─ UI watches via ref.watch()
               │
               └─ UI rebuilds on state change
                  → Router detects auth
                  → Redirect logic applied
```

---

## Role-Based Routing

```
┌─────────────────────────┐
│   GoRouter              │
│   (with role guards)    │
└──────────┬──────────────┘
           │ Redirect Logic:
           │
    ┌──────▼─────────┐
    │ Is loading?    │ YES → Show /splash
    └──────┬─────────┘
           │ NO
    ┌──────▼──────────────┐
    │ Is signed in?       │ NO → Go to /sign-in
    └──────┬──────────────┘
           │ YES
    ┌──────▼──────────────────┐
    │ Current route starts    │
    │ with /admin?            │
    └──────┬──────────────────┘
           │ YES
    ┌──────▼──────────────────┐
    │ User.role == admin?     │ NO → Redirect to /
    │                         │
    └──────┬──────────────────┘
           │ YES
    ┌──────▼──────────────────┐
    │ Allow access to route   │ ✅
    └────────────────────────┘

Available Routes:
✓ / (home)              - All users
✓ /search               - All users
✓ /cart                 - All users
✓ /profile              - All users
✓ /product/:id          - All users
✓ /checkout             - All users
✓ /orders               - All users
✓ /admin                - Admin only ⚠️
✓ /sign-in              - Unauthenticated
✓ /splash               - Loading state
```

---

## Class Relationships (UML-like)

```
┌─────────────────────┐
│    AppUser          │
├─────────────────────┤
│ - id: String        │
│ - name: String      │
│ - email: String     │
│ - phone: String     │
│ - role: UserRole    │ ← ┐
│ - photoUrl?: String │   │
├─────────────────────┤   │ Uses
│ + toJson()          │   │
│ + fromJson()        │   │
│ + copyWith()        │   │
└─────────────────────┘   │
                          │
                    ┌─────▼────────────────┐
                    │   UserRole enum      │
                    ├──────────────────────┤
                    │ • user               │
                    │ • admin              │
                    ├──────────────────────┤
                    │ + displayName        │
                    │ + value              │
                    │ + fromString()       │
                    └──────────────────────┘


┌──────────────────────────────┐
│ AuthRepository (abstract)     │
├──────────────────────────────┤
│ + restoreSession()            │
│ + sendOtp()                   │
│ + verifyOtpAndSignIn()        │
│ + signInWithGoogle()          │
│ + signOut()                   │
│ + updateUserRole()            │
└──────────────────────────────┘
          ▲ implements
          │
          │
┌─────────┴──────────────────────┐
│ AuthRepositoryImpl              │
├────────────────────────────────┤
│ - storage: LocalStorageService │
│ - secureStorage: ...           │
│ - firebaseAuth: ...            │
├────────────────────────────────┤
│ + _saveSession()               │
│ + _handleFirebaseException()   │
└────────────────────────────────┘
          uses
          │
┌─────────▼──────────────────────────┐
│ FirebaseAuthService                │
├────────────────────────────────────┤
│ - firebaseAuth: FirebaseAuth       │
│ - googleSignIn: GoogleSignIn       │
│ - verificationId?: String          │
├────────────────────────────────────┤
│ + sendOTP()                        │
│ + verifyOTP()                      │
│ + signInWithGoogle()               │
│ + signInWithEmail()                │
│ + signOut()                        │
│ + getIdToken()                     │
└────────────────────────────────────┘
          uses (Firebase SDK)
          │
    ┌─────▼─────┐
    │  Firebase │
    │   Auth    │
    └───────────┘
```

---

## Storage Architecture

```
┌────────────────────────────────────────────┐
│         Session Management                 │
└────────────────────────────────────────────┘

┌──────────────────────┐   ┌──────────────────────────┐
│  SharedPreferences   │   │  FlutterSecureStorage    │
│  (Local Storage)     │   │  (Android Keystore)      │
├──────────────────────┤   ├──────────────────────────┤
│ • User JSON          │   │ • Firebase ID Token      │
│ • User ID            │   │ • Auth Token             │
│ • User Name          │   │ • Encrypted at rest      │
│ • User Email         │   │ • Platform specific      │
│ • User Phone         │   │                          │
│ • User Role          │   │ Security: ⭐⭐⭐⭐⭐       │
│ • Photo URL          │   │                          │
│                      │   │                          │
│ Security: ⭐⭐        │   │                          │
│ Plain text (readable)│   │                          │
└──────────────────────┘   └──────────────────────────┘
        │                           │
        │       On App Startup      │
        └─────────────┬─────────────┘
                      │
                ┌─────▼────────┐
                │ Restore       │
                │ Session       │
                │ (Optional)    │
                └───────────────┘
                      │
              ┌───────┴────────┐
              │                │
        ┌─────▼─────┐    ┌────▼──────┐
        │ Token OK? │ NO │ Clear All  │
        └─────┬─────┘    └───────────┘
              │ YES
        ┌─────▼──────────┐
        │ Load User Info │
        │ Load Role      │
        └─────┬──────────┘
              │
        ┌─────▼─────────────┐
        │ Create AppUser    │
        │ Instance          │
        └─────┬─────────────┘
              │
        ┌─────▼──────────┐
        │ ✅ Logged In   │
        │ Already!       │
        └────────────────┘
```

---

## Error Handling Flow

```
┌──────────────────┐
│ Firebase Error   │
│ (from SDK)       │
└────────┬─────────┘
         │
    ┌────▼──────────────────┐
    │ FirebaseAuthService   │
    │ catches exception      │
    └────┬───────────────────┘
         │
    ┌────▼────────────────────────┐
    │ _handleFirebaseException()   │
    │ • Get error code             │
    │ • Map to AuthException       │
    └────┬───────────────────────┘
         │
    ┌────▼───────────────────────┐
    │ AuthErrorHandler.           │
    │ getErrorMessage(code)       │
    │ • Return user-friendly msg  │
    └────┬─────────────────────────┘
         │
    ┌────▼────────────────────┐
    │ Throw AuthException      │
    │ with user message        │
    └────┬────────────────────┘
         │
    ┌────▼──────────────────┐
    │ AuthRepositoryImpl     │
    │ catches, re-throws    │
    └────┬───────────────────┘
         │
    ┌────▼──────────────────┐
    │ AuthController        │
    │ catches, sets Error   │
    │ state                 │
    └────┬───────────────────┘
         │
    ┌────▼───────────────────┐
    │ UI (SignInPage)        │
    │ • Shows snackbar       │
    │ • Shows error text     │
    │ • Enables retry        │
    └────────────────────────┘
```

---

## Session Lifecycle

```
No Session
    ↓ User logs in
├─ Verify credentials (Firebase)
├─ Create Firebase User
├─ Get ID Token
├─ Create AppUser object
├─ Save to SecureStorage (token)
├─ Save to LocalStorage (user + role)
│
Session Exists (Authenticated)
    ├─ User can access app
    ├─ User can access routes (role-based)
    ├─ User can perform actions
    ├─ ID Token auto-refreshed by Firebase
    │
    └─ Option 1: User logs out
         ├─ Clear SecureStorage
         ├─ Clear LocalStorage
         ├─ Firebase.signOut()
         └─ Return to /sign-in
    
    └─ Option 2: Session expires
         ├─ Firebase SDK handles refresh
         ├─ Get new token
         └─ Continue using app
    
    └─ Option 3: User force-closes app
         └─ On restart:
             ├─ Check for stored token
             ├─ Token exists?
             │   ├─ YES: Restore session
             │   └─ NO: Go to sign-in
             └─ ✅ Session restored
```

---

## Component Interaction Diagram

```
┌────────────────────────────────────────────────────────────┐
│                   SignInPage                               │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐       │
│  │ Email Form   │ │ OTP Form     │ │ Google Form  │       │
│  │ + Role Sel   │ │ + CountryPick│ │ + Role Sel   │       │
│  └──────┬───────┘ └──────┬───────┘ └──────┬───────┘       │
│         │                │                │               │
│  ┌──────▼────────────────▼────────────────▼────────────┐  │
│  │         Call AuthController methods                 │  │
│  │  • sendOTP()                                         │  │
│  │  • verifyOtpAndSignIn()                              │  │
│  │  • signInWithGoogle()                                │  │
│  │  • signInWithEmail()                                 │  │
│  └──────┬──────────────────────────────────────────────┘  │
│         │                                                  │
└─────────┼──────────────────────────────────────────────────┘
          │
┌─────────▼──────────────────────────────────────────────────┐
│    AuthController (Riverpod AsyncNotifier)                 │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ state: AsyncValue<AppUser?>                         │   │
│  │ • Loading                                           │   │
│  │ • Error(exception)                                  │   │
│  │ • Data(AppUser)                                     │   │
│  └─────────────────────────────────────────────────────┘   │
│         │ Updates via ref.read(authRepositoryProvider)     │
│         │                                                  │
└─────────┼──────────────────────────────────────────────────┘
          │
┌─────────▼────────────────────────────────────────────┐
│  AuthRepository (Dependency Injection)                │
│  ┌──────────────────────────────────────────────────┐ │
│  │ Abstract methods:                                │ │
│  │ • sendOtp()                                      │ │
│  │ • verifyOtpAndSignIn()                           │ │
│  │ • signInWithGoogle()                             │ │
│  │ • signOut()                                      │ │
│  │ • updateUserRole()                               │ │
│  └──────────────────────────────────────────────────┘ │
│         │ Implemented by                             │
└─────────┼─────────────────────────────────────────────┘
          │
┌─────────▼──────────────────────────────────────────┐
│  AuthRepositoryImpl                                  │
│  ┌────────────────────────────────────────────┐     │
│  │ • Create AppUser from Firebase user        │     │
│  │ • Save to LocalStorage                     │     │
│  │ • Save token to SecureStorage               │     │
│  │ • Handle Firebase errors                   │     │
│  └────────────────────────────────────────────┘     │
│         │ Uses                                      │
└─────────┼──────────────────────────────────────────┘
          │
┌─────────▼────────────────────────────────────────┐
│  FirebaseAuthService                              │
│  ┌────────────────────────────────────────────┐   │
│  │ • sendOTP(phoneNumber)                     │   │
│  │ • verifyOTP(otp)                           │   │
│  │ • signInWithGoogle()                       │   │
│  │ • signInWithEmail()                        │   │
│  │ • getIdToken()                             │   │
│  │ • signOut()                                │   │
│  └────────────────────────────────────────────┘   │
│         │ Calls                                   │
└─────────┼──────────────────────────────────────────┘
          │
    ┌─────▼──────┐  ┌───────────────┐
    │  Firebase   │  │  Google       │
    │  Auth SDK   │  │  Sign-In SDK  │
    └─────┬───────┘  └───────┬───────┘
          │                  │
    ┌─────▼──────────────────▼──────┐
    │  Cloud Services                │
    │  • Firebase Servers            │
    │  • Google OAuth Servers        │
    │  • SMS Gateway (OTP)           │
    └────────────────────────────────┘
```

---

This architecture ensures:
✅ Clean separation of concerns
✅ Easy to test and maintain
✅ Scalable for future features
✅ Real Firebase integration
✅ Production-ready security
✅ Role-based access control
✅ Robust error handling

---

**Status**: ✅ Architecture Complete & Implemented
**Next**: Follow FIREBASE_SETUP.md to configure
