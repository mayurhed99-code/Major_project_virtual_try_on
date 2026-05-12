import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
        title: Text('My Wishlist', style: SmartWearTypography.headings.copyWith(fontSize: 22)),
      ),
      body: wishlist.when(
        loading: () => const Center(child: CircularProgressIndicator(color: SmartWearColors.primary, strokeWidth: 2.5)),
        error: (e, s) => const AsyncStateView(message: 'Wishlist unavailable', icon: Icons.favorite_border_rounded),
        data: (products) {
          if (products.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 80, height: 80, decoration: const BoxDecoration(color: SmartWearColors.badgeBg, shape: BoxShape.circle),
                child: const Icon(Icons.favorite_border_rounded, size: 36, color: SmartWearColors.primary)),
              const SizedBox(height: 24),
              Text('Your wishlist is empty', style: SmartWearTypography.headings.copyWith(fontSize: 18)),
              const SizedBox(height: 8),
              Text('Save items you love here', style: SmartWearTypography.body.copyWith(color: SmartWearColors.textSecondary)),
              const SizedBox(height: 24),
              FilledButton(onPressed: () => context.go('/'), child: const Text('Discover Styles')),
            ]));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(20).copyWith(bottom: 100),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 0.58),
            itemCount: products.length,
            itemBuilder: (c, i) => FeedCard(product: products[i]),
          );
        },
      ),
    );
  }
}
