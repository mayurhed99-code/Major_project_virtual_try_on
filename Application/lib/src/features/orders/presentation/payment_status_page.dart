import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';
import '../../../core/design/design_constants.dart';
import '../domain/order_models.dart';
import 'order_controller.dart';

class PaymentStatusPage extends ConsumerWidget {
  const PaymentStatusPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      body: SafeArea(
        child: orderAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: SmartWearColors.primary),
          ),
          error: (error, stackTrace) => _buildStatusContent(
            context: context,
            ref: ref,
            isSuccess: false,
            isError: true,
          ),
          data: (order) {
            final isSuccess = order.paymentStatus == PaymentStatus.success;
            return _buildStatusContent(
              context: context,
              ref: ref,
              isSuccess: isSuccess,
              order: order,
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusContent({
    required BuildContext context,
    required WidgetRef ref,
    required bool isSuccess,
    bool isError = false,
    OrderDetail? order,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: isSuccess
                    ? SmartWearColors.success.withValues(alpha: 0.1)
                    : SmartWearColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSuccess
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
                size: 56,
                color: isSuccess ? SmartWearColors.success : SmartWearColors.error,
              ),
            ),
            const SizedBox(height: 28),

            // Title
            Text(
              isSuccess ? 'Order Placed!' : (isError ? 'Something went wrong' : 'Payment Failed'),
              style: SmartWearTypography.headings.copyWith(
                fontSize: 24,
                color: SmartWearColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              isSuccess
                  ? 'Your order has been confirmed and is now being processed. You\'ll receive updates on your order status.'
                  : (isError
                      ? 'We couldn\'t load the payment status. Please check your orders.'
                      : 'Don\'t worry, your order is saved. You can retry the payment.'),
              textAlign: TextAlign.center,
              style: SmartWearTypography.body.copyWith(
                fontSize: 15,
                color: SmartWearColors.textSecondary,
                height: 1.5,
              ),
            ),

            if (order != null) ...[
              const SizedBox(height: 24),
              // Order ID card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: SmartWearColors.backgroundWarm,
                  borderRadius: BorderRadius.circular(DesignConstants.radiusMedium),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      color: SmartWearColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Order #${order.id.substring(0, 8).toUpperCase()}',
                      style: SmartWearTypography.label.copyWith(
                        fontSize: 14,
                        color: SmartWearColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 36),

            // Primary action
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isSuccess
                    ? () => context.go(order != null ? '/orders/${order.id}' : '/')
                    : isError
                        ? () => context.go('/')
                        : () async {
                            final result = await ref
                                .read(orderControllerProvider.notifier)
                                .retryPayment(orderId);
                            ref.invalidate(orderDetailProvider(orderId));
                            if (!context.mounted) return;
                            if (result.paymentStatus == PaymentStatus.success) {
                              context.go('/orders/$orderId');
                            }
                          },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignConstants.buttonCornerRadius),
                  ),
                ),
                child: Text(
                  isSuccess ? 'View Order Details' : (isError ? 'Go Home' : 'Retry Payment'),
                  style: SmartWearTypography.label.copyWith(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Secondary action
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => context.go('/'),
                child: Text(
                  'Continue Shopping',
                  style: SmartWearTypography.body.copyWith(
                    fontSize: 15,
                    color: SmartWearColors.primary,
                    fontWeight: FontWeight.w600,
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
