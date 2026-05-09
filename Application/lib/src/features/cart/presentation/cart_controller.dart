import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/errors/app_failure.dart';
import '../../catalog/domain/catalog_state_models.dart';
import '../../catalog/domain/product.dart';
import '../domain/cart_models.dart';

final cartLinesProvider = FutureProvider<List<CartLineItem>>((ref) async {
  final items = ref.watch(cartControllerProvider).valueOrNull ?? <CartItem>[];
  final products = await ref
      .read(catalogRepositoryProvider)
      .getProductsByIds(items.map((item) => item.productId).toList());
  final byId = {for (final product in products) product.id: product};

  return items
      .map((item) {
        final product = byId[item.productId];
        if (product == null) {
          return null;
        }
        return CartLineItem(item: item, product: product);
      })
      .whereType<CartLineItem>()
      .toList();
});

final cartSummaryProvider = Provider<PriceSummary>((ref) {
  final lines = ref.watch(cartLinesProvider).valueOrNull ?? <CartLineItem>[];
  final subtotal = lines.fold<double>(
    0,
    (sum, line) => sum + (line.product.originalPrice * line.item.quantity),
  );
  final payable = lines.fold<double>(0, (sum, line) => sum + line.lineTotal);
  final deliveryFee = payable >= 2500 || payable == 0 ? 0 : 99;

  return PriceSummary(
    subtotal: subtotal,
    discount: subtotal - payable,
    deliveryFee: deliveryFee.toDouble(),
  );
});

class CartController extends AsyncNotifier<List<CartItem>> {
  @override
  Future<List<CartItem>> build() {
    return ref.read(cartRepositoryProvider).loadCart();
  }

  Future<void> addProduct(Product product, {required String size}) async {
    final current = [...(state.valueOrNull ?? <CartItem>[])];
    final index = current.indexWhere(
      (item) => item.productId == product.id && item.size == size,
    );

    if (index == -1) {
      current.add(CartItem(productId: product.id, quantity: 1, size: size));
    } else {
      current[index] = current[index].copyWith(
        quantity: current[index].quantity + 1,
      );
    }

    state = AsyncData(current);
    await ref.read(cartRepositoryProvider).persistLocal(current);
    await ref
        .read(catalogRepositoryProvider)
        .recordProductInteraction(
          ProductInteractionRecord(
            type: ProductInteractionType.cartAdd,
            productId: product.id,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
    await _sync(current);
    ref.read(interactionTickProvider.notifier).state++;
  }

  Future<void> updateQuantity(CartItem item, int quantity) async {
    final current = [...(state.valueOrNull ?? <CartItem>[])];
    final index = current.indexWhere(
      (entry) => entry.productId == item.productId && entry.size == item.size,
    );
    if (index == -1) {
      return;
    }
    if (quantity <= 0) {
      current.removeAt(index);
    } else {
      current[index] = current[index].copyWith(quantity: quantity);
    }

    state = AsyncData(current);
    await ref.read(cartRepositoryProvider).persistLocal(current);
    await _sync(current);
  }

  Future<void> removeProduct(String productId, {required String size}) async {
    final current = [...(state.valueOrNull ?? <CartItem>[])];
    current.removeWhere(
      (item) => item.productId == productId && item.size == size,
    );

    state = AsyncData(current);
    await ref.read(cartRepositoryProvider).persistLocal(current);
    await _sync(current);
  }

  Future<void> clearCart() async {
    await ref.read(cartRepositoryProvider).clearCart();
    state = const AsyncData(<CartItem>[]);
  }

  Future<void> retrySync() async {
    await _sync(state.valueOrNull ?? <CartItem>[]);
  }

  Future<void> _sync(List<CartItem> current) async {
    ref.read(syncStatusProvider.notifier).markSyncing('cart');
    try {
      await ref.read(cartRepositoryProvider).syncRemote(current);
      ref.read(syncStatusProvider.notifier).markSynced('cart');
    } on AppFailure catch (error) {
      if (error.isRetryable) {
        ref.read(syncStatusProvider.notifier).markQueued('cart', error.message);
      } else {
        ref.read(syncStatusProvider.notifier).markFailed('cart', error.message);
      }
    } catch (_) {
      ref
          .read(syncStatusProvider.notifier)
          .markFailed('cart', 'Cart sync failed unexpectedly.');
    }
  }
}
