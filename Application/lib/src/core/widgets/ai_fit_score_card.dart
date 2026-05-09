import 'package:flutter/material.dart';

import '../theme/smartwear_colors.dart';
import '../theme/smartwear_typography.dart';

class AiFitScoreCard extends StatelessWidget {
  const AiFitScoreCard({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SmartWearColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: const BorderSide(
            color: SmartWearColors.secondary,
            width: 4,
          ),
          top: const BorderSide(color: SmartWearColors.divider, width: 0.5),
          right: const BorderSide(color: SmartWearColors.divider, width: 0.5),
          bottom: const BorderSide(color: SmartWearColors.divider, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome,
            color: SmartWearColors.secondary,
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
            style: SmartWearTypography.data.copyWith(
              color: SmartWearColors.secondary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
