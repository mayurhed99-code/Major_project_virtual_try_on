import '../../../core/services/backend_simulator_service.dart';
import '../domain/order_models.dart';
import '../domain/order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl({required BackendSimulatorService backend})
    : _backend = backend;

  final BackendSimulatorService _backend;

  @override
  Future<void> advanceOrder(String orderId) {
    return _backend.simulateOrderProgress(orderId);
  }

  @override
  Future<OrderDetail> getOrder(String orderId) {
    return _backend.fetchOrder(orderId);
  }

  @override
  Future<List<OrderDetail>> getOrders() {
    return _backend.fetchOrders();
  }

  @override
  Future<PaymentAttemptResult> placeOrder(PlaceOrderInput input) {
    return _backend.placeOrder(input);
  }

  @override
  Future<PaymentAttemptResult> retryPayment(String orderId) {
    return _backend.retryPayment(orderId);
  }
}
