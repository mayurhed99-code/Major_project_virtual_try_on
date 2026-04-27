import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/catalog_state_models.dart';

final productListControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ProductListController, ProductListState, ProductQuery>(
      ProductListController.new,
    );

class ProductListController
    extends AutoDisposeFamilyAsyncNotifier<ProductListState, ProductQuery> {
  late ProductQuery _baseQuery;

  @override
  Future<ProductListState> build(ProductQuery arg) async {
    _baseQuery = arg;
    final repository = ref.read(catalogRepositoryProvider);
    final firstPage = await repository.getProducts(arg);
    final filterOptions = await repository.getFilterOptions(
      category: arg.category,
    );

    return ProductListState(
      query: arg,
      products: firstPage.products,
      hasMore: firstPage.hasMore,
      filterOptions: filterOptions,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));
    final nextQuery = current.query.copyWith(page: current.query.page + 1);
    final nextPage = await ref
        .read(catalogRepositoryProvider)
        .getProducts(nextQuery);

    state = AsyncData(
      current.copyWith(
        query: nextQuery,
        products: [...current.products, ...nextPage.products],
        hasMore: nextPage.hasMore,
        isLoadingMore: false,
      ),
    );
  }

  Future<void> applyQuery(ProductQuery query) async {
    state = const AsyncLoading();
    final repository = ref.read(catalogRepositoryProvider);
    final page = await repository.getProducts(query.copyWith(page: 1));
    final filterOptions = await repository.getFilterOptions(
      category: query.category,
    );
    state = AsyncData(
      ProductListState(
        query: query.copyWith(page: 1),
        products: page.products,
        hasMore: page.hasMore,
        filterOptions: filterOptions,
      ),
    );
  }

  Future<void> resetToBaseQuery() {
    return applyQuery(_baseQuery);
  }
}
