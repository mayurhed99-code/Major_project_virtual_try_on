import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/design/design_constants.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/theme/smartwear_colors.dart';
import '../../domain/catalog_state_models.dart';
import '../../domain/product.dart';
import '../../try_on/camera_permission_helper.dart';

class ProductCard extends ConsumerWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.compact = false,
    this.searchQuery,
  });

  final Product product;
  final bool compact;
  final String? searchQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final formatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);
    final wishlistIds = ref.watch(wishlistControllerProvider).valueOrNull ?? {};
    final isWishlisted = wishlistIds.contains(product.id);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
        boxShadow: DesignConstants.shadowsMedium,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
          onTap: () async {
            await ref
                .read(catalogRepositoryProvider)
                .recordProductInteraction(
                  ProductInteractionRecord(
                    type: ProductInteractionType.click,
                    productId: product.id,
                    createdAt: DateTime.now().toIso8601String(),
                    query: searchQuery,
                  ),
                );
            if (context.mounted) {
              context.push('/product/${product.id}');
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Stack with Wishlist & Badge
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    // Product Image
                    Hero(
                      tag: 'product_${product.id}',
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(DesignConstants.cardCornerRadius),
                            topRight: Radius.circular(DesignConstants.cardCornerRadius),
                          ),
                          color: theme.colorScheme.surfaceContainerHighest.withValues(
                            alpha: 0.1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(DesignConstants.cardCornerRadius),
                            topRight: Radius.circular(DesignConstants.cardCornerRadius),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: product.imageUrls.first,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: theme.colorScheme.surfaceContainerHighest.withValues(
                                alpha: 0.1,
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  size: 40,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: theme.colorScheme.surfaceContainerHighest.withValues(
                                alpha: 0.1,
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  size: 40,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Wishlist Heart - Top Right
                    Positioned(
                      right: 8,
                      top: 8,
                      child: GestureDetector(
                        onTap: () => ref
                            .read(wishlistControllerProvider.notifier)
                            .toggle(product.id),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: DesignConstants.shadowsSmall,
                          ),
                          child: AnimatedSwitcher(
                            duration: DesignConstants.animationFast,
                            child: Icon(
                              isWishlisted
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              key: ValueKey<bool>(isWishlisted),
                              color: isWishlisted
                                  ? SmartWearColors.wishlistRed
                                  : Colors.black54,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Trending Badge - Top Left
                    if (product.trending)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                SmartWearColors.primary,
                                SmartWearColors.primaryLight,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(
                              DesignConstants.radiusPill,
                            ),
                            boxShadow: DesignConstants.shadowsSmall,
                          ),
                          child: Text(
                            'Trending',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ),
                    // Discount Badge - Bottom Left
                    if (product.discountPercentage > 0)
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: SmartWearColors.primary,
                            borderRadius: BorderRadius.circular(
                              DesignConstants.radiusPill,
                            ),
                            boxShadow: DesignConstants.shadowsSmall,
                          ),
                          child: Text(
                            '${product.discountPercentage.toInt()}% OFF',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ),
                    // Try On Camera Button - Bottom Right
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: GestureDetector(
                        onTap: () => requestCameraAndNavigate(
                          context,
                          product.id,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.9,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: DesignConstants.shadowsSmall,
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Product Info Section
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(DesignConstants.spacing12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Brand Name
                      Text(
                        product.brand.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      
                      // Product Name
                      Flexible(
                        child: _HighlightedText(
                          text: product.name,
                          highlight: searchQuery,
                          maxLines: 2,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            height: 1.2,
                          ),
                          highlightStyle: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.primary,
                            fontSize: 12,
                            height: 1.2,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Rating
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: SmartWearColors.success,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 10,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${product.rating}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontSize: 8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '(${product.reviewCount})',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 6),
                      
                      // Price Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formatter.format(product.price),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: SmartWearColors.textPrimary,
                                  ),
                                ),
                                if (product.discountPercentage > 0) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    formatter.format(product.originalPrice),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    required this.highlight,
    required this.maxLines,
    required this.style,
    required this.highlightStyle,
  });

  final String text;
  final String? highlight;
  final int maxLines;
  final TextStyle? style;
  final TextStyle? highlightStyle;

  @override
  Widget build(BuildContext context) {
    final query = highlight?.trim();
    if (query == null || query.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);
    if (index == -1) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }

    return RichText(
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: highlightStyle,
          ),
          TextSpan(text: text.substring(index + query.length)),
        ],
      ),
    );
  }
}
