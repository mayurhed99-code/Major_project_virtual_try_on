import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';
import '../../../core/design/design_constants.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final AnimationController _lineController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _lineWidthAnimation;
  late final Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();

    // Set status bar to dark icons for light background
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _lineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: DesignConstants.curveSmooth,
    );

    _lineWidthAnimation = Tween<double>(begin: 0, end: 60).animate(
      CurvedAnimation(
        parent: _lineController,
        curve: DesignConstants.curveSmooth,
      ),
    );

    _taglineFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _lineController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
    );

    // Sequence animations
    _fadeController.forward().then((_) {
      _lineController.forward();
    });

    // Navigate after splash animation using a simple timer
    _navigateAfterDelay();
  }

  void _navigateAfterDelay() {
    Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      try {
        final authState = ref.read(authControllerProvider);
        if (authState.hasValue && authState.value != null) {
          context.go('/');
        } else {
          context.go('/sign-in');
        }
      } catch (_) {
        // If anything fails, go to sign-in
        if (mounted) context.go('/sign-in');
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _lineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen for auth state changes to navigate when ready
    ref.listen(authControllerProvider, (previous, next) {
      // The timer handles navigation, this just ensures the provider is alive
    });

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Brand icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: SmartWearColors.primaryGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: DesignConstants.shadowsButton,
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(height: 24),
              // Brand name
              Text(
                'SmartWear',
                style: SmartWearTypography.headings.copyWith(
                  fontSize: 32,
                  color: SmartWearColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              // Animated accent line
              AnimatedBuilder(
                animation: _lineWidthAnimation,
                builder: (context, child) {
                  return Container(
                    height: 3,
                    width: _lineWidthAnimation.value,
                    decoration: BoxDecoration(
                      gradient: SmartWearColors.primaryGradient,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              // Tagline
              FadeTransition(
                opacity: _taglineFade,
                child: Text(
                  'Curated for you',
                  style: SmartWearTypography.body.copyWith(
                    fontSize: 14,
                    color: SmartWearColors.textSecondary,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
