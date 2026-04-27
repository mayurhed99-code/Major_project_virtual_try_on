import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../domain/order_models.dart';
import 'order_controller.dart';

class PaymentStatusPage extends ConsumerWidget {
  const PaymentStatusPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Status')),
      body: orderAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, stackTrace) =>
            const Center(child: Text('Unable to load payment status')),
        data: (order) {
          final isSuccess = order.paymentStatus == PaymentStatus.success;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSuccess ? Icons.check_circle : Icons.error_outline,
                    size: 64,
                    color: isSuccess
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isSuccess ? 'Payment successful' : 'Payment failed',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isSuccess
                        ? 'Your order is confirmed and now processing.'
                        : 'Your order is saved. Retry payment to continue.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: isSuccess
                        ? () => context.go('/orders/$orderId')
                        : () async {
                            final result = await ref
                                .read(orderControllerProvider.notifier)
                                .retryPayment(orderId);
                            ref.invalidate(orderDetailProvider(orderId));
                            if (!context.mounted) {
                              return;
                            }
                            if (result.paymentStatus == PaymentStatus.success) {
                              context.go('/orders/$orderId');
                            }
                          },
                    child: Text(isSuccess ? 'View order' : 'Retry payment'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
