import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../domain/catalog_state_models.dart';
import '../controllers/product_list_controller.dart';
import '../widgets/product_card.dart';

class ProductListingPage extends ConsumerStatefulWidget {
  const ProductListingPage({
    super.key,
    this.initialCategory,
    this.initialSearch,
  });

  final String? initialCategory;
  final String? initialSearch;

  @override
  ConsumerState<ProductListingPage> createState() => _ProductListingPageState();
}

class _ProductListingPageState extends ConsumerState<ProductListingPage> {
  late final ProductQuery _initialQuery = ProductQuery(
    category: widget.initialCategory,
    search: widget.initialSearch,
  );
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >
        _scrollController.position.maxScrollExtent - 500) {
      ref
          .read(productListControllerProvider(_initialQuery).notifier)
          .loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listing = ref.watch(productListControllerProvider(_initialQuery));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialCategory ?? widget.initialSearch ?? 'All styles',
        ),
      ),
      body: listing.when(
        loading: () => const _ListingSkeleton(),
        error: (error, stackTrace) => AsyncStateView(
          message: 'We could not load products right now.',
          icon: Icons.error_outline,
          actionLabel: 'Retry',
          onAction: () =>
              ref.invalidate(productListControllerProvider(_initialQuery)),
        ),
        data: (state) {
          if (state.products.isEmpty) {
            return AsyncStateView(
              message: 'No results matched the current filters.',
              icon: Icons.inventory_2_outlined,
              actionLabel: 'Clear all',
              onAction: () => ref
                  .read(productListControllerProvider(_initialQuery).notifier)
                  .applyQuery(state.query.copyWith(clearFilters: true)),
            );
          }

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _FilterBarDelegate(
                  child: _ListingToolbar(
                    state: state,
                    onSortPressed: () => _showSortSheet(context, state.query),
                    onFilterPressed: () => _showFilterSheet(context, state),
                    onClearAll: state.query.activeFilterCount == 0
                        ? null
                        : () => ref
                              .read(
                                productListControllerProvider(
                                  _initialQuery,
                                ).notifier,
                              )
                              .applyQuery(
                                state.query.copyWith(clearFilters: true),
                              ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: _ActiveFiltersWrap(
                    query: state.query,
                    onRemoveBrand: (brand) => _applyQuery(
                      state.query.copyWith(
                        brands: [...state.query.brands]..remove(brand),
                      ),
                    ),
                    onRemoveColor: (color) => _applyQuery(
                      state.query.copyWith(
                        colors: [...state.query.colors]..remove(color),
                      ),
                    ),
                    onRemoveSize: (size) => _applyQuery(
                      state.query.copyWith(
                        sizes: [...state.query.sizes]..remove(size),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.crossAxisExtent;
                    final crossAxisCount = width > 900
                        ? 4
                        : width > 600
                        ? 3
                        : 2;

                    return SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.58,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index >= state.products.length) {
                            return const ProductCardSkeleton();
                          }
                          return ProductCard(
                            product: state.products[index],
                            searchQuery: state.query.search,
                          );
                        },
                        childCount:
                            state.products.length +
                            (state.isLoadingMore ? crossAxisCount : 0),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _applyQuery(ProductQuery query) async {
    await ref
        .read(productListControllerProvider(_initialQuery).notifier)
        .applyQuery(query);
  }

  Future<void> _showSortSheet(BuildContext context, ProductQuery query) async {
    final selected = await showModalBottomSheet<ProductSort>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: ProductSort.values
              .map(
                (sort) => ListTile(
                  leading: Icon(_sortIcon(sort)),
                  title: Text(_sortLabel(sort)),
                  selected: sort == query.sort,
                  onTap: () => Navigator.of(context).pop(sort),
                ),
              )
              .toList(),
        ),
      ),
    );

    if (selected != null && context.mounted) {
      await _applyQuery(query.copyWith(sort: selected));
    }
  }

  Future<void> _showFilterSheet(
    BuildContext context,
    ProductListState state,
  ) async {
    final result = await showModalBottomSheet<ProductQuery>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _FilterSheet(state: state),
    );

    if (result != null && context.mounted) {
      await _applyQuery(result);
    }
  }

  IconData _sortIcon(ProductSort sort) {
    return switch (sort) {
      ProductSort.popularity => Icons.local_fire_department_outlined,
      ProductSort.priceLowHigh => Icons.arrow_downward_rounded,
      ProductSort.newest => Icons.auto_awesome_outlined,
    };
  }

  String _sortLabel(ProductSort sort) {
    return switch (sort) {
      ProductSort.popularity => 'Popularity',
      ProductSort.priceLowHigh => 'Price: low to high',
      ProductSort.newest => 'Newest',
    };
  }
}

class _ListingToolbar extends StatelessWidget {
  const _ListingToolbar({
    required this.state,
    required this.onSortPressed,
    required this.onFilterPressed,
    this.onClearAll,
  });

  final ProductListState state;
  final VoidCallback onSortPressed;
  final VoidCallback onFilterPressed;
  final VoidCallback? onClearAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);
    final hasPriceRange =
        state.query.minPrice != null || state.query.maxPrice != null;
    final priceLabel = hasPriceRange
        ? '${state.query.minPrice == null ? 'Any' : formatter.format(state.query.minPrice)} - ${state.query.maxPrice == null ? 'Any' : formatter.format(state.query.maxPrice)}'
        : 'Filters';

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Row(
          children: [
            // Filter Button
            Expanded(
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: state.query.activeFilterCount > 0
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: state.query.activeFilterCount > 0 ? 1.5 : 1,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  color: state.query.activeFilterCount > 0
                      ? theme.colorScheme.primary.withValues(alpha: 0.1)
                      : Colors.transparent,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onFilterPressed,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 18,
                            color: state.query.activeFilterCount > 0
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.query.activeFilterCount == 0
                                  ? priceLabel
                                  : 'Filters (${state.query.activeFilterCount})',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: state.query.activeFilterCount > 0
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            
            // Sort Button
            Expanded(
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onSortPressed,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.swap_vert,
                            size: 18,
                            color: theme.colorScheme.onSurface,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _sortLabel(state.query.sort),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // Clear All Button
            if (onClearAll != null) ...[
              const SizedBox(width: 8),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onClearAll,
                    child: Icon(
                      Icons.clear_all_rounded,
                      size: 18,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _sortLabel(ProductSort sort) {
    return switch (sort) {
      ProductSort.popularity => 'Popularity',
      ProductSort.priceLowHigh => 'Low to high',
      ProductSort.newest => 'Newest',
    };
  }
}

class _ActiveFiltersWrap extends StatelessWidget {
  const _ActiveFiltersWrap({
    required this.query,
    required this.onRemoveBrand,
    required this.onRemoveColor,
    required this.onRemoveSize,
  });

  final ProductQuery query;
  final ValueChanged<String> onRemoveBrand;
  final ValueChanged<String> onRemoveColor;
  final ValueChanged<String> onRemoveSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chips = <Widget>[
      ...query.brands.map(
        (brand) => _FilterChip(
          label: brand,
          onDeleted: () => onRemoveBrand(brand),
        ),
      ),
      ...query.colors.map(
        (color) => _FilterChip(
          label: color,
          onDeleted: () => onRemoveColor(color),
        ),
      ),
      ...query.sizes.map(
        (size) => _FilterChip(
          label: size,
          onDeleted: () => onRemoveSize(size),
        ),
      ),
      if (query.minRating != null)
        _FilterChip(
          label: '${query.minRating!.toStringAsFixed(1)}+ rated',
          onDeleted: null,
        ),
    ];

    if (chips.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.onDeleted,
  });

  final String label;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
                fontSize: 12,
              ),
            ),
            if (onDeleted != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onDeleted,
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterBarDelegate extends SliverPersistentHeaderDelegate {
  const _FilterBarDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => 76;

  @override
  double get maxExtent => 76;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _FilterBarDelegate oldDelegate) {
    return oldDelegate.child != child;
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.state});

  final ProductListState state;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  static const _priceOptions = <String, ({double? min, double? max})>{
    'Any price': (min: null, max: null),
    'Under Rs. 2,000': (min: null, max: 2000),
    'Rs. 2,000 - Rs. 3,000': (min: 2000, max: 3000),
    'Above Rs. 3,000': (min: 3000, max: null),
  };

  late List<String> selectedBrands = [...widget.state.query.brands];
  late List<String> selectedColors = [...widget.state.query.colors];
  late List<String> selectedSizes = [...widget.state.query.sizes];
  late double? selectedRating = widget.state.query.minRating;
  late String selectedPriceLabel = _initialPriceLabel();

  String _initialPriceLabel() {
    for (final entry in _priceOptions.entries) {
      if (entry.value.min == widget.state.query.minPrice &&
          entry.value.max == widget.state.query.maxPrice) {
        return entry.key;
      }
    }
    return 'Any price';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filters', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 18),
              _MultiChoiceSection(
                title: 'Brand',
                options: widget.state.filterOptions.brands,
                selected: selectedBrands,
                onToggle: (value) =>
                    setState(() => _toggleValue(selectedBrands, value)),
              ),
              _MultiChoiceSection(
                title: 'Color',
                options: widget.state.filterOptions.colors,
                selected: selectedColors,
                onToggle: (value) =>
                    setState(() => _toggleValue(selectedColors, value)),
              ),
              _MultiChoiceSection(
                title: 'Size',
                options: widget.state.filterOptions.sizes,
                selected: selectedSizes,
                onToggle: (value) =>
                    setState(() => _toggleValue(selectedSizes, value)),
              ),
              _SingleChoiceSection(
                title: 'Rating',
                options: const ['4.0+', '4.5+'],
                selected: selectedRating == null
                    ? null
                    : '${selectedRating!.toStringAsFixed(1)}+',
                onSelected: (value) => setState(
                  () => selectedRating = value == null
                      ? null
                      : double.parse(value.replaceAll('+', '')),
                ),
              ),
              _SingleChoiceSection(
                title: 'Price',
                options: _priceOptions.keys.toList(),
                selected: selectedPriceLabel,
                onSelected: (value) =>
                    setState(() => selectedPriceLabel = value ?? 'Any price'),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(widget.state.query.copyWith(clearFilters: true)),
                      child: const Text('Clear all'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final price = _priceOptions[selectedPriceLabel]!;
                        Navigator.of(context).pop(
                          widget.state.query.copyWith(
                            brands: selectedBrands,
                            colors: selectedColors,
                            sizes: selectedSizes,
                            minRating: selectedRating,
                            minPrice: price.min,
                            maxPrice: price.max,
                          ),
                        );
                      },
                      child: const Text('Apply filters'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleValue(List<String> selected, String value) {
    if (selected.contains(value)) {
      selected.remove(value);
    } else {
      selected.add(value);
    }
  }
}

class _MultiChoiceSection extends StatelessWidget {
  const _MultiChoiceSection({
    required this.title,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final String title;
  final List<String> options;
  final List<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map(
                  (option) => FilterChip(
                    label: Text(option),
                    selected: selected.contains(option),
                    onSelected: (_) => onToggle(option),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SingleChoiceSection extends StatelessWidget {
  const _SingleChoiceSection({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map(
                  (option) => ChoiceChip(
                    label: Text(option),
                    selected: selected == option,
                    onSelected: (_) =>
                        onSelected(selected == option ? null : option),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _ListingSkeleton extends StatelessWidget {
  const _ListingSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.58,
      ),
      itemBuilder: (context, index) => const ProductCardSkeleton(),
      itemCount: 6,
    );
  }
}
