import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/catalog_state_models.dart';
import '../../domain/product.dart';
import '../widgets/product_card.dart';

final productProvider = FutureProvider.autoDispose.family<Product, String>(
  (ref, productId) => ref.read(catalogRepositoryProvider).getProduct(productId),
);

final recommendationBundleProvider = FutureProvider.autoDispose
    .family<RecommendationBundle, String>((ref, productId) {
      return ref
          .read(catalogRepositoryProvider)
          .getRecommendationBundle(productId);
    });

final selectedSizeProvider = StateProvider.autoDispose.family<String?, String>(
  (ref, productId) => null,
);

class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  bool _trackedView = false;
  bool _addedPulse = false;

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productProvider(widget.productId));
    final formatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      body: productAsync.when(
        loading: () => const _DetailSkeleton(),
        error: (error, stackTrace) => AsyncStateView(
          message: 'Product details are unavailable right now.',
          icon: Icons.shopping_bag_outlined,
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(productProvider(widget.productId)),
        ),
        data: (product) {
          if (!_trackedView) {
            _trackedView = true;
            Future<void>.microtask(() async {
              await ref.read(catalogRepositoryProvider).recordView(product.id);
              ref.read(interactionTickProvider.notifier).state++;
            });
          }

          final selectedSize = ref.watch(selectedSizeProvider(product.id));
          final bundle = ref.watch(recommendationBundleProvider(product.id));

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 450,
                backgroundColor: Colors.white,
                elevation: 0,
                actions: [
                  // Wishlist Button
                  Consumer(
                    builder: (context, ref, child) {
                      final wishlistIds = ref.watch(wishlistControllerProvider).valueOrNull ?? {};
                      final isWishlisted = wishlistIds.contains(product.id);
                      return IconButton(
                        onPressed: () => ref
                            .read(wishlistControllerProvider.notifier)
                            .toggle(product.id),
                        icon: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          color: isWishlisted ? const Color(0xFFE91E63) : null,
                        ),
                      );
                    },
                  ),
                  // Share Button
                  IconButton(
                    onPressed: () {
                      // TODO: Implement share functionality
                    },
                    icon: const Icon(Icons.share_outlined),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      // Image Carousel
                      PageView.builder(
                        itemCount: product.imageUrls.length,
                        itemBuilder: (context, index) => Hero(
                          tag: 'product_${product.id}',
                          child: CachedNetworkImage(
                            imageUrl: product.imageUrls[index],
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Theme.of(context).colorScheme.surfaceVariant.withValues(alpha: 0.3),
                              child: Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  size: 40,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Theme.of(context).colorScheme.surfaceVariant.withValues(alpha: 0.3),
                              child: Center(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  size: 40,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Image Indicators
                      if (product.imageUrls.length > 1)
                        Positioned(
                          bottom: 20,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              product.imageUrls.length,
                              (index) => Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                sliver: SliverList.list(
                  children: [
                    // Brand Name
                    Text(
                      product.brand.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFFE91E63),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Product Name
                    Text(
                      product.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: const Color(0xFF212121),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Rating and Reviews
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4CAF50),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${product.rating}',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${product.reviewCount} Reviews',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Price Section
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatter.format(product.price),
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF212121),
                            fontSize: 28,
                          ),
                        ),
                        if (product.discountPercentage > 0) ...[
                          const SizedBox(width: 12),
                          Text(
                            formatter.format(product.originalPrice),
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE91E63),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${product.discountPercentage.toInt()}% OFF',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Delivery Info
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE91E63).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.local_shipping_outlined,
                              color: const Color(0xFFE91E63),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Free Delivery',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Estimate delivery in ${product.deliveryDays} day${product.deliveryDays > 1 ? 's' : ''}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Size Selection
                    Text(
                      'SELECT SIZE',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: product.sizes
                          .map(
                            (size) => _SizeChip(
                              size: size,
                              isSelected: selectedSize == size,
                              onTap: () => ref
                                  .read(selectedSizeProvider(product.id).notifier)
                                  .state = selectedSize == size ? null : size,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: AnimatedScale(
                            scale: _addedPulse ? 1.02 : 1,
                            duration: const Duration(milliseconds: 180),
                            child: FilledButton(
                              onPressed: () => _addToCart(product, selectedSize),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFE91E63),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.shopping_bag_outlined, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'ADD TO CART',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Consumer(
                            builder: (context, ref, child) {
                              final wishlistIds = ref.watch(wishlistControllerProvider).valueOrNull ?? {};
                              final isWishlisted = wishlistIds.contains(product.id);
                              return IconButton(
                                onPressed: () => ref
                                    .read(wishlistControllerProvider.notifier)
                                    .toggle(product.id),
                                icon: Icon(
                                  isWishlisted ? Icons.favorite : Icons.favorite_border,
                                  color: isWishlisted ? const Color(0xFFE91E63) : null,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ...product.descriptionSections.entries.map(
                      (entry) => ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(
                          entry.key,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(entry.value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const SectionHeader(
                      title: 'Ratings & Reviews',
                      subtitle: 'Useful feedback from recent buyers',
                    ),
                    const SizedBox(height: 14),
                    ...product.reviews.map(
                      (review) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(child: Text(review.author[0])),
                          title: Text(review.author),
                          subtitle: Text(review.comment),
                          trailing: Text('${review.rating}'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    bundle.when(
                      loading: () => const SizedBox(
                        height: 320,
                        child: Row(
                          children: [
                            Expanded(child: ProductCardSkeleton()),
                            SizedBox(width: 12),
                            Expanded(child: ProductCardSkeleton()),
                          ],
                        ),
                      ),
                      error: (error, stackTrace) => const SizedBox.shrink(),
                      data: (recommendations) => Column(
                        children: [
                          _RecommendationRail(
                            title: 'Because you viewed',
                            subtitle:
                                'Continue exploring styles close to your recent activity',
                            products: recommendations.becauseYouViewed,
                          ),
                          _RecommendationRail(
                            title: 'Similar products',
                            subtitle: 'Closest category and tag matches',
                            products: recommendations.similarProducts,
                          ),
                          _RecommendationRail(
                            title: 'Frequently bought together',
                            subtitle: 'Pairs often added around this product',
                            products: recommendations.frequentlyBoughtTogether,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addToCart(Product product, String? selectedSize) async {
    if (selectedSize == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a size before adding to cart.'),
        ),
      );
      return;
    }

    setState(() => _addedPulse = true);
    await ref
        .read(cartControllerProvider.notifier)
        .addProduct(product, size: selectedSize);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${product.name} added to cart')));
    Future<void>.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() => _addedPulse = false);
      }
    });
  }
}

class _RecommendationRail extends StatelessWidget {
  const _RecommendationRail({
    required this.title,
    required this.subtitle,
    required this.products,
  });

  final String title;
  final String subtitle;
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title, subtitle: subtitle),
          const SizedBox(height: 14),
          SizedBox(
            height: 320,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) => SizedBox(
                width: 220,
                child: ProductCard(product: products[index]),
              ),
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemCount: products.length,
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.size,
    required this.isSelected,
    required this.onTap,
  });

  final String size;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected 
              ? const Color(0xFFE91E63) 
              : Colors.transparent,
          border: Border.all(
            color: isSelected 
                ? const Color(0xFFE91E63)
                : theme.colorScheme.outline.withValues(alpha: 0.5),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          size,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: isSelected 
                ? Colors.white 
                : theme.colorScheme.onSurface,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AppSkeleton(child: Container(height: 450, color: Colors.white)),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(height: 20, color: Colors.black12),
              const SizedBox(height: 12),
              Container(height: 18, width: 220, color: Colors.black12),
            ],
          ),
        ),
      ],
    );
  }
}
