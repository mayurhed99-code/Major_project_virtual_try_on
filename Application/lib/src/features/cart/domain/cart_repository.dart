import 'cart_models.dart';

abstract class CartRepository {
  Future<List<CartItem>> loadCart();

  Future<void> persistLocal(List<CartItem> items);

  Future<void> syncRemote(List<CartItem> items);

  Future<void> clearCart();
}
