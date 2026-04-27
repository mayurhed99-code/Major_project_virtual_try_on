import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../domain/order_models.dart';

class OrderController extends AsyncNotifier<List<OrderDetail>> {
  @override
  Future<List<OrderDetail>> build() {
    return ref.read(orderRepositoryProvider).getOrders();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(orderRepositoryProvider).getOrders(),
    );
  }

  Future<PaymentAttemptResult> placeOrder(PlaceOrderInput input) async {
    final result = await ref.read(orderRepositoryProvider).placeOrder(input);
    await refresh();
    ref.invalidate(profileControllerProvider);
    ref.invalidate(notificationControllerProvider);
    return result;
  }

  Future<PaymentAttemptResult> retryPayment(String orderId) async {
    final result = await ref
        .read(orderRepositoryProvider)
        .retryPayment(orderId);
    await refresh();
    ref.invalidate(profileControllerProvider);
    ref.invalidate(notificationControllerProvider);
    return result;
  }

  Future<void> advanceOrder(String orderId) async {
    await ref.read(orderRepositoryProvider).advanceOrder(orderId);
    await refresh();
    ref.invalidate(profileControllerProvider);
    ref.invalidate(notificationControllerProvider);
  }
}

final orderDetailProvider = FutureProvider.family<OrderDetail, String>((
  ref,
  orderId,
) {
  return ref.read(orderRepositoryProvider).getOrder(orderId);
});
