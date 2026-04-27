import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/design_constants.dart';
import '../../../core/di/providers.dart';
import '../../../core/widgets/async_state_view.dart';
import 'cart_controller.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = ref.watch(cartLinesProvider);
    final summary = ref.watch(cartSummaryProvider);
    final formatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Cart (${lines.when(data: (items) => items.fold<int>(0, (sum, item) => sum + item.item.quantity), loading: () => 0, error: (_, __) => 0)})',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
      ),
      backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.5),
      body: lines.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, stackTrace) => const AsyncStateView(
          message: 'Cart is unavailable right now.',
          icon: Icons.shopping_bag_outlined,
        ),
        data: (items) {
          if (items.isEmpty) {
            return AsyncStateView(
              message: 'Your cart is empty.\nStart adding your favorites!',
              icon: Icons.remove_shopping_cart_outlined,
              actionLabel: 'Continue Shopping',
              onAction: () => context.go('/'),
            );
          }

          return Column(
            children: [
              // Cart Items
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(DesignConstants.spacing16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final line = items[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: DesignConstants.spacing16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
                        boxShadow: DesignConstants.shadowsSmall,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(DesignConstants.spacing16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Product Image
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(DesignConstants.radiusMedium),
                                boxShadow: DesignConstants.shadowsSubtle,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(DesignConstants.radiusMedium),
                                child: CachedNetworkImage(
                                  imageUrl: line.product.imageUrls.first,
                                  width: 90,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.3),
                                    child: Icon(
                                      Icons.image_outlined,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: DesignConstants.spacing16),
                            
                            // Product Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Brand
                                  Text(
                                    line.product.brand.toUpperCase(),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: DesignConstants.spacing4),
                                  
                                  // Product Name
                                  Text(
                                    line.product.name,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      height: 1.2,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: DesignConstants.spacing8),
                                  
                                  // Size Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Size: ${line.item.size}',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: DesignConstants.spacing12),
                                  
                                  // Price Row
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        formatter.format(line.lineTotal),
                                        style: theme.textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                          color: const Color(0xFF212121),
                                        ),
                                      ),
                                      
                                      // Quantity Stepper
                                      _QuantityStepper(
                                        quantity: line.item.quantity,
                                        onDecrement: () => ref
                                            .read(cartControllerProvider.notifier)
                                            .updateQuantity(
                                              line.item,
                                              line.item.quantity - 1,
                                            ),
                                        onIncrement: () => ref
                                            .read(cartControllerProvider.notifier)
                                            .updateQuantity(
                                              line.item,
                                              line.item.quantity + 1,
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
                  },
                ),
              ),
              
              // Bottom Summary Section
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(DesignConstants.spacing20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Price Summary
                      Container(
                        padding: const EdgeInsets.all(DesignConstants.spacing16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
                        ),
                        child: Column(
                          children: [
                            _PriceRow(
                              label: 'Subtotal',
                              value: formatter.format(summary.subtotal),
                              theme: theme,
                            ),
                            const SizedBox(height: DesignConstants.spacing8),
                            _PriceRow(
                              label: 'Discount',
                              value: '- ${formatter.format(summary.discount)}',
                              theme: theme,
                              isDiscount: true,
                            ),
                            const SizedBox(height: DesignConstants.spacing8),
                            _PriceRow(
                              label: 'Delivery',
                              value: summary.deliveryFee == 0
                                  ? 'FREE'
                                  : formatter.format(summary.deliveryFee),
                              theme: theme,
                            ),
                            const Divider(height: DesignConstants.spacing20),
                            _PriceRow(
                              label: 'Total',
                              value: formatter.format(summary.total),
                              theme: theme,
                              isTotal: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: DesignConstants.spacing20),
                      
                      // Checkout Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FilledButton(
                          onPressed: () => context.push('/checkout'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE91E63),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(DesignConstants.radiusPill),
                            ),
                          ),
                          child: Text(
                            'Proceed to Checkout',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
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

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.3),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrement Button
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                bottomLeft: Radius.circular(8),
              ),
              onTap: onDecrement,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                child: Icon(
                  Icons.remove_rounded,
                  size: 16,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          Container(
            width: 40,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.symmetric(
                vertical: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
            ),
            child: Text(
              '$quantity',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          // Increment Button
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
              onTap: onIncrement,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                child: Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    required this.theme,
    this.isDiscount = false,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final ThemeData theme;
  final bool isDiscount;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            fontSize: isTotal ? 15 : 13,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
            color: isDiscount ? theme.colorScheme.primary : null,
            fontSize: isTotal ? 16 : 13,
          ),
        ),
      ],
    );
  }
}
