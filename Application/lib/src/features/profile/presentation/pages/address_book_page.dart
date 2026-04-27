import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/widgets/async_state_view.dart';

class AddressBookPage extends ConsumerWidget {
  const AddressBookPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/address-form'),
        label: const Text('Add address'),
        icon: const Icon(Icons.add),
      ),
      body: profile.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, stackTrace) => AsyncStateView(
          message: 'Addresses are unavailable right now.',
          icon: Icons.location_off_outlined,
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(profileControllerProvider),
        ),
        data: (snapshot) {
          if (snapshot.addresses.isEmpty) {
            return const AsyncStateView(
              message: 'Add your first delivery address.',
              icon: Icons.add_location_alt_outlined,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
            itemCount: snapshot.addresses.length,
            itemBuilder: (context, index) {
              final address = snapshot.addresses[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              address.title,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (address.isDefault)
                            Chip(
                              label: const Text('Default'),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(address.recipient),
                      Text(
                        '${address.line1}, ${address.line2}, ${address.city}, ${address.state} ${address.pincode}',
                      ),
                      Text(address.phone),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: () =>
                                context.push('/address-form', extra: address),
                            child: const Text('Edit'),
                          ),
                          if (!address.isDefault)
                            TextButton(
                              onPressed: () => ref
                                  .read(profileControllerProvider.notifier)
                                  .setDefaultAddress(address.id),
                              child: const Text('Set default'),
                            ),
                          TextButton(
                            onPressed: () => ref
                                .read(profileControllerProvider.notifier)
                                .deleteAddress(address.id),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
