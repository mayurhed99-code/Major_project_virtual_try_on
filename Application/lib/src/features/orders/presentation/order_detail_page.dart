import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/di/providers.dart';
import '../../../core/widgets/async_state_view.dart';
import '../domain/order_models.dart';
import 'order_controller.dart';

class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));
    final formatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: Text('Order $orderId')),
      body: orderAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, stackTrace) => const AsyncStateView(
          message: 'Order details are unavailable right now.',
          icon: Icons.receipt_long_outlined,
        ),
        data: (order) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.status.label,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Payment: ${order.paymentStatus.name.toUpperCase()}'),
                    Text('Method: ${order.paymentMethod.label}'),
                    if (order.transactionId != null)
                      Text('Transaction: ${order.transactionId}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Timeline',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...order.timeline.map(
                      (step) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Icon(
                              step.isCompleted
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                            ),
                            const SizedBox(width: 10),
                            Text(step.title),
                          ],
                        ),
                      ),
                    ),
                    if (order.status != OrderStatus.delivered &&
                        order.paymentStatus == PaymentStatus.success)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () async {
                            await ref
                                .read(orderControllerProvider.notifier)
                                .advanceOrder(order.id);
                            ref.invalidate(orderDetailProvider(order.id));
                          },
                          child: const Text('Simulate next update'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...order.items.map(
              (item) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: item.imageUrl.isEmpty
                            ? Container(
                                width: 82,
                                height: 96,
                                color: Colors.black12,
                              )
                            : CachedNetworkImage(
                                imageUrl: item.imageUrl,
                                width: 82,
                                height: 96,
                                fit: BoxFit.cover,
                              ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.brand),
                            const SizedBox(height: 4),
                            Text(
                              item.name,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text('Size ${item.size} • Qty ${item.quantity}'),
                          ],
                        ),
                      ),
                      Text(formatter.format(item.lineTotal)),
                    ],
                  ),
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _OrderRow('Subtotal', formatter.format(order.subtotal)),
                    const SizedBox(height: 10),
                    _OrderRow(
                      'Discount',
                      '- ${formatter.format(order.discount)}',
                    ),
                    const SizedBox(height: 10),
                    _OrderRow('Delivery', formatter.format(order.deliveryFee)),
                    const Divider(height: 28),
                    _OrderRow(
                      'Total',
                      formatter.format(order.total),
                      bold: true,
                    ),
                  ],
                ),
              ),
            ),
            if (order.paymentStatus == PaymentStatus.failed) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.push('/payment-status/${order.id}'),
                child: const Text('Retry payment'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)
        : Theme.of(context).textTheme.bodyMedium;

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}
