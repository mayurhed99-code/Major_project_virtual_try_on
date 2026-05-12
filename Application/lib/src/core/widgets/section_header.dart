import 'package:flutter/material.dart';

import '../theme/smartwear_colors.dart';
import '../theme/smartwear_typography.dart';
import '../design/design_constants.dart';

/// Section header with title and optional "See All" action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onViewAll,
    this.viewAllLabel = 'See All',
    this.padding,
  });

  final String title;
  final VoidCallback? onViewAll;
  final String viewAllLabel;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: SmartWearTypography.headings.copyWith(
              fontSize: DesignConstants.fontSizeHeading,
              color: SmartWearColors.textPrimary,
            ),
          ),
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    viewAllLabel,
                    style: SmartWearTypography.label.copyWith(
                      fontSize: 13,
                      color: SmartWearColors.primary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: SmartWearColors.primary,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
