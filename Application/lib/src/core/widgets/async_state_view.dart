import 'package:flutter/material.dart';

import '../design/design_constants.dart';
import '../theme/smartwear_colors.dart';
import '../theme/smartwear_typography.dart';

/// Elegant empty/error state view with warm styling.
class AsyncStateView extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    this.subtitle,
  });

  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: SmartWearColors.badgeBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 36,
                color: SmartWearColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message,
              textAlign: TextAlign.center,
              style: SmartWearTypography.headings.copyWith(
                fontSize: 18,
                color: SmartWearColors.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: SmartWearTypography.body.copyWith(
                  fontSize: 14,
                  color: SmartWearColors.textSecondary,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignConstants.buttonCornerRadius),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
