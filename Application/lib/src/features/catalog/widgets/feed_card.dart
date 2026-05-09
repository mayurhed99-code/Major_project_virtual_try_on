import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';
import '../domain/product.dart';
import '../try_on/camera_permission_helper.dart';

class FeedCard extends ConsumerWidget {
  const FeedCard({super.key, required this.product});

  final Product product;

  void _showQuickAddSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return _QuickAddSheet(product: product);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistIds = ref.watch(wishlistControllerProvider).valueOrNull ?? {};
    final isWishlisted = wishlistIds.contains(product.id);

    return GestureDetector(
      onLongPress: () => _showQuickAddSheet(context, ref),
      child: Container(
        decoration: BoxDecoration(
          color: SmartWearColors.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SmartWearColors.divider, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Section
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: CachedNetworkImage(
                    imageUrl: product.imageUrls.first,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => AspectRatio(
                      aspectRatio: 0.75,
                      child: Container(color: SmartWearColors.surface),
                    ),
                    errorWidget: (context, url, error) => AspectRatio(
                      aspectRatio: 0.75,
                      child: Container(
                        color: SmartWearColors.surface,
                        child: const Icon(Icons.error),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        color: Colors.white.withValues(alpha: 0.1),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => ref
                                  .read(wishlistControllerProvider.notifier)
                                  .toggle(product.id),
                              child: Icon(
                                isWishlisted
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isWishlisted
                                    ? SmartWearColors.accent
                                    : Colors.white,
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.visibility_outlined,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '1.2k',
                              style: SmartWearTypography.body.copyWith(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Details Section
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product.brand,
                          style: SmartWearTypography.body.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: SmartWearColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '₹${product.price.toInt()}',
                        style: SmartWearTypography.price.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: SmartWearColors.textPrimary,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: SmartWearTypography.body.copyWith(
                          fontSize: 10,
                          color: SmartWearColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '|',
                        style: SmartWearTypography.body.copyWith(
                          fontSize: 10,
                          color: SmartWearColors.divider,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (product.trending)
                        Text(
                          'Trending 🔥',
                          style: SmartWearTypography.body.copyWith(
                            fontSize: 10,
                            color: SmartWearColors.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _showQuickAddSheet(context, ref),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 0),
                            minimumSize: const Size(0, 36),
                          ),
                          child: Text(
                            'Quick Add +',
                            style: SmartWearTypography.headings.copyWith(
                              fontSize: 12,
                              color: SmartWearColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () =>
                            requestCameraAndNavigate(context, product.id),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 0),
                          minimumSize: const Size(0, 36),
                          side: const BorderSide(
                            color: SmartWearColors.divider,
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          color: SmartWearColors.accent,
                          size: 18,
                        ),
                      ),
                    ],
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

class _QuickAddSheet extends ConsumerStatefulWidget {
  const _QuickAddSheet({required this.product});

  final Product product;

  @override
  ConsumerState<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<_QuickAddSheet> {
  String? _selectedSize;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: widget.product.imageUrls.first,
                    width: 60,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name,
                        style: SmartWearTypography.headings.copyWith(
                          fontSize: 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${widget.product.price.toInt()}',
                        style: SmartWearTypography.price.copyWith(
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Select Size',
              style: SmartWearTypography.headings.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.product.sizes.map((size) {
                final isSelected = _selectedSize == size;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSize = size),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? SmartWearColors.secondary
                          : SmartWearColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? SmartWearColors.secondary
                            : SmartWearColors.divider,
                      ),
                    ),
                    child: Text(
                      size,
                      style: SmartWearTypography.body.copyWith(
                        color: isSelected
                            ? SmartWearColors.primary
                            : SmartWearColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _selectedSize == null
                    ? null
                    : () {
                        ref
                            .read(cartControllerProvider.notifier)
                            .addProduct(widget.product, size: _selectedSize!);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${widget.product.name} added!'),
                            backgroundColor: SmartWearColors.secondary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Add to Cart',
                  style: SmartWearTypography.headings.copyWith(
                    color: SmartWearColors.primary,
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
