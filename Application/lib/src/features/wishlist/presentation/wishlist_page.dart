import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_skeleton.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../catalog/presentation/widgets/product_card.dart';
import 'wishlist_controller.dart';

class WishlistPage extends ConsumerWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProductsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: wishlist.when(
        loading: () => GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.58,
          ),
          itemBuilder: (context, index) => const ProductCardSkeleton(),
          itemCount: 4,
        ),
        error: (error, stackTrace) => const AsyncStateView(
          message: 'Wishlist is unavailable right now.',
          icon: Icons.favorite_border,
        ),
        data: (products) {
          if (products.isEmpty) {
            return AsyncStateView(
              message:
                  'Save products to compare later or buy when the timing is right.',
              icon: Icons.favorite_border,
              actionLabel: 'Browse products',
              onAction: () => context.go('/'),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final count = constraints.maxWidth > 780 ? 3 : 2;
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: count,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.58,
                ),
                itemBuilder: (context, index) =>
                    ProductCard(product: products[index]),
                itemCount: products.length,
              );
            },
          );
        },
      ),
    );
  }
}
