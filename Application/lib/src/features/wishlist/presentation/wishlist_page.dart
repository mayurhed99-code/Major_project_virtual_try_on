import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/smartwear_colors.dart';
import '../../../core/theme/smartwear_typography.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../catalog/widgets/feed_card.dart';
import 'wishlist_controller.dart';

class WishlistPage extends ConsumerWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProductsProvider);

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      appBar: AppBar(
        title: Text(
          'AI Pick / Wishlist',
          style: SmartWearTypography.headings.copyWith(fontSize: 24),
        ),
      ),
      body: wishlist.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: SmartWearColors.secondary),
        ),
        error: (error, stackTrace) => const AsyncStateView(
          message: 'Wishlist is unavailable right now.',
          icon: Icons.favorite_border,
        ),
        data: (products) {
          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 80,
                    color: SmartWearColors.divider,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Nothing curated yet.',
                    style: SmartWearTypography.headings.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Discover Styles'),
                  ),
                ],
              ),
            );
          }

          return MasonryGridView.count(
            padding: const EdgeInsets.all(16).copyWith(bottom: 100),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            itemCount: products.length,
            itemBuilder: (context, index) => FeedCard(product: products[index]),
          );
        },
      ),
    );
  }
}
