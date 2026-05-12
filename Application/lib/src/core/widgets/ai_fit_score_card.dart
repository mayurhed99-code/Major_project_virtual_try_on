import 'package:flutter/material.dart';

import '../design/design_constants.dart';
import '../theme/smartwear_colors.dart';
import '../theme/smartwear_typography.dart';

class AiFitScoreCard extends StatelessWidget {
  const AiFitScoreCard({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(DesignConstants.radiusMedium),
      child: Container(
        decoration: BoxDecoration(
          color: SmartWearColors.backgroundWarm,
          border: Border.all(color: SmartWearColors.divider, width: 0.5),
          borderRadius: BorderRadius.circular(DesignConstants.radiusMedium),
        ),
        child: Row(
          children: [
            // Left accent strip
            Container(
              width: 4,
              height: 56,
              color: SmartWearColors.primary,
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.auto_awesome,
              color: SmartWearColors.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'SmartWear thinks this fits your style:',
                style: SmartWearTypography.body.copyWith(
                  color: SmartWearColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$score%',
              style: SmartWearTypography.price.copyWith(
                color: SmartWearColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}
