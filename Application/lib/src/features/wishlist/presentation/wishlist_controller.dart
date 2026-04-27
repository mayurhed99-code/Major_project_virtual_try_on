import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/errors/app_failure.dart';
import '../../catalog/domain/catalog_state_models.dart';
import '../../catalog/domain/product.dart';

final wishlistProductsProvider = FutureProvider<List<Product>>((ref) async {
  final ids = ref.watch(wishlistControllerProvider).valueOrNull ?? <String>{};
  return ref.read(catalogRepositoryProvider).getProductsByIds(ids.toList());
});

class WishlistController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() {
    return ref.read(wishlistRepositoryProvider).loadWishlist();
  }

  Future<void> toggle(String productId) async {
    final ids = {...(state.valueOrNull ?? <String>{})};
    if (ids.contains(productId)) {
      ids.remove(productId);
    } else {
      ids.add(productId);
    }

    state = AsyncData(ids);
    await ref.read(wishlistRepositoryProvider).persistLocal(ids);
    await ref
        .read(catalogRepositoryProvider)
        .recordProductInteraction(
          ProductInteractionRecord(
            type: ProductInteractionType.wishlistAdd,
            productId: productId,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
    await _sync(ids);
    ref.read(interactionTickProvider.notifier).state++;
  }

  Future<void> retrySync() async {
    await _sync(state.valueOrNull ?? <String>{});
  }

  Future<void> _sync(Set<String> ids) async {
    ref.read(syncStatusProvider.notifier).markSyncing('wishlist');
    try {
      await ref.read(wishlistRepositoryProvider).syncRemote(ids);
      ref.read(syncStatusProvider.notifier).markSynced('wishlist');
    } on AppFailure catch (error) {
      if (error.isRetryable) {
        ref
            .read(syncStatusProvider.notifier)
            .markQueued('wishlist', error.message);
      } else {
        ref
            .read(syncStatusProvider.notifier)
            .markFailed('wishlist', error.message);
      }
    } catch (_) {
      ref
          .read(syncStatusProvider.notifier)
          .markFailed('wishlist', 'Wishlist sync failed unexpectedly.');
    }
  }
}
