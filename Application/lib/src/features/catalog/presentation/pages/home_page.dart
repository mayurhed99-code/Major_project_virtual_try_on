import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/smartwear_colors.dart';
import '../../../../core/theme/smartwear_typography.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../domain/catalog_state_models.dart';
import '../../domain/product.dart';
import '../../widgets/ai_pick_strip.dart';
import '../../widgets/feed_card.dart';
import '../../widgets/story_bar.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeFeedAsync = ref.watch(homeControllerProvider);

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: SmartWearColors.background,
              title: Text(
                'SmartWear',
                style: SmartWearTypography.headings.copyWith(
                  fontSize: 24,
                  letterSpacing: -0.5,
                ),
              ),
              centerTitle: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_none),
                  color: SmartWearColors.textPrimary,
                  onPressed: () => context.push('/notifications'),
                ),
              ],
            ),
            homeFeedAsync.when(
              loading: () => const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    color: SmartWearColors.secondary,
                  ),
                ),
              ),
              error: (error, stack) => SliverFillRemaining(
                child: AsyncStateView(
                  message: 'Could not load feed',
                  icon: Icons.error_outline,
                  actionLabel: 'Retry',
                  onAction: () => ref.invalidate(homeControllerProvider),
                ),
              ),
              data: (feed) {
                final products = _buildFeedProducts(feed);

                return SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 8),
                    AiPickStrip(
                      onCategorySelected: (category) {
                        final route = category == 'All'
                            ? Uri(path: '/listing')
                            : Uri(
                                path: '/listing',
                                queryParameters: {'search': category},
                              );
                        context.push(route.toString());
                      },
                    ),
                    const SizedBox(height: 24),
                    StoryBar(
                      products: feed.trending.isNotEmpty
                          ? feed.trending
                          : products,
                    ),
                    const SizedBox(height: 24),
                    if (products.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 40,
                        ),
                        child: AsyncStateView(
                          message: 'No products available yet.',
                          icon: Icons.inventory_2_outlined,
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: MasonryGridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            return FeedCard(product: products[index]);
                          },
                        ),
                      ),
                    const SizedBox(height: 100),
                  ]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  List<Product> _buildFeedProducts(HomeFeed feed) {
    final ordered = <Product>[
      ...feed.recommended,
      ...feed.trending,
      ...feed.recentlyViewed,
    ];
    final deduped = <String, Product>{};
    for (final product in ordered) {
      deduped[product.id] = product;
    }
    return deduped.values.toList();
  }
}
