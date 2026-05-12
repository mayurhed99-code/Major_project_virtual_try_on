import 'dart:async';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/design/design_constants.dart';
import '../../../core/errors/auth_errors.dart';
import '../../../core/services/validation_service.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';
import '../domain/app_user.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController(text: 'ananya@example.com');
  final _passwordController = TextEditingController(text: 'SmartWear@123');
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  String _selectedCountryCode = '91';
  String _selectedCountryFlag = '🇮🇳';
  UserRole _selectedRole = UserRole.user;
  bool _otpSent = false;
  int _otpResendTimer = 0;
  late Timer? _resendTimer;
  String? _otpError;
  bool _obscurePassword = true;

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
    setState(() => _otpResendTimer = 60);
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _otpResendTimer--;
        if (_otpResendTimer == 0) timer.cancel();
      });
    });
  }

  void _selectCountry() {
    showCountryPicker(
      context: context,
      countryListTheme: CountryListThemeData(
        borderRadius: BorderRadius.circular(DesignConstants.bottomSheetRadius),
        backgroundColor: SmartWearColors.cardColor,
        inputDecoration: InputDecoration(
          labelText: 'Search country',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignConstants.inputCornerRadius),
          ),
          prefixIcon: const Icon(Icons.search_rounded),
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome, ${user.name}!'),
              backgroundColor: SmartWearColors.success,
            ),
          );
        }
      });

      final error = next.error;
      if (error != null) {
        final errorMessage =
            error is AuthException ? error.message : error.toString();
        setState(() => _otpError = errorMessage);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: SmartWearColors.error,
          ),
        );
      }
    });

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: SmartWearColors.background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 40),
                  // Brand Header
                  _buildHeader(),
                  const SizedBox(height: 40),
                  // Role Selection
                  _RoleSelector(
                    selectedRole: _selectedRole,
                    onRoleSelected: (role) => setState(() => _selectedRole = role),
                  ),
                  const SizedBox(height: 24),
                  // Auth Card
                  Container(
                    decoration: BoxDecoration(
                      color: SmartWearColors.cardColor,
                      borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
                      boxShadow: DesignConstants.shadowsCard,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          // Tab Bar
                          Container(
                            decoration: BoxDecoration(
                              color: SmartWearColors.backgroundWarm,
                              borderRadius: BorderRadius.circular(DesignConstants.chipCornerRadius),
                            ),
                            padding: const EdgeInsets.all(4),
                            child: TabBar(
                              indicator: BoxDecoration(
                                color: SmartWearColors.cardColor,
                                borderRadius: BorderRadius.circular(DesignConstants.chipCornerRadius - 2),
                                boxShadow: DesignConstants.shadowsSubtle,
                              ),
                              indicatorSize: TabBarIndicatorSize.tab,
                              dividerColor: Colors.transparent,
                              labelColor: SmartWearColors.textPrimary,
                              unselectedLabelColor: SmartWearColors.textSecondary,
                              labelStyle: SmartWearTypography.label.copyWith(fontSize: 13),
                              tabs: const [
                                Tab(text: 'Email'),
                                Tab(text: 'Phone'),
                                Tab(text: 'Google'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 280,
                            child: TabBarView(
                              children: [
                                _EmailForm(
                                  emailController: _emailController,
                                  passwordController: _passwordController,
                                  isBusy: auth.isLoading,
                                  obscurePassword: _obscurePassword,
                                  onToggleObscure: () =>
                                      setState(() => _obscurePassword = !_obscurePassword),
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
                  const SizedBox(height: 32),
                  // Trust indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _TrustBadge(icon: Icons.lock_outline_rounded, label: 'Secure'),
                      const SizedBox(width: 20),
                      _TrustBadge(icon: Icons.verified_user_outlined, label: 'Verified'),
                      const SizedBox(width: 20),
                      _TrustBadge(icon: Icons.speed_rounded, label: 'Fast'),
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

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: SmartWearColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: DesignConstants.shadowsButton,
          ),
          child: const Icon(
            Icons.storefront_rounded,
            color: Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Welcome to SmartWear',
          style: SmartWearTypography.headings.copyWith(
            fontSize: 24,
            color: SmartWearColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Sign in to discover curated fashion',
          textAlign: TextAlign.center,
          style: SmartWearTypography.body.copyWith(
            fontSize: 14,
            color: SmartWearColors.textSecondary,
          ),
        ),
      ],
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
          SnackBar(
            content: const Text('OTP sent! Demo code: 123456'),
            backgroundColor: SmartWearColors.success,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      setState(
        () =>
            _otpError = e is AuthException ? e.message : 'Failed to send OTP',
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

// ── Role Selector ──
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
        Text(
          'Select your role',
          style: SmartWearTypography.label.copyWith(
            fontSize: 13,
            color: SmartWearColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _RoleButton(
                label: 'User',
                icon: Icons.person_outline_rounded,
                isSelected: selectedRole == UserRole.user,
                onTap: () => onRoleSelected(UserRole.user),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _RoleButton(
                label: 'Admin',
                icon: Icons.admin_panel_settings_outlined,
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
      child: AnimatedContainer(
        duration: DesignConstants.animationFast,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? SmartWearColors.badgeBg : SmartWearColors.cardColor,
          border: Border.all(
            color: isSelected ? SmartWearColors.primary : SmartWearColors.border,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(DesignConstants.radiusMedium),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? SmartWearColors.primary
                  : SmartWearColors.iconDefault,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: SmartWearTypography.label.copyWith(
                fontSize: 13,
                color: isSelected
                    ? SmartWearColors.primary
                    : SmartWearColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Email Form ──
class _EmailForm extends StatelessWidget {
  const _EmailForm({
    required this.emailController,
    required this.passwordController,
    required this.isBusy,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.onSubmit,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isBusy;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          enabled: !isBusy,
          style: SmartWearTypography.body.copyWith(fontSize: 15),
          decoration: InputDecoration(
            hintText: 'Email address',
            prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
            prefixIconColor: SmartWearColors.iconDefault,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: passwordController,
          obscureText: obscurePassword,
          enabled: !isBusy,
          style: SmartWearTypography.body.copyWith(fontSize: 15),
          decoration: InputDecoration(
            hintText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            prefixIconColor: SmartWearColors.iconDefault,
            suffixIcon: IconButton(
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
              onPressed: onToggleObscure,
              color: SmartWearColors.iconDefault,
            ),
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: isBusy ? null : onSubmit,
            child: isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : const Text('Sign In'),
          ),
        ),
      ],
    );
  }
}

// ── Phone OTP Form ──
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
          Row(
            children: [
              GestureDetector(
                onTap: isBusy ? null : onCountrySelect,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  decoration: BoxDecoration(
                    color: SmartWearColors.backgroundWarm,
                    borderRadius: BorderRadius.circular(DesignConstants.inputCornerRadius),
                  ),
                  child: Row(
                    children: [
                      Text(countryFlag, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 4),
                      Text(
                        '+$countryCode',
                        style: SmartWearTypography.label.copyWith(fontSize: 14),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  enabled: !isBusy,
                  style: SmartWearTypography.body.copyWith(fontSize: 15),
                  decoration: const InputDecoration(
                    hintText: 'Phone number',
                    prefixIcon: Icon(Icons.phone_outlined, size: 20),
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isBusy ? null : onSendOtp,
              child: isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text('Send OTP'),
            ),
          ),
        ] else ...[
          TextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            enabled: !isBusy,
            maxLength: 6,
            style: SmartWearTypography.body.copyWith(
              fontSize: 20,
              letterSpacing: 8,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: '• • • • • •',
              counterText: '',
              errorText: otpError,
              helperText: resendTimer > 0 ? 'Resend in ${resendTimer}s' : '',
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isBusy ? null : onVerifyOtp,
              child: isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text('Verify & Continue'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onResendOtp,
            child: Text(
              resendTimer > 0
                  ? 'Resend in ${resendTimer}s'
                  : 'Didn\'t receive OTP? Resend',
              style: SmartWearTypography.body.copyWith(
                fontSize: 13,
                color: onResendOtp != null
                    ? SmartWearColors.primary
                    : SmartWearColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ── Google Sign-In Form ──
class _GoogleSignInForm extends StatelessWidget {
  const _GoogleSignInForm({required this.isBusy, required this.onSubmit});

  final bool isBusy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: SmartWearColors.backgroundWarm,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.g_mobiledata_rounded,
            size: 36,
            color: SmartWearColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Quick & Secure',
          style: SmartWearTypography.headings.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 8),
        Text(
          'Sign in with your Google account\nfor a seamless experience',
          style: SmartWearTypography.body.copyWith(
            fontSize: 13,
            color: SmartWearColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: isBusy ? null : onSubmit,
            icon: isBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.g_mobiledata_rounded, size: 24),
            label: Text(isBusy ? 'Signing in...' : 'Continue with Google'),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: SmartWearColors.border, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Trust Badge ──
class _TrustBadge extends StatelessWidget {
  const _TrustBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: SmartWearColors.iconDefault),
        const SizedBox(height: 4),
        Text(
          label,
          style: SmartWearTypography.caption.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}
