import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/di/providers.dart';
import '../../../core/widgets/async_state_view.dart';
import '../domain/cart_models.dart';
import '../../orders/domain/order_models.dart';
import '../presentation/cart_controller.dart';
import '../../profile/domain/profile_models.dart';

class CheckoutPage extends ConsumerWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartLines = ref.watch(cartLinesProvider);
    final profile = ref.watch(profileControllerProvider);
    final summary = ref.watch(cartSummaryProvider);
    final checkout = ref.watch(checkoutFlowControllerProvider);
    final formatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.5),
      appBar: AppBar(
        title: Text(
          'Checkout',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: cartLines.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, stackTrace) => const AsyncStateView(
          message: 'Checkout is unavailable right now.',
          icon: Icons.error_outline,
        ),
        data: (lines) {
          if (lines.isEmpty) {
            return const AsyncStateView(
              message: 'Add something to cart before checkout.',
              icon: Icons.shopping_cart_outlined,
            );
          }

          return profile.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (error, stackTrace) => const AsyncStateView(
              message: 'Profile details are unavailable.',
              icon: Icons.person_outline,
            ),
            data: (snapshot) {
              if (snapshot.addresses.isEmpty) {
                return AsyncStateView(
                  message: 'Add an address before checkout.',
                  icon: Icons.location_off_outlined,
                  actionLabel: 'Manage addresses',
                  onAction: () => context.push('/addresses'),
                );
              }
              final defaultAddress = snapshot.addresses.firstWhere(
                (item) => item.isDefault,
                orElse: () => snapshot.addresses.first,
              );
              ref
                  .read(checkoutFlowControllerProvider.notifier)
                  .initialize(defaultAddress);

              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        // Step 1: Delivery Address
                        _CheckoutStepCard(
                          stepNumber: 1,
                          title: 'Delivery Address',
                          isActive: true,
                          child: Column(
                            children: snapshot.addresses
                                .map(
                                  (address) => _AddressCard(
                                    address: address,
                                    isSelected: checkout.selectedAddress?.id == address.id,
                                    onTap: () => ref
                                        .read(checkoutFlowControllerProvider.notifier)
                                        .selectAddress(address),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Step 2: Payment Method
                        _CheckoutStepCard(
                          stepNumber: 2,
                          title: 'Payment Method',
                          isActive: checkout.selectedAddress != null,
                          child: Column(
                            children: PaymentMethod.values
                                .map(
                                  (method) => _PaymentMethodCard(
                                    method: method,
                                    isSelected: checkout.paymentMethod == method,
                                    onTap: () => ref
                                        .read(checkoutFlowControllerProvider.notifier)
                                        .selectPaymentMethod(method),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Step 3: Order Summary
                        _CheckoutStepCard(
                          stepNumber: 3,
                          title: 'Order Summary',
                          isActive: checkout.selectedAddress != null && checkout.paymentMethod != null,
                          child: _OrderSummaryCard(
                            lines: lines,
                            summary: summary,
                            paymentMethod: checkout.paymentMethod,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Bottom Button
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        onPressed: checkout.selectedAddress == null || checkout.paymentMethod == null
                            ? null
                            : () => _placeOrder(context, ref, summary, lines),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFE91E63),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'PLACE ORDER • ${formatter.format(summary.total)}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _placeOrder(
    BuildContext context,
    WidgetRef ref,
    PriceSummary summary,
    List<CartLineItem> lines,
  ) async {
    final input = ref
        .read(checkoutFlowControllerProvider.notifier)
        .buildInput(
          items: lines.map((line) => line.toOrderSnapshot()).toList(),
          summary: summary,
        );
    final result = await ref
        .read(orderControllerProvider.notifier)
        .placeOrder(input);
    await ref.read(cartControllerProvider.notifier).clearCart();
    if (!context.mounted || result.order == null) {
      return;
    }
    context.go('/payment-status/${result.order!.id}');
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.title,
    required this.child,
  });

  final String step;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 14, child: Text(step)),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _CheckoutStepCard extends StatelessWidget {
  const _CheckoutStepCard({
    required this.stepNumber,
    required this.title,
    required this.isActive,
    required this.child,
  });

  final int stepNumber;
  final String title;
  final bool isActive;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step Header
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFFE91E63) : theme.colorScheme.outline.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      '$stepNumber',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isActive ? Colors.white : theme.colorScheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isActive ? const Color(0xFF212121) : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.isSelected,
    required this.onTap,
  });

  final AppAddress address;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE91E63).withValues(alpha: 0.05) : Colors.transparent,
          border: Border.all(
            color: isSelected ? const Color(0xFFE91E63) : theme.colorScheme.outline.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE91E63) : Colors.transparent,
                border: Border.all(
                  color: isSelected ? const Color(0xFFE91E63) : theme.colorScheme.outline.withValues(alpha: 0.5),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${address.line1}, ${address.line2}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${address.city} - ${address.pincode}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Phone: ${address.phone}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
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

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE91E63).withValues(alpha: 0.05) : Colors.transparent,
          border: Border.all(
            color: isSelected ? const Color(0xFFE91E63) : theme.colorScheme.outline.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE91E63) : Colors.transparent,
                border: Border.all(
                  color: isSelected ? const Color(0xFFE91E63) : theme.colorScheme.outline.withValues(alpha: 0.5),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                method.label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              _getPaymentIcon(method),
              color: theme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPaymentIcon(PaymentMethod method) {
    return switch (method) {
      PaymentMethod.upi => Icons.account_balance,
      PaymentMethod.card => Icons.credit_card,
      PaymentMethod.cod => Icons.money,
    };
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({
    required this.lines,
    required this.summary,
    required this.paymentMethod,
  });

  final List<CartLineItem> lines;
  final PriceSummary summary;
  final PaymentMethod paymentMethod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);
    
    return Column(
      children: [
        // Items Summary
        _SummaryRow(
          label: 'Items (${lines.length})',
          value: formatter.format(summary.subtotal),
        ),
        const SizedBox(height: 12),
        _SummaryRow(
          label: 'Discount',
          value: '-${formatter.format(summary.discount)}',
          valueColor: const Color(0xFF4CAF50),
        ),
        const SizedBox(height: 12),
        _SummaryRow(
          label: 'Delivery',
          value: summary.deliveryFee == 0 ? 'FREE' : formatter.format(summary.deliveryFee),
        ),
        const Divider(height: 24),
        _SummaryRow(
          label: 'Total Amount',
          value: formatter.format(summary.total),
          isBold: true,
          valueColor: const Color(0xFFE91E63),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Payment via ${paymentMethod.label}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: isBold ? const Color(0xFF212121) : theme.colorScheme.onSurface,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? (isBold ? const Color(0xFF212121) : theme.colorScheme.onSurface),
          ),
        ),
      ],
    );
  }
}
