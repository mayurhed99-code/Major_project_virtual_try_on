import '../../../core/services/backend_simulator_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/mock_api_client.dart';
import '../../../core/utils/fuzzy_search.dart';
import '../domain/catalog_repository.dart';
import '../domain/catalog_state_models.dart';
import '../domain/product.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({
    required MockApiClient apiClient,
    required LocalStorageService storage,
    required BackendSimulatorService backend,
  }) : _apiClient = apiClient,
       _storage = storage,
       _backend = backend;

  final MockApiClient _apiClient;
  final LocalStorageService _storage;
  final BackendSimulatorService _backend;

  List<Product>? _productCache;
  List<HomeBanner>? _bannerCache;
  List<CategorySummary>? _categoryCache;

  @override
  Future<HomeFeed> getHomeFeed() async {
    final products = await _loadProducts();
    final banners = await _loadBanners();
    final categories = await _loadCategories();
    final recentIds = _storage.getStringList(
      LocalStorageService.recentViewedKey,
    );
    final recentlyViewed = recentIds
        .map((id) => _findProduct(products, id))
        .whereType<Product>()
        .take(6)
        .toList();
    final affinityProducts = _recommendForUser(products, recentIds);

    return HomeFeed(
      banners: banners.take(2).toList(),
      categories: categories,
      trending: products.where((product) => product.trending).take(6).toList(),
      recommended: affinityProducts,
      recentlyViewed: recentlyViewed,
    );
  }

  @override
  Future<CatalogPage> getProducts(ProductQuery query) async {
    final products = await _loadProducts();
    await _storage.setJsonMap(
      LocalStorageService.listingQueryKey,
      query.toJson(),
    );

    var filtered = products.where((product) {
      final matchesCategory =
          query.category == null || product.category == query.category;
      final matchesSearch =
          query.search == null ||
          query.search!.trim().isEmpty ||
          fuzzyMatches(product.name, query.search!) ||
          fuzzyMatches(product.brand, query.search!) ||
          product.tags.any((tag) => fuzzyMatches(tag, query.search!));
      final matchesSize =
          query.sizes.isEmpty ||
          query.sizes.any((size) => product.sizes.contains(size));
      final matchesBrand =
          query.brands.isEmpty || query.brands.contains(product.brand);
      final matchesColor =
          query.colors.isEmpty ||
          query.colors.any((color) => product.colors.contains(color));
      final matchesRating =
          query.minRating == null || product.rating >= query.minRating!;
      final matchesMinPrice =
          query.minPrice == null || product.price >= query.minPrice!;
      final matchesMaxPrice =
          query.maxPrice == null || product.price <= query.maxPrice!;

      return matchesCategory &&
          matchesSearch &&
          matchesSize &&
          matchesBrand &&
          matchesColor &&
          matchesRating &&
          matchesMinPrice &&
          matchesMaxPrice;
    }).toList();

    filtered = _sortProducts(filtered, query.sort);

    final start = (query.page - 1) * query.pageSize;
    final end = (start + query.pageSize).clamp(0, filtered.length);
    final slice = start >= filtered.length
        ? <Product>[]
        : filtered.sublist(start, end);

    return CatalogPage(
      products: slice,
      hasMore: end < filtered.length,
      page: query.page,
    );
  }

  @override
  Future<Product> getProduct(String productId) async {
    final products = await _loadProducts();
    return products.firstWhere((product) => product.id == productId);
  }

  @override
  Future<List<Product>> getProductsByIds(List<String> ids) async {
    final products = await _loadProducts();
    return ids
        .map((id) => _findProduct(products, id))
        .whereType<Product>()
        .toList();
  }

  @override
  Future<CatalogFilterOptions> getFilterOptions({String? category}) async {
    final products = await _loadProducts();
    final relevant = category == null
        ? products
        : products.where((product) => product.category == category).toList();

    final brands = relevant.map((item) => item.brand).toSet().toList()..sort();
    final colors = relevant.expand((item) => item.colors).toSet().toList()
      ..sort();
    final sizes = relevant.expand((item) => item.sizes).toSet().toList()
      ..sort();

    return CatalogFilterOptions(brands: brands, colors: colors, sizes: sizes);
  }

  @override
  Future<List<SearchSuggestion>> getSearchSuggestions(String query) async {
    final products = await _loadProducts();
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      final recents = await getRecentSearches();
      final trending = await _backend.fetchTrendingQueries();
      return [
        ...trending.map(
          (item) => SearchSuggestion(label: item, source: 'Trending'),
        ),
        ...recents.map(
          (item) => SearchSuggestion(label: item, source: 'Recent'),
        ),
      ].take(8).toList();
    }
    final trendingQueries = await _backend.fetchTrendingQueries();
    final history = await getRecentSearches();

    final suggestions = <SearchSuggestion>[
      ...trendingQueries
          .where((item) => fuzzyMatches(item, normalized))
          .map(
            (item) => SearchSuggestion(
              label: item,
              source: 'Trending',
              highlight: normalized,
            ),
          ),
      ...history
          .where((item) => fuzzyMatches(item, normalized))
          .map(
            (item) => SearchSuggestion(
              label: item,
              source: 'Recent',
              highlight: normalized,
            ),
          ),
      ...products
          .where(
            (product) =>
                fuzzyMatches(product.name, normalized) ||
                fuzzyMatches(product.brand, normalized),
          )
          .expand(
            (product) => [
              SearchSuggestion(
                label: product.name,
                source: 'Product',
                highlight: normalized,
              ),
              SearchSuggestion(
                label: product.brand,
                source: 'Brand',
                highlight: normalized,
              ),
            ],
          ),
      ...products
          .expand((product) => product.tags)
          .where((tag) => fuzzyMatches(tag, normalized))
          .map(
            (tag) => SearchSuggestion(
              label: tag,
              source: 'Trend',
              highlight: normalized,
            ),
          ),
    ];

    final deduped = <String, SearchSuggestion>{};
    for (final suggestion in suggestions) {
      deduped.putIfAbsent(suggestion.label, () => suggestion);
    }
    final ordered = deduped.values.toList()
      ..sort(
        (a, b) => levenshteinDistance(
          a.label.toLowerCase(),
          normalized,
        ).compareTo(levenshteinDistance(b.label.toLowerCase(), normalized)),
      );

    return ordered.take(8).toList();
  }

  @override
  Future<List<String>> getRecentSearches() async {
    return _storage.getStringList(LocalStorageService.searchHistoryKey);
  }

  @override
  Future<void> saveSearchQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final items = _storage.getStringList(LocalStorageService.searchHistoryKey);
    items.remove(trimmed);
    items.insert(0, trimmed);
    await _storage.setStringList(
      LocalStorageService.searchHistoryKey,
      items.take(8).toList(),
    );
    await _backend.trackQuery(trimmed);
  }

  @override
  Future<void> recordView(String productId) async {
    final current = _storage.getStringList(LocalStorageService.recentViewedKey);
    current.remove(productId);
    current.insert(0, productId);
    await _storage.setStringList(
      LocalStorageService.recentViewedKey,
      current.take(12).toList(),
    );
    await recordProductInteraction(
      ProductInteractionRecord(
        type: ProductInteractionType.view,
        productId: productId,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  @override
  Future<void> recordProductInteraction(ProductInteractionRecord interaction) {
    return _backend.recordInteraction(interaction);
  }

  @override
  Future<RecommendationBundle> getRecommendationBundle(String productId) async {
    final products = await _loadProducts();
    final current = products.firstWhere((item) => item.id == productId);
    final recentIds = _storage.getStringList(
      LocalStorageService.recentViewedKey,
    );
    final interactions = await _backend.fetchInteractionLog();

    final becauseYouViewed = recentIds
        .where((id) => id != productId)
        .map((id) => _findProduct(products, id))
        .whereType<Product>()
        .take(6)
        .toList();

    final similarProducts =
        products
            .where(
              (item) =>
                  item.id != current.id &&
                  (item.category == current.category ||
                      item.tags.any(current.tags.contains)),
            )
            .toList()
          ..sort(
            (a, b) => _similarityScore(
              b,
              current,
            ).compareTo(_similarityScore(a, current)),
          );

    final frequentlyBoughtTogether = current.styleWith
        .followedBy(
          interactions
              .where(
                (entry) =>
                    entry.type == ProductInteractionType.cartAdd ||
                    entry.type == ProductInteractionType.wishlistAdd,
              )
              .map((entry) => entry.productId),
        )
        .toSet()
        .where((id) => id != current.id)
        .map((id) => _findProduct(products, id))
        .whereType<Product>()
        .take(6)
        .toList();

    return RecommendationBundle(
      becauseYouViewed: becauseYouViewed,
      similarProducts: similarProducts.take(6).toList(),
      frequentlyBoughtTogether: frequentlyBoughtTogether,
    );
  }

  Future<List<Product>> _loadProducts() async {
    if (_productCache != null) {
      return _productCache!;
    }
    final json = await _apiClient.get('/catalog');
    _productCache = (json['products'] as List<dynamic>)
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    return _productCache!;
  }

  Future<List<HomeBanner>> _loadBanners() async {
    if (_bannerCache != null) {
      return _bannerCache!;
    }
    final json = await _apiClient.get('/catalog');
    _bannerCache = (json['homeBanners'] as List<dynamic>)
        .map(
          (item) => HomeBanner.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
    return _bannerCache!;
  }

  Future<List<CategorySummary>> _loadCategories() async {
    if (_categoryCache != null) {
      return _categoryCache!;
    }
    final json = await _apiClient.get('/catalog');
    _categoryCache = (json['categories'] as List<dynamic>)
        .map(
          (item) =>
              CategorySummary.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
    return _categoryCache!;
  }

  List<Product> _sortProducts(List<Product> products, ProductSort sort) {
    final sorted = [...products];
    switch (sort) {
      case ProductSort.popularity:
        sorted.sort((a, b) {
          final scoreA =
              (a.rating * 100) + a.reviewCount + (a.trending ? 40 : 0);
          final scoreB =
              (b.rating * 100) + b.reviewCount + (b.trending ? 40 : 0);
          return scoreB.compareTo(scoreA);
        });
      case ProductSort.priceLowHigh:
        sorted.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.newest:
        sorted.sort((a, b) => b.id.compareTo(a.id));
    }
    return sorted;
  }

  List<Product> _recommendForUser(
    List<Product> products,
    List<String> recentIds,
  ) {
    if (recentIds.isEmpty) {
      return _sortProducts(products, ProductSort.popularity).take(6).toList();
    }

    final seenProducts = recentIds
        .map((id) => _findProduct(products, id))
        .whereType<Product>()
        .toList();
    final preferredCategories = seenProducts
        .map((product) => product.category)
        .toSet();
    final preferredTags = seenProducts
        .expand((product) => product.tags)
        .toSet();

    final scored = [...products]
      ..sort((a, b) {
        final scoreA = _recommendationScore(
          a,
          preferredCategories,
          preferredTags,
        );
        final scoreB = _recommendationScore(
          b,
          preferredCategories,
          preferredTags,
        );
        return scoreB.compareTo(scoreA);
      });

    return scored
        .where((item) => !recentIds.contains(item.id))
        .take(6)
        .toList();
  }

  int _recommendationScore(
    Product product,
    Set<String> categories,
    Set<String> tags,
  ) {
    var score = (product.rating * 10).round() + product.reviewCount;
    if (categories.contains(product.category)) {
      score += 120;
    }
    score += product.tags.where(tags.contains).length * 24;
    if (product.trending) {
      score += 40;
    }
    return score;
  }

  int _similarityScore(Product candidate, Product current) {
    var score = 0;
    if (candidate.category == current.category) {
      score += 50;
    }
    score += candidate.tags.where(current.tags.contains).length * 14;
    score += candidate.colors.where(current.colors.contains).length * 5;
    score += candidate.trending ? 6 : 0;
    return score;
  }

  Product? _findProduct(List<Product> products, String id) {
    for (final product in products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }
}
