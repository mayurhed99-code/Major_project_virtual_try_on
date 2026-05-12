import 'package:flutter/material.dart';

import '../../../core/design/design_constants.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';
import '../../catalog/domain/product.dart';

/// Shows a styled outfit bundle (3-4 products) with "Add All" functionality.
class CompleteLookCard extends StatelessWidget {
  const CompleteLookCard({
    super.key,
    required this.title,
    required this.products,
    required this.onProductTap,
    required this.onAddAllToCart,
  });

  final String title;
  final List<Product> products;
  final ValueChanged<String> onProductTap;
  final VoidCallback onAddAllToCart;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final totalPrice = products.fold<double>(0, (sum, p) => sum + p.price);
    final totalOriginal =
        products.fold<double>(0, (sum, p) => sum + p.originalPrice);
    final savings = totalOriginal - totalPrice;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: SmartWearColors.cardColor,
        borderRadius:
            BorderRadius.circular(DesignConstants.cardCornerRadius),
        boxShadow: DesignConstants.shadowsCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: SmartWearColors.badgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_mosaic_rounded,
                    color: SmartWearColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: SmartWearTypography.headings.copyWith(
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${products.length} items · Save ₹${savings.toInt()}',
                        style: SmartWearTypography.caption.copyWith(
                          fontSize: 12,
                          color: SmartWearColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Product thumbnails
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Padding(
                  padding: EdgeInsets.only(
                    right: index < products.length - 1 ? 10 : 0,
                  ),
                  child: GestureDetector(
                    onTap: () => onProductTap(product.id),
                    child: Column(
                      children: [
                        Container(
                          width: 90,
                          height: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: SmartWearColors.backgroundWarm,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              product.primaryImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => const Icon(
                                Icons.image_outlined,
                                color: SmartWearColors.textCaption,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 90,
                          child: Text(
                            '₹${product.price.toInt()}',
                            style: SmartWearTypography.label.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            decoration: BoxDecoration(
              color: SmartWearColors.backgroundWarm.withValues(alpha: 0.5),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(DesignConstants.cardCornerRadius),
              ),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bundle Price',
                      style: SmartWearTypography.caption.copyWith(
                        fontSize: 11,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '₹${totalPrice.toInt()}',
                          style: SmartWearTypography.price.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '₹${totalOriginal.toInt()}',
                          style: SmartWearTypography.caption.copyWith(
                            fontSize: 13,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: onAddAllToCart,
                  icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                  label: const Text('Add All'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        DesignConstants.buttonCornerRadius,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
