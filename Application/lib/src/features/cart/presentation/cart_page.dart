import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/design/design_constants.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';
import '../../../core/widgets/async_state_view.dart';
import 'cart_controller.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linesAsync = ref.watch(cartLinesProvider);
    final summary = ref.watch(cartSummaryProvider);

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      appBar: AppBar(
        title: Text('My Cart', style: SmartWearTypography.headings.copyWith(fontSize: 22)),
      ),
      body: linesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: SmartWearColors.primary, strokeWidth: 2.5)),
        error: (e, s) => const AsyncStateView(message: 'Cart is unavailable', icon: Icons.error_outline_rounded),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 80, height: 80, decoration: const BoxDecoration(color: SmartWearColors.badgeBg, shape: BoxShape.circle),
                child: const Icon(Icons.shopping_bag_outlined, size: 36, color: SmartWearColors.primary)),
              const SizedBox(height: 24),
              Text('Your cart is empty', style: SmartWearTypography.headings.copyWith(fontSize: 18)),
              const SizedBox(height: 8),
              Text('Add items to get started', style: SmartWearTypography.body.copyWith(color: SmartWearColors.textSecondary)),
              const SizedBox(height: 24),
              FilledButton(onPressed: () => context.go('/'), child: const Text('Start Shopping')),
            ]));
          }

          return Column(children: [
            Expanded(child: ListView.separated(
              padding: const EdgeInsets.all(20).copyWith(bottom: 100),
              itemCount: items.length,
              separatorBuilder: (c, i) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final line = items[index];
                return Dismissible(
                  key: ValueKey('${line.item.productId}-${line.item.size}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(color: SmartWearColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius)),
                    child: const Icon(Icons.delete_outline_rounded, color: SmartWearColors.error, size: 24),
                  ),
                  onDismissed: (_) => ref.read(cartControllerProvider.notifier).removeProduct(line.product.id, size: line.item.size),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: SmartWearColors.cardColor, borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius), boxShadow: DesignConstants.shadowsCard),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ClipRRect(borderRadius: BorderRadius.circular(DesignConstants.radiusSmall),
                        child: CachedNetworkImage(imageUrl: line.product.imageUrls.first, width: 80, height: 100, fit: BoxFit.cover)),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(line.product.brand.toUpperCase(), style: SmartWearTypography.caption.copyWith(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                        const SizedBox(height: 4),
                        Text(line.product.name, style: SmartWearTypography.body.copyWith(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: SmartWearColors.backgroundWarm, borderRadius: BorderRadius.circular(DesignConstants.chipCornerRadius)),
                          child: Text('Size: ${line.item.size}', style: SmartWearTypography.caption.copyWith(fontSize: 11))),
                        const SizedBox(height: 10),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('₹${line.lineTotal.toInt()}', style: SmartWearTypography.price.copyWith(fontSize: 16, color: SmartWearColors.primary)),
                          Container(
                            decoration: BoxDecoration(color: SmartWearColors.backgroundWarm, borderRadius: BorderRadius.circular(DesignConstants.radiusPill)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              _QtyButton(icon: Icons.remove_rounded, onTap: () {
                                if (line.item.quantity > 1) ref.read(cartControllerProvider.notifier).updateQuantity(line.item, line.item.quantity - 1);
                              }),
                              Padding(padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: Text('${line.item.quantity}', style: SmartWearTypography.label.copyWith(fontSize: 14))),
                              _QtyButton(icon: Icons.add_rounded, onTap: () => ref.read(cartControllerProvider.notifier).updateQuantity(line.item, line.item.quantity + 1)),
                            ]),
                          ),
                        ]),
                      ])),
                    ]),
                  ),
                );
              },
            )),
            // Bottom Summary
            Container(
              padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).padding.bottom + 16),
              decoration: BoxDecoration(color: SmartWearColors.cardColor, boxShadow: DesignConstants.shadowsNavBar),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Subtotal', style: SmartWearTypography.body),
                  Text('₹${summary.subtotal.toInt()}', style: SmartWearTypography.price.copyWith(fontSize: 15)),
                ]),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Delivery', style: SmartWearTypography.body),
                  Text(summary.deliveryFee == 0 ? 'FREE' : '₹${summary.deliveryFee.toInt()}',
                    style: SmartWearTypography.label.copyWith(color: summary.deliveryFee == 0 ? SmartWearColors.success : SmartWearColors.textBody)),
                ]),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, child: FilledButton(
                  onPressed: () => context.push('/checkout'),
                  child: Text('Checkout  •  ₹${summary.total.toInt()}'),
                )),
              ]),
            ),
          ]);
        },
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(
      width: 32, height: 32, alignment: Alignment.center,
      child: Icon(icon, size: 16, color: SmartWearColors.textBody),
    ));
  }
}
