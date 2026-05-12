import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/design/design_constants.dart';
import '../../../../core/theme/smartwear_colors.dart';
import '../../../../core/theme/smartwear_typography.dart';
import '../../../../core/widgets/ai_fit_score_card.dart';
import '../../domain/product.dart';
import '../../try_on/camera_permission_helper.dart';

final productProvider = FutureProvider.autoDispose.family<Product, String>((ref, productId) {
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
        loading: () => const Center(child: CircularProgressIndicator(color: SmartWearColors.primary, strokeWidth: 2.5)),
        error: (e, s) => Center(child: Text('Error loading product', style: SmartWearTypography.body)),
        data: (product) => _buildContent(context, product),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    final wishIds = ref.watch(wishlistControllerProvider).valueOrNull ?? <String>{};
    final isWish = wishIds.contains(product.id);
    final hasDisc = product.originalPrice > product.price;

    return Stack(children: [
      CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        // Image Gallery
        SliverToBoxAdapter(child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          child: Stack(children: [
            PageView.builder(
              itemCount: product.imageUrls.length,
              onPageChanged: (i) => setState(() => _currentImageIndex = i),
              itemBuilder: (c, i) => CachedNetworkImage(imageUrl: product.imageUrls[i], fit: BoxFit.cover),
            ),
            // Back Button
            Positioned(top: MediaQuery.of(context).padding.top + 12, left: 16,
              child: _CircleButton(icon: Icons.arrow_back_rounded, onTap: () => context.pop())),
            // Actions
            Positioned(top: MediaQuery.of(context).padding.top + 12, right: 16, child: Row(children: [
              _CircleButton(icon: Icons.camera_alt_outlined, onTap: () => requestCameraAndNavigate(context, product.id)),
              const SizedBox(width: 8),
              _CircleButton(
                icon: isWish ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                iconColor: isWish ? SmartWearColors.wishlistRed : null,
                onTap: () => ref.read(wishlistControllerProvider.notifier).toggle(product.id)),
            ])),
            // Page Indicators
            Positioned(bottom: 16, left: 0, right: 0, child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(product.imageUrls.length, (i) => AnimatedContainer(
                duration: DesignConstants.animationFast,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentImageIndex == i ? 22 : 7, height: 7,
                decoration: BoxDecoration(
                  color: _currentImageIndex == i ? SmartWearColors.primary : Colors.white60,
                  borderRadius: BorderRadius.circular(4)),
              )),
            )),
          ]),
        )),

        // Product Info
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
          sliver: SliverList(delegate: SliverChildListDelegate([
            // Brand + Category
            Row(children: [
              Text(product.brand, style: SmartWearTypography.label.copyWith(fontSize: 13, color: SmartWearColors.textSecondary)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: SmartWearColors.backgroundWarm, borderRadius: BorderRadius.circular(DesignConstants.chipCornerRadius)),
                child: Text(product.category, style: SmartWearTypography.caption.copyWith(fontSize: 11))),
            ]),
            const SizedBox(height: 10),
            // Name
            Text(product.name, style: SmartWearTypography.headings.copyWith(fontSize: 22)),
            const SizedBox(height: 14),
            // Price
            Row(children: [
              Text('₹${product.price.toInt()}', style: SmartWearTypography.price.copyWith(fontSize: 22, color: SmartWearColors.textPrimary)),
              if (hasDisc) ...[
                const SizedBox(width: 10),
                Text('₹${product.originalPrice.toInt()}', style: SmartWearTypography.caption.copyWith(fontSize: 15, decoration: TextDecoration.lineThrough)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: SmartWearColors.badgeBg, borderRadius: BorderRadius.circular(DesignConstants.radiusPill)),
                  child: Text('${product.discountPercentage.toInt()}% OFF', style: SmartWearTypography.label.copyWith(fontSize: 11, color: SmartWearColors.primary))),
              ],
            ]),
            const SizedBox(height: 10),
            // Rating
            Row(children: [
              ...List.generate(5, (i) => Icon(
                i < product.rating.floor() ? Icons.star_rounded : (i < product.rating.ceil() ? Icons.star_half_rounded : Icons.star_border_rounded),
                size: 18, color: SmartWearColors.ratingGold)),
              const SizedBox(width: 8),
              Text('${product.rating.toStringAsFixed(1)} (${product.reviewCount} reviews)', style: SmartWearTypography.caption.copyWith(fontSize: 13)),
            ]),
            const SizedBox(height: 28),
            // Size Selector
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('SELECT SIZE', style: SmartWearTypography.label.copyWith(fontSize: 13, letterSpacing: 0.5)),
              Text('Size Guide', style: SmartWearTypography.label.copyWith(fontSize: 13, color: SmartWearColors.primary)),
            ]),
            const SizedBox(height: 14),
            Wrap(spacing: 12, runSpacing: 12, children: product.sizes.map((size) {
              final sel = _selectedSize == size;
              return GestureDetector(
                onTap: () => setState(() => _selectedSize = size),
                child: AnimatedContainer(
                  duration: DesignConstants.animationFast,
                  width: 52, height: 52,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: sel ? SmartWearColors.primary : SmartWearColors.backgroundWarm,
                    border: sel ? null : Border.all(color: SmartWearColors.border)),
                  alignment: Alignment.center,
                  child: Text(size, style: SmartWearTypography.label.copyWith(
                    fontSize: 14, color: sel ? Colors.white : SmartWearColors.textBody))),
              );
            }).toList()),
            const SizedBox(height: 28),
            const AiFitScoreCard(score: 94),
            const SizedBox(height: 24),
            // Description
            Divider(color: SmartWearColors.divider),
            Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('DESCRIPTION', style: SmartWearTypography.label.copyWith(fontSize: 13, letterSpacing: 0.5)),
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(product.shortDescription, style: SmartWearTypography.body.copyWith(color: SmartWearColors.textSecondary, height: 1.6)),
                    if (product.descriptionSections.isNotEmpty) const SizedBox(height: 16),
                    ...product.descriptionSections.entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.key.toUpperCase(), style: SmartWearTypography.label.copyWith(fontSize: 11, letterSpacing: 0.5)),
                        const SizedBox(height: 4),
                        Text(e.value, style: SmartWearTypography.body.copyWith(color: SmartWearColors.textSecondary, height: 1.5)),
                      ]),
                    )),
                  ]),
                ],
              ),
            ),
            // Reviews
            if (product.reviews.isNotEmpty) ...[
              Divider(color: SmartWearColors.divider),
              const SizedBox(height: 8),
              Text('REVIEWS', style: SmartWearTypography.label.copyWith(fontSize: 13, letterSpacing: 0.5)),
              const SizedBox(height: 14),
              ...product.reviews.map((r) => _ReviewCard(review: r)),
            ],
          ])),
        ),
      ]),

      // Sticky Bottom CTA
      Positioned(bottom: 0, left: 0, right: 0, child: Container(
        padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).padding.bottom + 16),
        decoration: BoxDecoration(color: SmartWearColors.cardColor, boxShadow: DesignConstants.shadowsNavBar),
        child: Row(children: [
          OutlinedButton.icon(
            onPressed: () => requestCameraAndNavigate(context, product.id),
            icon: const Icon(Icons.camera_alt_outlined, size: 18, color: SmartWearColors.primary),
            label: Text('Try On', style: TextStyle(color: SmartWearColors.primary)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: SmartWearColors.primary, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignConstants.buttonCornerRadius))),
          ),
          const SizedBox(width: 14),
          Expanded(child: FilledButton(
            onPressed: _selectedSize == null ? null : () {
              ref.read(cartControllerProvider.notifier).addProduct(product, size: _selectedSize!);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart'), backgroundColor: SmartWearColors.success));
            },
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            child: const Text('Add to Cart'))),
        ]),
      )),
    ]);
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap, this.iconColor});
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(
      width: 40, height: 40,
      decoration: BoxDecoration(color: SmartWearColors.cardColor.withValues(alpha: 0.9), shape: BoxShape.circle, boxShadow: DesignConstants.shadowsSubtle),
      child: Icon(icon, size: 20, color: iconColor ?? SmartWearColors.textPrimary),
    ));
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});
  final ProductReview review;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SmartWearColors.backgroundWarm,
        borderRadius: BorderRadius.circular(DesignConstants.radiusMedium)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(review.author, style: SmartWearTypography.label.copyWith(fontSize: 13)),
          Row(children: [
            const Icon(Icons.star_rounded, size: 14, color: SmartWearColors.ratingGold),
            const SizedBox(width: 3),
            Text('${review.rating}', style: SmartWearTypography.label.copyWith(fontSize: 12)),
          ]),
        ]),
        const SizedBox(height: 6),
        Text(review.comment, style: SmartWearTypography.body.copyWith(fontSize: 13, color: SmartWearColors.textSecondary, height: 1.4)),
      ]),
    );
  }
}
