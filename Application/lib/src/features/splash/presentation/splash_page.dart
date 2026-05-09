import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _lineWidthAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _lineWidthAnimation = Tween<double>(begin: 0, end: 180).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutQuart,
      ),
    );

    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authControllerProvider);
      Timer(const Duration(milliseconds: 2200), () {
        if (mounted) {
          final authState = ref.read(authControllerProvider);
          if (!authState.isLoading) {
            if (authState.value != null) {
              context.go('/');
            } else {
              context.go('/sign-in');
            }
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SmartWearColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SmartWear',
              style: SmartWearTypography.headings.copyWith(
                fontSize: 42,
                color: Colors.white,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedBuilder(
              animation: _lineWidthAnimation,
              builder: (context, child) {
                return Container(
                  height: 4,
                  width: _lineWidthAnimation.value,
                  decoration: BoxDecoration(
                    color: SmartWearColors.secondary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Wear the algorithm',
              style: SmartWearTypography.body.copyWith(
                fontSize: 14,
                color: SmartWearColors.textSecondary,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
