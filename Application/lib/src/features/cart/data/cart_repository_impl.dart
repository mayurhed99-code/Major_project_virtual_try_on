import '../../../core/services/backend_simulator_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../domain/cart_models.dart';
import '../domain/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({
    required LocalStorageService storage,
    required BackendSimulatorService backend,
  }) : _storage = storage,
       _backend = backend;

  final LocalStorageService _storage;
  final BackendSimulatorService _backend;

  @override
  Future<void> clearCart() async {
    await _storage.remove(LocalStorageService.cartKey);
    try {
      await _backend.syncCart(const <CartItem>[]);
    } catch (_) {}
  }

  @override
  Future<List<CartItem>> loadCart() async {
    final local = _storage
        .getJsonList(LocalStorageService.cartKey)
        .map(CartItem.fromJson)
        .toList();
    try {
      final remote = await _backend.fetchCart();
      await persistLocal(remote);
      return remote;
    } catch (_) {
      return local;
    }
  }

  @override
  Future<void> persistLocal(List<CartItem> items) {
    return _storage.setJsonList(
      LocalStorageService.cartKey,
      items.map((item) => item.toJson()).toList(),
    );
  }

  @override
  Future<void> syncRemote(List<CartItem> items) {
    return _backend.syncCart(items);
  }
}
