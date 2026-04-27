import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/di/providers.dart';
import '../../../core/widgets/async_state_view.dart';
import '../domain/order_models.dart';

class OrderHistoryPage extends ConsumerWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderControllerProvider);
    final formatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: orders.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, stackTrace) => AsyncStateView(
          message: 'Orders could not be loaded.',
          icon: Icons.receipt_long_outlined,
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(orderControllerProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const AsyncStateView(
              message: 'You have not placed any orders yet.',
              icon: Icons.shopping_bag_outlined,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final order = items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  title: Text('Order ${order.id}'),
                  subtitle: Text(
                    '${order.status.label} - ${order.createdAt.split('T').first}',
                  ),
                  trailing: Text(formatter.format(order.total)),
                  onTap: () => context.push('/orders/${order.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
