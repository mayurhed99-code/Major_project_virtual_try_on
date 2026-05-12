import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/providers.dart';
import '../theme/smartwear_colors.dart';
import '../theme/smartwear_typography.dart';
import '../design/design_constants.dart';

/// Warm-styled network status banner for offline notifications.
class NetworkStatusBanner extends ConsumerWidget {
  const NetworkStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(networkStatusProvider);

    return AnimatedContainer(
      duration: DesignConstants.animationNormal,
      curve: DesignConstants.curveSmooth,
      height: isOnline ? 0 : 44,
      child: AnimatedOpacity(
        opacity: isOnline ? 0.0 : 1.0,
        duration: DesignConstants.animationNormal,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: const BoxDecoration(
            color: SmartWearColors.warning,
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(DesignConstants.radiusSmall),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'No internet connection',
                style: SmartWearTypography.label.copyWith(
                  fontSize: 13,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
