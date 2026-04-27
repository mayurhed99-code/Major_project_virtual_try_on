import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _emailController = TextEditingController(text: 'ananya@example.com');
  final _passwordController = TextEditingController(text: 'Moda@123');
  final _phoneController = TextEditingController(text: '+91 98765 43210');
  final _otpController = TextEditingController(text: '123456');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    ref.listen(authControllerProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    });

    return DefaultTabController(
      length: 2,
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
                    'Moda',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).appBarTheme.titleTextStyle,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Discovery without clutter. Fast sign-in, saved session, and a premium fashion feed.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const TabBar(
                            tabs: [
                              Tab(text: 'Email'),
                              Tab(text: 'Phone OTP'),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 230,
                            child: TabBarView(
                              children: [
                                _EmailForm(
                                  emailController: _emailController,
                                  passwordController: _passwordController,
                                  isBusy: auth.isLoading,
                                  onSubmit: () => ref
                                      .read(authControllerProvider.notifier)
                                      .signInWithEmail(
                                        email: _emailController.text.trim(),
                                        password: _passwordController.text,
                                      ),
                                ),
                                _PhoneForm(
                                  phoneController: _phoneController,
                                  otpController: _otpController,
                                  isBusy: auth.isLoading,
                                  onSubmit: () => ref
                                      .read(authControllerProvider.notifier)
                                      .signInWithPhone(
                                        phone: _phoneController.text.trim(),
                                        otp: _otpController.text.trim(),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Row(
                            children: [
                              Expanded(child: Divider()),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('or'),
                              ),
                              Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: auth.isLoading
                                ? null
                                : () => ref
                                      .read(authControllerProvider.notifier)
                                      .signInWithGoogle(),
                            icon: const Icon(
                              Icons.g_mobiledata_rounded,
                              size: 28,
                            ),
                            label: const Text('Continue with Google'),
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
                      _FeatureChip(label: 'Persistent login'),
                      _FeatureChip(label: 'Riverpod architecture'),
                      _FeatureChip(label: 'Clean checkout'),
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
}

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
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: isBusy ? null : onSubmit,
            child: Text(isBusy ? 'Signing in...' : 'Sign in'),
          ),
        ),
      ],
    );
  }
}

class _PhoneForm extends StatelessWidget {
  const _PhoneForm({
    required this.phoneController,
    required this.otpController,
    required this.isBusy,
    required this.onSubmit,
  });

  final TextEditingController phoneController;
  final TextEditingController otpController;
  final bool isBusy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone number'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: otpController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'OTP',
            helperText: 'Demo OTP: 123456',
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: isBusy ? null : onSubmit,
            child: Text(isBusy ? 'Verifying...' : 'Verify & continue'),
          ),
        ),
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label));
  }
}
