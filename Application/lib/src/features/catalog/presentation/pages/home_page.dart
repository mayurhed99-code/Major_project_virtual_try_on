import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/design/design_constants.dart';
import '../../../../core/theme/smartwear_colors.dart';
import '../../../../core/theme/smartwear_typography.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/catalog_state_models.dart';
import '../../domain/product.dart';
import '../../widgets/feed_card.dart';
import '../../widgets/ai_pick_strip.dart';
import '../../widgets/story_bar.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeFeedAsync = ref.watch(homeControllerProvider);
    final authUser = ref.watch(authControllerProvider).valueOrNull;
    final firstName = (authUser?.name ?? 'Fashionista').split(' ').first;

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Top Bar ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $firstName ✨',
                            style: SmartWearTypography.body.copyWith(
                              fontSize: 14,
                              color: SmartWearColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'SmartWear',
                            style: SmartWearTypography.headings.copyWith(
                              fontSize: 26,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _IconCircle(
                      icon: Icons.notifications_none_rounded,
                      onTap: () => context.push('/notifications'),
                    ),
                    const SizedBox(width: 10),
                    _IconCircle(
                      icon: Icons.shopping_bag_outlined,
                      onTap: () => context.go('/cart'),
                    ),
                  ],
                ),
              ),
            ),

            // ── Search Bar ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: GestureDetector(
                  onTap: () => context.go('/search'),
                  child: Container(
                    height: DesignConstants.searchBarHeight,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: SmartWearColors.backgroundWarm,
                      borderRadius: BorderRadius.circular(DesignConstants.buttonCornerRadius),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          color: SmartWearColors.iconDefault,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Search for products...',
                          style: SmartWearTypography.body.copyWith(
                            color: SmartWearColors.textCaption,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Feed Content ──
            homeFeedAsync.when(
              loading: () => const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    color: SmartWearColors.primary,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
              error: (error, stack) => SliverFillRemaining(
                child: AsyncStateView(
                  message: 'Could not load feed',
                  subtitle: 'Please check your connection and try again',
                  icon: Icons.cloud_off_rounded,
                  actionLabel: 'Retry',
                  onAction: () => ref.invalidate(homeControllerProvider),
                ),
              ),
              data: (feed) => _buildFeedContent(context, feed, ref),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedContent(BuildContext context, HomeFeed feed, WidgetRef ref) {
    final products = _buildFeedProducts(feed);

    return SliverList(
      delegate: SliverChildListDelegate([
        const SizedBox(height: 20),

        // ── Category Chips ──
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

        // ── Promotional Banner ──
        if (feed.banners.isNotEmpty) ...[
          const SizedBox(height: 24),
          _BannerCarousel(banners: feed.banners),
        ],

        // ── Story Bar ──
        const SizedBox(height: 24),
        StoryBar(
          products: feed.trending.isNotEmpty ? feed.trending : products,
        ),

        // ── Trending Section ──
        if (feed.trending.isNotEmpty) ...[
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Trending Now 🔥',
            onViewAll: () => context.push('/listing?search=trending'),
          ),
          const SizedBox(height: 14),
          _HorizontalProductSlider(products: feed.trending),
        ],

        // ── Recommended Section ──
        if (feed.recommended.isNotEmpty) ...[
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Recommended',
            onViewAll: () => context.push('/listing'),
          ),
          const SizedBox(height: 14),
          _HorizontalProductSlider(products: feed.recommended),
        ],

        // ── All Products Grid ──
        if (products.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionHeader(title: 'Explore'),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.58,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return FeedCard(product: products[index]);
              },
            ),
          ),
        ] else
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: AsyncStateView(
              message: 'No products available yet',
              subtitle: 'Check back soon for new arrivals',
              icon: Icons.shopping_bag_outlined,
            ),
          ),

        // Bottom padding for nav bar
        const SizedBox(height: 100),
      ]),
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

// ── Icon Circle Button ──
class _IconCircle extends StatelessWidget {
  const _IconCircle({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: SmartWearColors.backgroundWarm,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: SmartWearColors.textPrimary),
      ),
    );
  }
}

// ── Banner Carousel ──
class _BannerCarousel extends StatefulWidget {
  const _BannerCarousel({required this.banners});

  final List<HomeBanner> banners;

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: DesignConstants.bannerHeight,
          child: PageView.builder(
            itemCount: widget.banners.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            controller: PageController(viewportFraction: 0.9),
            itemBuilder: (context, index) {
              final banner = widget.banners[index];
              return GestureDetector(
                onTap: () => context.push('/listing?category=${banner.category}'),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
                    boxShadow: DesignConstants.shadowsCard,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(DesignConstants.cardCornerRadius),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: banner.imageUrl,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.5),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 20,
                          left: 20,
                          right: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                banner.title,
                                style: SmartWearTypography.headings.copyWith(
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                banner.subtitle,
                                style: SmartWearTypography.body.copyWith(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Page Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.banners.length,
            (index) => AnimatedContainer(
              duration: DesignConstants.animationFast,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _currentIndex == index ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _currentIndex == index
                    ? SmartWearColors.primary
                    : SmartWearColors.divider,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Horizontal Product Slider ──
class _HorizontalProductSlider extends StatelessWidget {
  const _HorizontalProductSlider({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: products.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(right: index < products.length - 1 ? 14 : 0),
            child: SizedBox(
              width: 165,
              child: FeedCard(product: products[index], compact: true),
            ),
          );
        },
      ),
    );
  }
}
