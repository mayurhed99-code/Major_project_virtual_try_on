import 'product.dart';

enum ProductSort { popularity, priceLowHigh, newest }

enum ProductInteractionType { view, click, cartAdd, wishlistAdd, searchSelect, tryOn }

class ProductQuery {
  const ProductQuery({
    this.page = 1,
    this.pageSize = 6,
    this.category,
    this.search,
    this.sizes = const <String>[],
    this.brands = const <String>[],
    this.colors = const <String>[],
    this.minRating,
    this.minPrice,
    this.maxPrice,
    this.sort = ProductSort.popularity,
  });

  final int page;
  final int pageSize;
  final String? category;
  final String? search;
  final List<String> sizes;
  final List<String> brands;
  final List<String> colors;
  final double? minRating;
  final double? minPrice;
  final double? maxPrice;
  final ProductSort sort;

  int get activeFilterCount {
    var count = 0;
    count += sizes.length;
    count += brands.length;
    count += colors.length;
    if (minRating != null) {
      count++;
    }
    if (minPrice != null || maxPrice != null) {
      count++;
    }
    return count;
  }

  ProductQuery copyWith({
    int? page,
    int? pageSize,
    String? category,
    String? search,
    List<String>? sizes,
    List<String>? brands,
    List<String>? colors,
    double? minRating,
    double? minPrice,
    double? maxPrice,
    ProductSort? sort,
    bool clearSearch = false,
    bool clearFilters = false,
  }) {
    return ProductQuery(
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      category: category ?? this.category,
      search: clearSearch ? null : search ?? this.search,
      sizes: clearFilters ? <String>[] : sizes ?? this.sizes,
      brands: clearFilters ? <String>[] : brands ?? this.brands,
      colors: clearFilters ? <String>[] : colors ?? this.colors,
      minRating: clearFilters ? null : minRating ?? this.minRating,
      minPrice: clearFilters ? null : minPrice ?? this.minPrice,
      maxPrice: clearFilters ? null : maxPrice ?? this.maxPrice,
      sort: sort ?? this.sort,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'pageSize': pageSize,
      'category': category,
      'search': search,
      'sizes': sizes,
      'brands': brands,
      'colors': colors,
      'minRating': minRating,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'sort': sort.name,
    };
  }

  factory ProductQuery.fromJson(Map<String, dynamic> json) {
    return ProductQuery(
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 6,
      category: json['category'] as String?,
      search: json['search'] as String?,
      sizes: List<String>.from(json['sizes'] as List<dynamic>? ?? const []),
      brands: List<String>.from(json['brands'] as List<dynamic>? ?? const []),
      colors: List<String>.from(json['colors'] as List<dynamic>? ?? const []),
      minRating: (json['minRating'] as num?)?.toDouble(),
      minPrice: (json['minPrice'] as num?)?.toDouble(),
      maxPrice: (json['maxPrice'] as num?)?.toDouble(),
      sort: ProductSort.values.byName(
        json['sort'] as String? ?? ProductSort.popularity.name,
      ),
    );
  }
}

class CatalogPage {
  const CatalogPage({
    required this.products,
    required this.hasMore,
    required this.page,
  });

  final List<Product> products;
  final bool hasMore;
  final int page;
}

class HomeBanner {
  const HomeBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.cta,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String cta;
  final String imageUrl;

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    return HomeBanner(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      category: json['category'] as String,
      cta: json['cta'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }
}

class CategorySummary {
  const CategorySummary({required this.id, required this.label});

  final String id;
  final String label;

  factory CategorySummary.fromJson(Map<String, dynamic> json) {
    return CategorySummary(
      id: json['id'] as String,
      label: json['label'] as String,
    );
  }
}

class HomeFeed {
  const HomeFeed({
    required this.banners,
    required this.categories,
    required this.trending,
    required this.recommended,
    required this.recentlyViewed,
  });

  final List<HomeBanner> banners;
  final List<CategorySummary> categories;
  final List<Product> trending;
  final List<Product> recommended;
  final List<Product> recentlyViewed;
}

class CatalogFilterOptions {
  const CatalogFilterOptions({
    required this.brands,
    required this.colors,
    required this.sizes,
  });

  final List<String> brands;
  final List<String> colors;
  final List<String> sizes;
}

class ProductListState {
  const ProductListState({
    required this.query,
    required this.products,
    required this.hasMore,
    required this.filterOptions,
    this.isLoadingMore = false,
  });

  final ProductQuery query;
  final List<Product> products;
  final bool hasMore;
  final CatalogFilterOptions filterOptions;
  final bool isLoadingMore;

  ProductListState copyWith({
    ProductQuery? query,
    List<Product>? products,
    bool? hasMore,
    CatalogFilterOptions? filterOptions,
    bool? isLoadingMore,
  }) {
    return ProductListState(
      query: query ?? this.query,
      products: products ?? this.products,
      hasMore: hasMore ?? this.hasMore,
      filterOptions: filterOptions ?? this.filterOptions,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class SearchState {
  const SearchState({
    this.query = '',
    this.isLoading = false,
    this.suggestions = const <SearchSuggestion>[],
    this.recentSearches = const <String>[],
  });

  final String query;
  final bool isLoading;
  final List<SearchSuggestion> suggestions;
  final List<String> recentSearches;

  SearchState copyWith({
    String? query,
    bool? isLoading,
    List<SearchSuggestion>? suggestions,
    List<String>? recentSearches,
  }) {
    return SearchState(
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      suggestions: suggestions ?? this.suggestions,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }
}

class SearchSuggestion {
  const SearchSuggestion({
    required this.label,
    required this.source,
    this.highlight,
  });

  final String label;
  final String source;
  final String? highlight;
}

class RecommendationBundle {
  const RecommendationBundle({
    required this.becauseYouViewed,
    required this.similarProducts,
    required this.frequentlyBoughtTogether,
  });

  final List<Product> becauseYouViewed;
  final List<Product> similarProducts;
  final List<Product> frequentlyBoughtTogether;
}

class ProductInteractionRecord {
  const ProductInteractionRecord({
    required this.type,
    required this.productId,
    required this.createdAt,
    this.query,
  });

  final ProductInteractionType type;
  final String productId;
  final String createdAt;
  final String? query;

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'productId': productId,
      'createdAt': createdAt,
      'query': query,
    };
  }

  factory ProductInteractionRecord.fromJson(Map<String, dynamic> json) {
    return ProductInteractionRecord(
      type: ProductInteractionType.values.byName(json['type'] as String),
      productId: json['productId'] as String,
      createdAt: json['createdAt'] as String,
      query: json['query'] as String?,
    );
  }
}
