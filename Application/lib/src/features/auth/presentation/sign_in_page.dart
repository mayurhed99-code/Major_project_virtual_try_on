import 'dart:async';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/errors/auth_errors.dart';
import '../../../core/services/validation_service.dart';
import '../domain/app_user.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _emailController = TextEditingController(text: 'ananya@example.com');
  final _passwordController = TextEditingController(text: 'SmartWear@123');
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  String _selectedCountryCode = '91'; // India by default
  String _selectedCountryFlag = '🇮🇳';
  UserRole _selectedRole = UserRole.user;
  bool _otpSent = false;
  int _otpResendTimer = 0;
  late Timer? _resendTimer;
  String? _otpError;

  @override
  void initState() {
    super.initState();
    _resendTimer = null;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    setState(() {
      _otpResendTimer = 60;
    });
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _otpResendTimer--;
        if (_otpResendTimer == 0) {
          timer.cancel();
        }
      });
    });
  }

  void _selectCountry() {
    showCountryPicker(
      context: context,
      countryListTheme: CountryListThemeData(
        borderRadius: BorderRadius.circular(12),
        inputDecoration: InputDecoration(
          labelText: 'Search country',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          prefixIcon: const Icon(Icons.search),
        ),
      ),
      onSelect: (Country country) {
        setState(() {
          _selectedCountryCode = country.phoneCode;
          _selectedCountryFlag = country.flagEmoji;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    ref.listen(authControllerProvider, (previous, next) {
      next.whenData((user) {
        if (user != null) {
          // User logged in successfully
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome, ${user.name}!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      });

      final error = next.error;
      if (error != null) {
        final errorMessage = error is AuthException
            ? error.message
            : error.toString();
        setState(() {
          _otpError = errorMessage;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      }
    });

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 36),
                  Text(
                    'SmartWear',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).appBarTheme.titleTextStyle,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Premium fashion, seamless experience. Choose your role and sign in.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 28),
                  // Role Selection
                  _RoleSelector(
                    selectedRole: _selectedRole,
                    onRoleSelected: (role) {
                      setState(() => _selectedRole = role);
                    },
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const TabBar(
                            tabs: [
                              Tab(text: 'Email'),
                              Tab(text: 'Phone OTP'),
                              Tab(text: 'Google'),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 280,
                            child: TabBarView(
                              children: [
                                _EmailForm(
                                  emailController: _emailController,
                                  passwordController: _passwordController,
                                  isBusy: auth.isLoading,
                                  onSubmit: () => _handleEmailSignIn(ref),
                                ),
                                _PhoneOTPForm(
                                  phoneController: _phoneController,
                                  otpController: _otpController,
                                  isBusy: auth.isLoading,
                                  otpSent: _otpSent,
                                  resendTimer: _otpResendTimer,
                                  countryCode: _selectedCountryCode,
                                  countryFlag: _selectedCountryFlag,
                                  otpError: _otpError,
                                  onCountrySelect: _selectCountry,
                                  onSendOtp: () => _handleSendOTP(ref),
                                  onVerifyOtp: () => _handleVerifyOTP(ref),
                                  onResendOtp: _otpResendTimer > 0
                                      ? null
                                      : () => _handleSendOTP(ref),
                                ),
                                _GoogleSignInForm(
                                  isBusy: auth.isLoading,
                                  onSubmit: () => _handleGoogleSignIn(ref),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: const [
                      _FeatureChip(label: '🔐 Real Firebase Auth'),
                      _FeatureChip(label: '📱 OTP & Google'),
                      _FeatureChip(label: '👥 Role-Based'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleEmailSignIn(WidgetRef ref) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!EmailValidator.isValid(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email')),
      );
      return;
    }

    await ref
        .read(authControllerProvider.notifier)
        .signInWithEmail(email: email, password: password);
  }

  Future<void> _handleSendOTP(WidgetRef ref) async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      setState(() => _otpError = 'Please enter a phone number');
      return;
    }

    final e164Phone = PhoneNumberValidator.formatToE164(
      phoneNumber: phone,
      countryCode: _selectedCountryCode,
    );

    if (!PhoneNumberValidator.isValidE164(e164Phone)) {
      setState(() => _otpError = 'Invalid phone number format');
      return;
    }

    setState(() => _otpError = null);

    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendOTP(phoneNumber: e164Phone);

      setState(() => _otpSent = true);
      _startResendTimer();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP sent successfully! Check your messages.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(
        () => _otpError = e is AuthException ? e.message : 'Failed to send OTP',
      );
    }
  }

  Future<void> _handleVerifyOTP(WidgetRef ref) async {
    if (!_otpSent) {
      setState(() => _otpError = 'Please send OTP first');
      return;
    }

    final otp = _otpController.text.trim();
    if (otp.isEmpty || otp.length != 6) {
      setState(() => _otpError = 'Please enter a valid 6-digit OTP');
      return;
    }

    final phone = _phoneController.text.trim();
    final e164Phone = PhoneNumberValidator.formatToE164(
      phoneNumber: phone,
      countryCode: _selectedCountryCode,
    );

    setState(() => _otpError = null);

    await ref
        .read(authControllerProvider.notifier)
        .verifyOtpAndSignIn(
          phoneNumber: e164Phone,
          otp: otp,
          selectedRole: _selectedRole,
        );
  }

  Future<void> _handleGoogleSignIn(WidgetRef ref) async {
    await ref
        .read(authControllerProvider.notifier)
        .signInWithGoogle(selectedRole: _selectedRole);
  }
}

// Role Selector Widget
class _RoleSelector extends StatelessWidget {
  const _RoleSelector({
    required this.selectedRole,
    required this.onRoleSelected,
  });

  final UserRole selectedRole;
  final Function(UserRole) onRoleSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select your role', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _RoleButton(
                label: 'User',
                icon: Icons.person,
                isSelected: selectedRole == UserRole.user,
                onTap: () => onRoleSelected(UserRole.user),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _RoleButton(
                label: 'Admin',
                icon: Icons.admin_panel_settings,
                isSelected: selectedRole == UserRole.admin,
                onTap: () => onRoleSelected(UserRole.admin),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? Theme.of(context).primaryColor.withOpacity(0.1)
              : Colors.transparent,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Email Form
class _EmailForm extends StatelessWidget {
  const _EmailForm({
    required this.emailController,
    required this.passwordController,
    required this.isBusy,
    required this.onSubmit,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isBusy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          enabled: !isBusy,
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.email),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: passwordController,
          obscureText: true,
          enabled: !isBusy,
          decoration: const InputDecoration(
            labelText: 'Password',
            prefixIcon: Icon(Icons.lock),
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: isBusy ? null : onSubmit,
            icon: isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login),
            label: Text(isBusy ? 'Signing in...' : 'Sign in'),
          ),
        ),
      ],
    );
  }
}

// Phone OTP Form
class _PhoneOTPForm extends StatelessWidget {
  const _PhoneOTPForm({
    required this.phoneController,
    required this.otpController,
    required this.isBusy,
    required this.otpSent,
    required this.resendTimer,
    required this.countryCode,
    required this.countryFlag,
    required this.otpError,
    required this.onCountrySelect,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.onResendOtp,
  });

  final TextEditingController phoneController;
  final TextEditingController otpController;
  final bool isBusy;
  final bool otpSent;
  final int resendTimer;
  final String countryCode;
  final String countryFlag;
  final String? otpError;
  final VoidCallback onCountrySelect;
  final VoidCallback onSendOtp;
  final VoidCallback onVerifyOtp;
  final VoidCallback? onResendOtp;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!otpSent) ...[
          // Phone Number Input
          Row(
            children: [
              GestureDetector(
                onTap: isBusy ? null : onCountrySelect,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(countryFlag, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 4),
                      Text('+$countryCode'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  enabled: !isBusy,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    prefixIcon: Icon(Icons.phone),
                    hintText: '9876543210',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: isBusy ? null : onSendOtp,
              icon: isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Icon(Icons.send),
              label: Text(isBusy ? 'Sending...' : 'Send OTP'),
            ),
          ),
        ] else ...[
          // OTP Input
          TextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            enabled: !isBusy,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: 'Enter OTP',
              prefixIcon: const Icon(Icons.numbers),
              counterText: '',
              errorText: otpError,
              helperText: resendTimer > 0 ? 'Resend in ${resendTimer}s' : '',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: isBusy ? null : onVerifyOtp,
              icon: isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Icon(Icons.verified),
              label: Text(isBusy ? 'Verifying...' : 'Verify & Continue'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onResendOtp,
            child: Text(
              resendTimer > 0
                  ? 'Resend in ${resendTimer}s'
                  : 'Didn\'t receive OTP? Resend',
            ),
          ),
        ],
      ],
    );
  }
}

// Google Sign-In Form
class _GoogleSignInForm extends StatelessWidget {
  const _GoogleSignInForm({required this.isBusy, required this.onSubmit});

  final bool isBusy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.g_mobiledata_rounded, size: 56),
        const SizedBox(height: 16),
        Text('Quick & Secure', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          'Sign in with your Google account',
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: isBusy ? null : onSubmit,
            icon: isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : const Icon(Icons.login),
            label: Text(isBusy ? 'Signing in...' : 'Continue with Google'),
          ),
        ),
      ],
    );
  }
}

// Feature Chip
class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label));
  }
}
