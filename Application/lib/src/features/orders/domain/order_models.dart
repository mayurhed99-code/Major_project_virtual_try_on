import '../../cart/domain/cart_models.dart';
import '../../profile/domain/profile_models.dart';

enum PaymentMethod { upi, card, cod }

extension PaymentMethodLabel on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.upi => 'UPI',
    PaymentMethod.card => 'Card',
    PaymentMethod.cod => 'Cash on delivery',
  };
}

enum PaymentStatus { pending, success, failed }

enum OrderStatus { paymentPending, processing, shipped, delivered }

extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
    OrderStatus.paymentPending => 'Payment Pending',
    OrderStatus.processing => 'Processing',
    OrderStatus.shipped => 'Shipped',
    OrderStatus.delivered => 'Delivered',
  };
}

class OrderItemSnapshot {
  const OrderItemSnapshot({
    required this.productId,
    required this.name,
    required this.brand,
    required this.imageUrl,
    required this.size,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String name;
  final String brand;
  final String imageUrl;
  final String size;
  final int quantity;
  final double unitPrice;

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'brand': brand,
      'imageUrl': imageUrl,
      'size': size,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }

  factory OrderItemSnapshot.fromJson(Map<String, dynamic> json) {
    return OrderItemSnapshot(
      productId: json['productId'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      imageUrl: json['imageUrl'] as String,
      size: json['size'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
    );
  }
}

class OrderTimelineStep {
  const OrderTimelineStep({required this.title, required this.isCompleted});

  final String title;
  final bool isCompleted;

  Map<String, dynamic> toJson() {
    return {'title': title, 'isCompleted': isCompleted};
  }

  factory OrderTimelineStep.fromJson(Map<String, dynamic> json) {
    return OrderTimelineStep(
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool,
    );
  }
}

class OrderDetail {
  const OrderDetail({
    required this.id,
    required this.createdAt,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.address,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.timeline,
    this.transactionId,
  });

  final String id;
  final String createdAt;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final PaymentMethod paymentMethod;
  final AppAddress address;
  final List<OrderItemSnapshot> items;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final List<OrderTimelineStep> timeline;
  final String? transactionId;

  double get total => subtotal - discount + deliveryFee;

  OrderDetail copyWith({
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    PaymentMethod? paymentMethod,
    AppAddress? address,
    List<OrderItemSnapshot>? items,
    double? subtotal,
    double? discount,
    double? deliveryFee,
    List<OrderTimelineStep>? timeline,
    String? transactionId,
  }) {
    return OrderDetail(
      id: id,
      createdAt: createdAt,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      address: address ?? this.address,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      timeline: timeline ?? this.timeline,
      transactionId: transactionId ?? this.transactionId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt,
      'status': status.name,
      'paymentStatus': paymentStatus.name,
      'paymentMethod': paymentMethod.name,
      'address': address.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'deliveryFee': deliveryFee,
      'timeline': timeline.map((item) => item.toJson()).toList(),
      'transactionId': transactionId,
    };
  }

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(
      id: json['id'] as String,
      createdAt: json['createdAt'] as String,
      status: OrderStatus.values.byName(json['status'] as String),
      paymentStatus: PaymentStatus.values.byName(
        json['paymentStatus'] as String,
      ),
      paymentMethod: PaymentMethod.values.byName(
        json['paymentMethod'] as String,
      ),
      address: AppAddress.fromJson(
        Map<String, dynamic>.from(json['address'] as Map),
      ),
      items: (json['items'] as List<dynamic>)
          .map(
            (item) => OrderItemSnapshot.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      timeline: (json['timeline'] as List<dynamic>)
          .map(
            (item) => OrderTimelineStep.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      transactionId: json['transactionId'] as String?,
    );
  }
}

class PlaceOrderInput {
  const PlaceOrderInput({
    required this.address,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
  });

  final AppAddress address;
  final PaymentMethod paymentMethod;
  final List<OrderItemSnapshot> items;
  final double subtotal;
  final double discount;
  final double deliveryFee;
}

class PaymentAttemptResult {
  const PaymentAttemptResult({
    required this.paymentStatus,
    this.transactionId,
    this.order,
  });

  final PaymentStatus paymentStatus;
  final String? transactionId;
  final OrderDetail? order;

  PaymentAttemptResult copyWith({
    PaymentStatus? paymentStatus,
    String? transactionId,
    OrderDetail? order,
  }) {
    return PaymentAttemptResult(
      paymentStatus: paymentStatus ?? this.paymentStatus,
      transactionId: transactionId ?? this.transactionId,
      order: order ?? this.order,
    );
  }
}

extension OrderSnapshotMapping on OrderDetail {
  OrderSummary toSummary() {
    return OrderSummary(
      id: id,
      status: status.label,
      productId: items.first.productId,
      placedOn: createdAt.split('T').first,
      amount: total,
    );
  }
}

extension CartLineItemMapping on CartLineItem {
  OrderItemSnapshot toOrderSnapshot() {
    return OrderItemSnapshot(
      productId: product.id,
      name: product.name,
      brand: product.brand,
      imageUrl: product.imageUrls.first,
      size: item.size,
      quantity: item.quantity,
      unitPrice: product.price,
    );
  }
}
