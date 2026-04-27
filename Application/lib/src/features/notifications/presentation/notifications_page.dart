import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/widgets/async_state_view.dart';
import '../domain/app_notification.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notifications.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, stackTrace) => AsyncStateView(
          message: 'Notifications are unavailable right now.',
          icon: Icons.notifications_off_outlined,
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(notificationControllerProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const AsyncStateView(
              message: 'Order updates and offers will appear here.',
              icon: Icons.notifications_none,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(child: Icon(_iconFor(item.type))),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: item.isRead
                          ? FontWeight.w600
                          : FontWeight.w800,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(item.body),
                  ),
                  trailing: item.isRead
                      ? null
                      : Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                  onTap: () async {
                    await ref
                        .read(notificationControllerProvider.notifier)
                        .markRead(item.id);
                    if (!context.mounted) {
                      return;
                    }
                    if (item.referenceId != null) {
                      context.push('/orders/${item.referenceId}');
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _iconFor(AppNotificationType type) {
    return switch (type) {
      AppNotificationType.offer => Icons.local_offer_outlined,
      AppNotificationType.orderUpdate => Icons.local_shipping_outlined,
      AppNotificationType.payment => Icons.account_balance_wallet_outlined,
    };
  }
}
