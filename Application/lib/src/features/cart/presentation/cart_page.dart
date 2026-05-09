import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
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
        title: Text(
          'Your Cart',
          style: SmartWearTypography.headings.copyWith(fontSize: 24),
        ),
      ),
      body: linesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: SmartWearColors.secondary),
        ),
        error: (error, stack) => const AsyncStateView(
          message: 'Cart is unavailable right now.',
          icon: Icons.error_outline,
        ),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 80,
                    color: SmartWearColors.divider,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Your cart is empty',
                    style: SmartWearTypography.headings.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Start Shopping'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16).copyWith(bottom: 100),
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final line = items[index];
                    return Dismissible(
                      key: ValueKey('${line.item.productId}-${line.item.size}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: SmartWearColors.accent,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        ref
                            .read(cartControllerProvider.notifier)
                            .removeProduct(
                              line.product.id,
                              size: line.item.size,
                            );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: line.product.imageUrls.first,
                                width: 80,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.product.brand.toUpperCase(),
                                    style: SmartWearTypography.body.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: SmartWearColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    line.product.name,
                                    style: SmartWearTypography.headings.copyWith(
                                      fontSize: 14,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Size: ${line.item.size}',
                                    style: SmartWearTypography.body.copyWith(
                                      fontSize: 12,
                                      color: SmartWearColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Rs. ${line.lineTotal.toInt()}',
                                        style: SmartWearTypography.price.copyWith(
                                          fontSize: 16,
                                          color: SmartWearColors.secondary,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: () {
                                              if (line.item.quantity > 1) {
                                                ref
                                                    .read(
                                                      cartControllerProvider
                                                          .notifier,
                                                    )
                                                    .updateQuantity(
                                                      line.item,
                                                      line.item.quantity - 1,
                                                    );
                                              }
                                            },
                                            icon: const Icon(
                                              Icons.remove,
                                              size: 16,
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            '${line.item.quantity}',
                                            style: SmartWearTypography.data
                                                .copyWith(fontSize: 14),
                                          ),
                                          const SizedBox(width: 12),
                                          IconButton(
                                            onPressed: () {
                                              ref
                                                  .read(
                                                    cartControllerProvider
                                                        .notifier,
                                                  )
                                                  .updateQuantity(
                                                    line.item,
                                                    line.item.quantity + 1,
                                                  );
                                            },
                                            icon: const Icon(
                                              Icons.add,
                                              size: 16,
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ],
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
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: SmartWearColors.surface,
                  border: const Border(
                    top: BorderSide(
                      color: SmartWearColors.divider,
                      width: 0.5,
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Subtotal', style: SmartWearTypography.body),
                          Text(
                            'Rs. ${summary.subtotal.toInt()}',
                            style: SmartWearTypography.price,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Delivery', style: SmartWearTypography.body),
                          Text(
                            summary.deliveryFee == 0
                                ? 'FREE'
                                : 'Rs. ${summary.deliveryFee.toInt()}',
                            style: SmartWearTypography.price.copyWith(
                              color: summary.deliveryFee == 0
                                  ? SmartWearColors.secondary
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => context.push('/checkout'),
                          style: FilledButton.styleFrom(
                            backgroundColor: SmartWearColors.accent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            'Checkout • Rs. ${summary.total.toInt()}',
                            style: SmartWearTypography.headings.copyWith(
                              color: Colors.white,
                            ),
                          ),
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
