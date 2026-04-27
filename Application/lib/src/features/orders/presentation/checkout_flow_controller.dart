import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cart/domain/cart_models.dart';
import '../../profile/domain/profile_models.dart';
import '../domain/order_models.dart';

class CheckoutFlowState {
  const CheckoutFlowState({
    this.selectedAddress,
    this.paymentMethod = PaymentMethod.upi,
    this.isSubmitting = false,
  });

  final AppAddress? selectedAddress;
  final PaymentMethod paymentMethod;
  final bool isSubmitting;

  CheckoutFlowState copyWith({
    AppAddress? selectedAddress,
    PaymentMethod? paymentMethod,
    bool? isSubmitting,
  }) {
    return CheckoutFlowState(
      selectedAddress: selectedAddress ?? this.selectedAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class CheckoutFlowController extends AutoDisposeNotifier<CheckoutFlowState> {
  @override
  CheckoutFlowState build() => const CheckoutFlowState();

  void initialize(AppAddress address) {
    if (state.selectedAddress == null) {
      state = state.copyWith(selectedAddress: address);
    }
  }

  void selectAddress(AppAddress address) {
    state = state.copyWith(selectedAddress: address);
  }

  void selectPaymentMethod(PaymentMethod method) {
    state = state.copyWith(paymentMethod: method);
  }

  PlaceOrderInput buildInput({
    required List<OrderItemSnapshot> items,
    required PriceSummary summary,
  }) {
    return PlaceOrderInput(
      address: state.selectedAddress!,
      paymentMethod: state.paymentMethod,
      items: items,
      subtotal: summary.subtotal,
      discount: summary.discount,
      deliveryFee: summary.deliveryFee,
    );
  }
}
