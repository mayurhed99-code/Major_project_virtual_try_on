import 'package:flutter/material.dart';
import '../../../core/design/design_constants.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';

class FreeShippingBar extends StatelessWidget {
  const FreeShippingBar({super.key, required this.currentTotal, this.threshold = 1499});
  final double currentTotal;
  final double threshold;

  @override
  Widget build(BuildContext context) {
    final progress = (currentTotal / threshold).clamp(0.0, 1.0);
    final remaining = (threshold - currentTotal).clamp(0, threshold);
    final isFree = currentTotal >= threshold;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isFree ? SmartWearColors.success.withValues(alpha: 0.08) : SmartWearColors.backgroundWarm,
        borderRadius: BorderRadius.circular(DesignConstants.radiusMedium),
        border: Border.all(color: isFree ? SmartWearColors.success.withValues(alpha: 0.3) : SmartWearColors.border, width: 0.5),
      ),
      child: Column(children: [
        Row(children: [
          Icon(isFree ? Icons.local_shipping_rounded : Icons.local_shipping_outlined,
            color: isFree ? SmartWearColors.success : SmartWearColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(
            isFree ? '🎉 You\'ve unlocked FREE shipping!' : 'Add ₹${remaining.toInt()} more for FREE shipping',
            style: SmartWearTypography.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600,
              color: isFree ? SmartWearColors.success : SmartWearColors.textPrimary),
          )),
        ]),
        if (!isFree) ...[
          const SizedBox(height: 10),
          ClipRRect(borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress), duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value, backgroundColor: SmartWearColors.divider,
                valueColor: const AlwaysStoppedAnimation<Color>(SmartWearColors.primary), minHeight: 6),
            ),
          ),
        ],
      ]),
    );
  }
}
