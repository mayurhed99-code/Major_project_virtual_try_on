import 'order_models.dart';

abstract class OrderRepository {
  Future<List<OrderDetail>> getOrders();

  Future<OrderDetail> getOrder(String orderId);

  Future<PaymentAttemptResult> placeOrder(PlaceOrderInput input);

  Future<PaymentAttemptResult> retryPayment(String orderId);

  Future<void> advanceOrder(String orderId);
}
