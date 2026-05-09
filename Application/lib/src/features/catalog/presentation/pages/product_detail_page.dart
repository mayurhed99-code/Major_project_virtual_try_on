import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/smartwear_colors.dart';
import '../../../../core/theme/smartwear_typography.dart';
import '../../../../core/widgets/ai_fit_score_card.dart';
import '../../domain/product.dart';
import '../../try_on/camera_permission_helper.dart';

final productProvider = FutureProvider.autoDispose.family<Product, String>((
  ref,
  productId,
) {
  return ref.read(catalogRepositoryProvider).getProduct(productId);
});

class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  String? _selectedSize;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(catalogRepositoryProvider).recordView(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productProvider(widget.productId));

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      body: productAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: SmartWearColors.secondary),
        ),
        error: (error, stack) =>
            const Center(child: Text('Error loading product')),
        data: (product) {
          final wishlistIds =
              ref.watch(wishlistControllerProvider).valueOrNull ?? <String>{};
          final isWishlisted = wishlistIds.contains(product.id);
          final hasDiscount = product.originalPrice > product.price;

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.65,
                      child: Stack(
                        children: [
                          PageView.builder(
                            itemCount: product.imageUrls.length,
                            onPageChanged: (index) {
                              setState(() => _currentImageIndex = index);
                            },
                            itemBuilder: (context, index) {
                              return CachedNetworkImage(
                                imageUrl: product.imageUrls[index],
                                fit: BoxFit.cover,
                              );
                            },
                          ),
                          Positioned(
                            top: MediaQuery.of(context).padding.top + 16,
                            left: 16,
                            child: IconButton(
                              onPressed: () => context.pop(),
                              icon: const Icon(Icons.arrow_back),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black45,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          Positioned(
                            top: MediaQuery.of(context).padding.top + 16,
                            right: 16,
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () {},
                                  icon: const Icon(Icons.more_horiz),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.black45,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () => ref
                                      .read(wishlistControllerProvider.notifier)
                                      .toggle(product.id),
                                  icon: Icon(
                                    isWishlisted
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: isWishlisted
                                        ? SmartWearColors.accent
                                        : Colors.white,
                                  ),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.black45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: 16,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                product.imageUrls.length,
                                (index) {
                                  return Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    width: _currentImageIndex == index ? 24 : 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: _currentImageIndex == index
                                          ? SmartWearColors.secondary
                                          : Colors.white54,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(24).copyWith(bottom: 120),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        Row(
                          children: [
                            Text(
                              product.brand,
                              style: SmartWearTypography.body.copyWith(
                                color: SmartWearColors.textSecondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: SmartWearColors.surface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                product.category.toUpperCase(),
                                style: SmartWearTypography.body.copyWith(
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.name,
                          style: SmartWearTypography.headings.copyWith(
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              'Rs. ${product.price.toInt()}',
                              style: SmartWearTypography.price.copyWith(
                                fontSize: 20,
                              ),
                            ),
                            if (hasDiscount) ...[
                              const SizedBox(width: 12),
                              Text(
                                'Rs. ${product.originalPrice.toInt()}',
                                style: SmartWearTypography.price.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                  color: SmartWearColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '(${product.discountPercentage.toInt()}% off)',
                                style: SmartWearTypography.price.copyWith(
                                  color: SmartWearColors.accent,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: SmartWearColors.secondary,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${product.rating.toStringAsFixed(1)} (${product.reviewCount} reviews)',
                              style: SmartWearTypography.body.copyWith(
                                color: SmartWearColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'SIZE SELECTOR',
                              style: SmartWearTypography.headings.copyWith(
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Size Guide ->',
                              style: SmartWearTypography.body.copyWith(
                                color: SmartWearColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          children: product.sizes.map((size) {
                            final isSelected = _selectedSize == size;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedSize = size),
                              child: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? SmartWearColors.secondary
                                      : SmartWearColors.surface,
                                  border: Border.all(
                                    color: isSelected
                                        ? SmartWearColors.secondary
                                        : SmartWearColors.divider,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  size,
                                  style: SmartWearTypography.headings.copyWith(
                                    color: isSelected
                                        ? SmartWearColors.primary
                                        : SmartWearColors.textPrimary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 32),
                        const AiFitScoreCard(score: 94),
                        const SizedBox(height: 32),
                        const Divider(),
                        Theme(
                          data: Theme.of(
                            context,
                          ).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: Text(
                              'DESCRIPTION',
                              style: SmartWearTypography.headings.copyWith(
                                fontSize: 14,
                              ),
                            ),
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.shortDescription,
                                    style: SmartWearTypography.body.copyWith(
                                      color: SmartWearColors.textSecondary,
                                    ),
                                  ),
                                  if (product.descriptionSections.isNotEmpty)
                                    const SizedBox(height: 16),
                                  ...product.descriptionSections.entries.map(
                                    (entry) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.key.toUpperCase(),
                                            style: SmartWearTypography.headings
                                                .copyWith(fontSize: 12),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            entry.value,
                                            style: SmartWearTypography.body
                                                .copyWith(
                                                  color: SmartWearColors
                                                      .textSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(24).copyWith(top: 16),
                  decoration: BoxDecoration(
                    color: SmartWearColors.background,
                    border: const Border(
                      top: BorderSide(
                        color: SmartWearColors.divider,
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            requestCameraAndNavigate(context, product.id),
                        icon: const Icon(
                          Icons.camera_alt_outlined,
                          color: SmartWearColors.accent,
                        ),
                        label: const Text(
                          'Try On',
                          style: TextStyle(color: SmartWearColors.accent),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: SmartWearColors.accent,
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FilledButton(
                          onPressed: _selectedSize == null
                              ? null
                              : () {
                                  ref
                                      .read(cartControllerProvider.notifier)
                                      .addProduct(
                                        product,
                                        size: _selectedSize!,
                                      );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Added to cart'),
                                    ),
                                  );
                                },
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Add to Cart'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
