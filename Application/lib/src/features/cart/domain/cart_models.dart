import '../../catalog/domain/product.dart';

class CartItem {
  const CartItem({
    required this.productId,
    required this.quantity,
    required this.size,
  });

  final String productId;
  final int quantity;
  final String size;

  CartItem copyWith({String? productId, int? quantity, String? size}) {
    return CartItem(
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      size: size ?? this.size,
    );
  }

  Map<String, dynamic> toJson() {
    return {'productId': productId, 'quantity': quantity, 'size': size};
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] as String,
      quantity: json['quantity'] as int,
      size: json['size'] as String,
    );
  }
}

class CartLineItem {
  const CartLineItem({required this.item, required this.product});

  final CartItem item;
  final Product product;

  double get lineTotal => product.price * item.quantity;
}

class PriceSummary {
  const PriceSummary({
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
  });

  final double subtotal;
  final double discount;
  final double deliveryFee;

  double get total => subtotal - discount + deliveryFee;
}
