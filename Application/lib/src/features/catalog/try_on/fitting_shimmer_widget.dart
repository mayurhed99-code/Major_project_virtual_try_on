import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/design/design_constants.dart';
import '../../../core/theme/smartwear_colors.dart';

/// Full-screen shimmer overlay shown while the "AI fitting" analysis runs.
class FittingShimmerWidget extends StatelessWidget {
  const FittingShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Shimmer.fromColors(
              baseColor: Colors.white24,
              highlightColor: Colors.white70,
              child: Container(
                width: 180,
                height: 240,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(
                    DesignConstants.radiusLarge,
                  ),
                ),
              ),
            ),
            const SizedBox(height: DesignConstants.spacing24),
            Shimmer.fromColors(
              baseColor: Colors.white38,
              highlightColor: Colors.white,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: DesignConstants.spacing8),
                  Text(
                    'Analyzing your fit…',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignConstants.spacing12),
            SizedBox(
              width: 140,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    SmartWearColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
