import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/design/design_constants.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';
import '../domain/product.dart';

class FeedCard extends ConsumerStatefulWidget {
  const FeedCard({super.key, required this.product, this.compact = false});
  final Product product;
  final bool compact;

  @override
  ConsumerState<FeedCard> createState() => _FeedCardState();
}

class _FeedCardState extends ConsumerState<FeedCard> with SingleTickerProviderStateMixin {
  late final AnimationController _tapCtrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _tapCtrl = AnimationController(vsync: this, duration: DesignConstants.animationVeryFast);
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _tapCtrl, curve: DesignConstants.curveSmooth),
    );
  }

  @override
  void dispose() { _tapCtrl.dispose(); super.dispose(); }

  void _showQuickAdd(BuildContext ctx) {
    showModalBottomSheet(context: ctx, isScrollControlled: true,
      builder: (_) => _QuickAddSheet(product: widget.product));
  }

  @override
  Widget build(BuildContext context) {
    final wishIds = ref.watch(wishlistControllerProvider).valueOrNull ?? <String>{};
    final isWish = wishIds.contains(widget.product.id);
    final hasDisc = widget.product.discountPercentage > 0;

    return GestureDetector(
      onTapDown: (_) => _tapCtrl.forward(),
      onTapUp: (_) { _tapCtrl.reverse(); context.push('/product/${widget.product.id}'); },
      onTapCancel: () => _tapCtrl.reverse(),
      onLongPress: () => _showQuickAdd(context),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            color: SmartWearColors.cardColor,
            borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
            boxShadow: DesignConstants.shadowsCard,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 3, child: Stack(children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(DesignConstants.cardCornerRadius)),
                child: SizedBox(width: double.infinity, child: CachedNetworkImage(
                  imageUrl: widget.product.imageUrls.first, fit: BoxFit.cover,
                  placeholder: (c, u) => Container(color: SmartWearColors.shimmerBase,
                    child: const Center(child: Icon(Icons.image_outlined, color: SmartWearColors.textCaption, size: 28))),
                  errorWidget: (c, u, e) => Container(color: SmartWearColors.shimmerBase,
                    child: const Center(child: Icon(Icons.broken_image_outlined, color: SmartWearColors.textCaption, size: 28))),
                )),
              ),
              Positioned(right: 10, top: 10, child: GestureDetector(
                onTap: () => ref.read(wishlistControllerProvider.notifier).toggle(widget.product.id),
                child: Container(width: 34, height: 34,
                  decoration: BoxDecoration(color: SmartWearColors.cardColor.withValues(alpha: 0.9), shape: BoxShape.circle, boxShadow: DesignConstants.shadowsSubtle),
                  child: AnimatedSwitcher(duration: DesignConstants.animationFast,
                    child: Icon(isWish ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      key: ValueKey(isWish), color: isWish ? SmartWearColors.wishlistRed : SmartWearColors.iconDefault, size: 18))),
              )),
              if (hasDisc) Positioned(left: 10, top: 10, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: SmartWearColors.primary, borderRadius: BorderRadius.circular(DesignConstants.radiusPill)),
                child: Text('${widget.product.discountPercentage.toInt()}% OFF',
                  style: SmartWearTypography.label.copyWith(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
              )),
              if (widget.product.trending && !hasDisc) Positioned(left: 10, top: 10, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: SmartWearColors.ratingGold, borderRadius: BorderRadius.circular(DesignConstants.radiusPill)),
                child: Text('Trending', style: SmartWearTypography.label.copyWith(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
              )),
            ])),
            Expanded(flex: 2, child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(widget.product.brand.toUpperCase(), style: SmartWearTypography.caption.copyWith(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.8), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Flexible(child: Text(widget.product.name, style: SmartWearTypography.body.copyWith(fontWeight: FontWeight.w600, fontSize: 13, height: 1.2, color: SmartWearColors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star_rounded, size: 13, color: SmartWearColors.ratingGold),
                  const SizedBox(width: 3),
                  Text('${widget.product.rating}', style: SmartWearTypography.label.copyWith(fontSize: 11, color: SmartWearColors.textBody)),
                  const SizedBox(width: 4),
                  Text('(${widget.product.reviewCount})', style: SmartWearTypography.caption.copyWith(fontSize: 10)),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Text('₹${widget.product.price.toInt()}', style: SmartWearTypography.price.copyWith(fontSize: 15)),
                  if (hasDisc) ...[const SizedBox(width: 6),
                    Text('₹${widget.product.originalPrice.toInt()}', style: SmartWearTypography.caption.copyWith(fontSize: 11, decoration: TextDecoration.lineThrough))],
                ]),
              ]),
            )),
          ]),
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
    return SafeArea(child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(imageUrl: widget.product.imageUrls.first, width: 64, height: 80, fit: BoxFit.cover)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.product.name, style: SmartWearTypography.headings.copyWith(fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text('₹${widget.product.price.toInt()}', style: SmartWearTypography.price.copyWith(fontSize: 16, color: SmartWearColors.primary)),
          ])),
        ]),
        const SizedBox(height: 24),
        Text('Select Size', style: SmartWearTypography.headings.copyWith(fontSize: 14)),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: widget.product.sizes.map((size) {
          final sel = _selectedSize == size;
          return GestureDetector(onTap: () => setState(() => _selectedSize = size),
            child: AnimatedContainer(duration: DesignConstants.animationFast,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: sel ? SmartWearColors.primary : SmartWearColors.backgroundWarm,
                borderRadius: BorderRadius.circular(DesignConstants.chipCornerRadius),
                border: sel ? null : Border.all(color: SmartWearColors.border)),
              child: Text(size, style: SmartWearTypography.label.copyWith(fontSize: 13, color: sel ? Colors.white : SmartWearColors.textBody))));
        }).toList()),
        const SizedBox(height: 28),
        SizedBox(width: double.infinity, child: FilledButton(
          onPressed: _selectedSize == null ? null : () {
            ref.read(cartControllerProvider.notifier).addProduct(widget.product, size: _selectedSize!);
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.product.name} added!'), backgroundColor: SmartWearColors.success));
          },
          child: const Text('Add to Cart'))),
      ]),
    ));
  }
}
