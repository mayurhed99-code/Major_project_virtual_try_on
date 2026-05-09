import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/smartwear_colors.dart';
import '../../../../core/theme/smartwear_typography.dart';
import '../../domain/catalog_state_models.dart';
import '../controllers/product_list_controller.dart';
import '../../widgets/feed_card.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _searchController = TextEditingController();
  bool _isGridView = true;
  ProductQuery _currentQuery = const ProductQuery();

  final List<String> _trending = [
    'Y2K',
    'Oversized',
    'Cargo',
    'Streetwear',
    'Sneakers',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onSearchSubmit(String value) async {
    final trimmed = value.trim();
    setState(() {
      _currentQuery = _currentQuery.copyWith(
        page: 1,
        search: trimmed.isEmpty ? null : trimmed,
        clearSearch: trimmed.isEmpty,
      );
    });

    if (trimmed.isNotEmpty) {
      await ref.read(catalogRepositoryProvider).saveSearchQuery(trimmed);
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return _FilterSheet(
          currentQuery: _currentQuery,
          onApply: (newQuery) {
            setState(() {
              _currentQuery = newQuery.copyWith(page: 1);
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final listingAsync = ref.watch(productListControllerProvider(_currentQuery));

    return Scaffold(
      backgroundColor: SmartWearColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'What are you looking for?',
                        style: SmartWearTypography.headings.copyWith(
                          fontSize: 22,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isGridView = !_isGridView;
                          });
                        },
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, anim) =>
                              RotationTransition(
                                turns: child.key == const ValueKey('grid')
                                    ? Tween<double>(
                                        begin: 0.5,
                                        end: 1,
                                      ).animate(anim)
                                    : Tween<double>(
                                        begin: 1,
                                        end: 0.5,
                                      ).animate(anim),
                                child: FadeTransition(
                                  opacity: anim,
                                  child: child,
                                ),
                              ),
                          child: Icon(
                            _isGridView ? Icons.view_list : Icons.grid_view,
                            key: ValueKey(_isGridView ? 'list' : 'grid'),
                            color: SmartWearColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: _onSearchSubmit,
                          style: SmartWearTypography.body,
                          decoration: InputDecoration(
                            hintText: 'Search products, brands, vibes...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: SmartWearColors.secondary,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchController.clear();
                                      _onSearchSubmit('');
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: SmartWearColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: IconButton(
                          onPressed: _showFilterSheet,
                          icon: const Icon(Icons.tune),
                          color: SmartWearColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        'Trending: ',
                        style: SmartWearTypography.body.copyWith(
                          color: SmartWearColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 24,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _trending.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () {
                                  _searchController.text = _trending[index];
                                  _onSearchSubmit(_trending[index]);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: SmartWearColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: SmartWearColors.divider,
                                      width: 0.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _trending[index],
                                    style: SmartWearTypography.body.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: listingAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: SmartWearColors.secondary,
                  ),
                ),
                error: (err, stack) => Center(child: Text('Error: $err')),
                data: (state) {
                  final products = state.products;

                  if (products.isEmpty) {
                    return _EmptyState(
                      onTrySuggestion: (suggestion) {
                        _searchController.text = suggestion;
                        _onSearchSubmit(suggestion);
                      },
                    );
                  }

                  if (!_isGridView) {
                    return ListView.separated(
                      padding: const EdgeInsets.all(16).copyWith(bottom: 100),
                      itemCount: products.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        return SizedBox(
                          height: 140,
                          child: FeedCard(product: products[index]),
                        );
                      },
                    );
                  }

                  return MasonryGridView.count(
                    padding: const EdgeInsets.all(16).copyWith(bottom: 100),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return FeedCard(product: products[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onTrySuggestion});

  final ValueChanged<String> onTrySuggestion;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.category_outlined,
            size: 80,
            color: SmartWearColors.divider,
          ),
          const SizedBox(height: 24),
          Text(
            'Nothing found. Try a vibe instead.',
            style: SmartWearTypography.headings.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('Try: Y2K'),
                onPressed: () => onTrySuggestion('Y2K'),
                backgroundColor: SmartWearColors.surface,
                side: BorderSide.none,
                labelStyle: SmartWearTypography.body,
              ),
              ActionChip(
                label: const Text('Try: Oversized'),
                onPressed: () => onTrySuggestion('Oversized'),
                backgroundColor: SmartWearColors.surface,
                side: BorderSide.none,
                labelStyle: SmartWearTypography.body,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.currentQuery, required this.onApply});

  final ProductQuery currentQuery;
  final ValueChanged<ProductQuery> onApply;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ProductQuery _query;
  late RangeValues _priceRange;

  @override
  void initState() {
    super.initState();
    _query = widget.currentQuery;
    _priceRange = RangeValues(
      _query.minPrice ?? 0,
      _query.maxPrice ?? 10000,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filters', style: SmartWearTypography.headings),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Price Range',
              style: SmartWearTypography.headings.copyWith(fontSize: 16),
            ),
            RangeSlider(
              values: _priceRange,
              min: 0,
              max: 10000,
              divisions: 100,
              labels: RangeLabels(
                'Rs. ${_priceRange.start.toInt()}',
                'Rs. ${_priceRange.end.toInt()}',
              ),
              onChanged: (values) {
                setState(() => _priceRange = values);
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  widget.onApply(
                    _query.copyWith(
                      minPrice: _priceRange.start,
                      maxPrice: _priceRange.end,
                    ),
                  );
                  Navigator.pop(context);
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
