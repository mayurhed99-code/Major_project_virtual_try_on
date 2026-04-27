class AppAddress {
  const AppAddress({
    required this.id,
    required this.title,
    required this.recipient,
    required this.line1,
    required this.line2,
    required this.city,
    required this.state,
    required this.pincode,
    required this.phone,
    required this.isDefault,
  });

  final String id;
  final String title;
  final String recipient;
  final String line1;
  final String line2;
  final String city;
  final String state;
  final String pincode;
  final String phone;
  final bool isDefault;

  String get shortLabel => '$line1, $city';

  AppAddress copyWith({
    String? id,
    String? title,
    String? recipient,
    String? line1,
    String? line2,
    String? city,
    String? state,
    String? pincode,
    String? phone,
    bool? isDefault,
  }) {
    return AppAddress(
      id: id ?? this.id,
      title: title ?? this.title,
      recipient: recipient ?? this.recipient,
      line1: line1 ?? this.line1,
      line2: line2 ?? this.line2,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      phone: phone ?? this.phone,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'recipient': recipient,
      'line1': line1,
      'line2': line2,
      'city': city,
      'state': state,
      'pincode': pincode,
      'phone': phone,
      'isDefault': isDefault,
    };
  }

  factory AppAddress.fromJson(Map<String, dynamic> json) {
    return AppAddress(
      id: json['id'] as String,
      title: json['title'] as String,
      recipient: json['recipient'] as String,
      line1: json['line1'] as String,
      line2: json['line2'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      pincode: json['pincode'] as String,
      phone: json['phone'] as String,
      isDefault: json['isDefault'] as bool,
    );
  }
}

class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.status,
    required this.productId,
    required this.placedOn,
    required this.amount,
  });

  final String id;
  final String status;
  final String productId;
  final String placedOn;
  final double amount;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'productId': productId,
      'placedOn': placedOn,
      'amount': amount,
    };
  }

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    return OrderSummary(
      id: json['id'] as String,
      status: json['status'] as String,
      productId: json['productId'] as String,
      placedOn: json['placedOn'] as String,
      amount: (json['amount'] as num).toDouble(),
    );
  }
}

class ProfileSnapshot {
  const ProfileSnapshot({required this.addresses, required this.orders});

  final List<AppAddress> addresses;
  final List<OrderSummary> orders;

  ProfileSnapshot copyWith({
    List<AppAddress>? addresses,
    List<OrderSummary>? orders,
  }) {
    return ProfileSnapshot(
      addresses: addresses ?? this.addresses,
      orders: orders ?? this.orders,
    );
  }
}
