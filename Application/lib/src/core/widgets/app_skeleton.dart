import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/smartwear_colors.dart';
import '../design/design_constants.dart';

/// Warm-toned skeleton loading placeholder with shimmer effect.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius,
    this.margin,
  });

  final double? width;
  final double height;
  final double? borderRadius;
  final EdgeInsets? margin;

  /// Creates a product card skeleton placeholder.
  factory AppSkeleton.productCard() {
    return const _ProductCardSkeleton();
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: SmartWearColors.shimmerBase,
      highlightColor: SmartWearColors.shimmerHighlight,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          color: SmartWearColors.shimmerBase,
          borderRadius: BorderRadius.circular(
            borderRadius ?? DesignConstants.radiusSmall,
          ),
        ),
      ),
    );
  }
}

class _ProductCardSkeleton extends AppSkeleton {
  const _ProductCardSkeleton() : super(height: 0);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: SmartWearColors.shimmerBase,
      highlightColor: SmartWearColors.shimmerHighlight,
      child: Container(
        decoration: BoxDecoration(
          color: SmartWearColors.cardColor,
          borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image placeholder
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: SmartWearColors.shimmerBase,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(DesignConstants.cardCornerRadius),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 10,
                    width: 60,
                    decoration: BoxDecoration(
                      color: SmartWearColors.shimmerBase,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 12,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: SmartWearColors.shimmerBase,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 14,
                    width: 80,
                    decoration: BoxDecoration(
                      color: SmartWearColors.shimmerBase,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Public-facing product card skeleton for use in listing pages.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton.productCard();
  }
}
