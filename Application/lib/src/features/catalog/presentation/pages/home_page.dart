import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design/design_constants.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/catalog_state_models.dart';
import '../../domain/product.dart';
import '../widgets/product_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeFeed = ref.watch(homeControllerProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.read(homeControllerProvider.notifier).refresh(),
        child: homeFeed.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => AsyncStateView(
            message: 'We could not load your personalized feed right now.',
            icon: Icons.wifi_off_rounded,
            actionLabel: 'Try again',
            onAction: () => ref.invalidate(homeControllerProvider),
          ),
          data: (feed) => CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              // App Bar
              SliverAppBar(
                backgroundColor:
                    Theme.of(context).colorScheme.surface,
                foregroundColor:
                    Theme.of(context).colorScheme.onSurface,
                elevation: 0.5,
                floating: true,
                snap: true,
                title: Text(
                  'Moda',
                  style: Theme.of(context).appBarTheme.titleTextStyle,
                ),
                actions: [
                  IconButton(
                    onPressed: () => context.push('/notifications'),
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                ],
              ),
              // Main content
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignConstants.spacing16,
                ),
                sliver: SliverList.list(
                  children: [
                    const SizedBox(height: DesignConstants.spacing12),
                    // Search Bar
                    _SearchBar(onTap: () => context.go('/search')),
                    const SizedBox(height: DesignConstants.spacing20),
                    // Hero Banner Carousel
                    _HeroBannerCarousel(banners: feed.banners),
                    const SizedBox(height: DesignConstants.spacing28),
                    // Category Chips
                    _CategoryChips(categories: feed.categories),
                    const SizedBox(height: DesignConstants.spacing28),
                    // Trending Section
                    SectionHeader(
                      title: 'Trending Now',
                      subtitle: 'Hot picks trending this season',
                      onTap: () => context.push('/listing'),
                    ),
                    const SizedBox(height: DesignConstants.spacing16),
                    _HorizontalProductRail(products: feed.trending),
                    const SizedBox(height: DesignConstants.spacing28),
                    // Recommended Section
                    const SectionHeader(
                      title: 'Recommended For You',
                      subtitle: 'Picked just for your style',
                    ),
                    const SizedBox(height: DesignConstants.spacing16),
                    _ProductGrid(products: feed.recommended),
                    const SizedBox(height: DesignConstants.spacing28),
                    // Recently Viewed
                    if (feed.recentlyViewed.isNotEmpty) ...[
                      const SectionHeader(
                        title: 'Recently Viewed',
                        subtitle: 'Continue your shopping',
                      ),
                      const SizedBox(height: DesignConstants.spacing16),
                      _HorizontalProductRail(products: feed.recentlyViewed),
                      const SizedBox(height: DesignConstants.spacing20),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignConstants.spacing16,
          vertical: DesignConstants.spacing14,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius:
              BorderRadius.circular(DesignConstants.radiusPill),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
          boxShadow: DesignConstants.shadowsSmall,
        ),
        child: Row(
          children: [
            Icon(
              Icons.search_rounded,
              color: theme.colorScheme.onSurfaceVariant,
              size: 22,
            ),
            const SizedBox(width: DesignConstants.spacing12),
            Expanded(
              child: Text(
                'Search for brands, styles & more...',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.mic_rounded,
                color: theme.colorScheme.primary,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBannerCarousel extends StatefulWidget {
  const _HeroBannerCarousel({required this.banners});

  final List<HomeBanner> banners;

  @override
  State<_HeroBannerCarousel> createState() => _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends State<_HeroBannerCarousel> {
  late PageController _controller;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _controller.addListener(() {
      final page = _controller.page?.round() ?? 0;
      if (page != _currentPage) {
        setState(() {
          _currentPage = page;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.banners.length,
            itemBuilder: (context, index) {
              final banner = widget.banners[index];
              return AnimatedContainer(
                duration: DesignConstants.animationNormal,
                curve: Curves.easeInOut,
                margin: EdgeInsets.symmetric(
                  horizontal: DesignConstants.spacing4,
                  vertical: _currentPage == index ? 0 : DesignConstants.spacing8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    DesignConstants.radiusLarge,
                  ),
                  boxShadow: _currentPage == index 
                      ? DesignConstants.shadowsMedium 
                      : DesignConstants.shadowsSmall,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: banner.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.primaryContainer,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Enhanced gradient overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.2),
                            Colors.black.withValues(alpha: 0.6),
                          ],
                          stops: const [0.4, 0.7, 1.0],
                        ),
                      ),
                    ),
                    // Banner Content
                    Positioned(
                      bottom: 24,
                      left: 24,
                      right: 24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(
                                DesignConstants.radiusPill,
                              ),
                            ),
                            child: Text(
                              banner.category.toUpperCase(),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 10,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            banner.title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            banner.subtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                DesignConstants.radiusPill,
                              ),
                            ),
                            child: Text(
                              banner.cta,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: DesignConstants.spacing16),
        // Enhanced dot indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.banners.length,
            (i) => AnimatedContainer(
              duration: DesignConstants.animationFast,
              margin: const EdgeInsets.symmetric(
                horizontal: DesignConstants.spacing4,
              ),
              width: i == _currentPage ? 32 : 8,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: i == _currentPage
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.categories});

  final List<CategorySummary> categories;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: DesignConstants.spacing4,
        ),
        itemBuilder: (context, index) {
          final category = categories[index];
          return GestureDetector(
            onTap: () => context.push(
              '/listing?category=${Uri.encodeComponent(category.id)}',
            ),
            child: Column(
              children: [
                Container(
                  width: 75,
                  height: 75,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(
                      DesignConstants.radiusLarge,
                    ),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.3),
                      width: 1,
                    ),
                    boxShadow: DesignConstants.shadowsSmall,
                  ),
                  child: Icon(
                    _getIconForCategory(category.label),
                    color: Theme.of(context).colorScheme.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: DesignConstants.spacing8),
                SizedBox(
                  width: 75,
                  child: Text(
                    category.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        separatorBuilder: (context, index) =>
            const SizedBox(width: DesignConstants.spacing16),
        itemCount: categories.length,
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    return switch (category.toLowerCase()) {
      'men' => Icons.male_rounded,
      'women' => Icons.female_rounded,
      'accessories' => Icons.diamond_rounded,
      'shoes' => Icons.directions_walk_rounded,
      'workwear' => Icons.work_rounded,
      'active' => Icons.fitness_center_rounded,
      _ => Icons.shopping_bag_rounded,
    };
  }
}

class _HorizontalProductRail extends StatelessWidget {
  const _HorizontalProductRail({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: DesignConstants.productCardHeight + 20,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          return SizedBox(
            width: 150,
            child: ProductCard(product: products[index]),
          );
        },
        separatorBuilder: (context, index) =>
            const SizedBox(width: DesignConstants.spacing12),
        itemCount: products.length.clamp(0, 8),
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: DesignConstants.productGridColumns,
        crossAxisSpacing: DesignConstants.gridSpacing,
        mainAxisSpacing: DesignConstants.gridSpacing,
        childAspectRatio: 0.52,
      ),
      itemBuilder: (context, index) =>
          ProductCard(product: products[index]),
      itemCount: products.length.clamp(0, 4),
    );
  }
}
