import 'catalog_state_models.dart';
import 'product.dart';

abstract class CatalogRepository {
  Future<HomeFeed> getHomeFeed();

  Future<CatalogPage> getProducts(ProductQuery query);

  Future<Product> getProduct(String productId);

  Future<List<Product>> getProductsByIds(List<String> ids);

  Future<CatalogFilterOptions> getFilterOptions({String? category});

  Future<List<SearchSuggestion>> getSearchSuggestions(String query);

  Future<void> saveSearchQuery(String query);

  Future<List<String>> getRecentSearches();

  Future<void> recordView(String productId);

  Future<void> recordProductInteraction(ProductInteractionRecord interaction);

  Future<RecommendationBundle> getRecommendationBundle(String productId);
}
