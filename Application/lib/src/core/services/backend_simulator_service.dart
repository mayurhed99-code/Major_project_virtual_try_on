import 'dart:math';

import '../../features/cart/domain/cart_models.dart';
import '../../features/catalog/domain/catalog_state_models.dart';
import '../../features/notifications/domain/app_notification.dart';
import '../../features/orders/domain/order_models.dart';
import '../../features/profile/domain/profile_models.dart';
import '../errors/app_failure.dart';
import 'app_network_service.dart';
import 'local_storage_service.dart';

class BackendSimulatorService {
  BackendSimulatorService({
    required LocalStorageService storage,
    required AppNetworkService networkService,
  }) : _storage = storage,
       _networkService = networkService;

  final LocalStorageService _storage;
  final AppNetworkService _networkService;
  final Random _random = Random(7);

  static const remoteCartKey = 'remote_cart';
  static const remoteWishlistKey = 'remote_wishlist';
  static const remoteAddressesKey = 'remote_addresses';
  static const remoteOrdersKey = 'remote_orders';
  static const remoteNotificationsKey = 'remote_notifications';
  static const trendingQueriesKey = 'remote_trending_queries';
  static const interactionLogKey = 'interaction_log';
  static const paymentAttemptsKey = 'payment_attempts';
  static const triedOnKey = 'tried_on_products';

  Future<List<CartItem>> fetchCart() async {
    await _simulateNetworkDelay();
    _assertOnline();
    return _storage.getJsonList(remoteCartKey).map(CartItem.fromJson).toList();
  }

  Future<void> syncCart(List<CartItem> items) async {
    await _simulateNetworkDelay();
    _assertOnline();
    await _storage.setJsonList(
      remoteCartKey,
      items.map((item) => item.toJson()).toList(),
    );
  }

  Future<Set<String>> fetchWishlist() async {
    await _simulateNetworkDelay();
    _assertOnline();
    return _storage.getStringList(remoteWishlistKey).toSet();
  }

  Future<void> syncWishlist(Set<String> ids) async {
    await _simulateNetworkDelay();
    _assertOnline();
    await _storage.setStringList(remoteWishlistKey, ids.toList());
  }

  Future<List<String>> fetchTrendingQueries() async {
    await _simulateNetworkDelay(milliseconds: 180);
    if (!_networkService.isOnline) {
      return _fallbackTrendingQueries;
    }
    final cached = _storage.getStringList(trendingQueriesKey);
    if (cached.isEmpty) {
      await _storage.setStringList(
        trendingQueriesKey,
        _fallbackTrendingQueries,
      );
      return _fallbackTrendingQueries;
    }
    return cached;
  }

  Future<void> trackQuery(String query) async {
    final trending = _storage.getStringList(trendingQueriesKey);
    trending.remove(query);
    trending.insert(0, query);
    await _storage.setStringList(
      trendingQueriesKey,
      trending.take(10).toList(),
    );
  }

  Future<List<ProductInteractionRecord>> fetchInteractionLog() async {
    return _storage
        .getJsonList(interactionLogKey)
        .map(ProductInteractionRecord.fromJson)
        .toList();
  }

  Future<void> recordInteraction(ProductInteractionRecord record) async {
    final interactions = await fetchInteractionLog();
    interactions.insert(0, record);
    await _storage.setJsonList(
      interactionLogKey,
      interactions.take(80).map((item) => item.toJson()).toList(),
    );

    // Also maintain a separate tried-on product list for recommendations.
    if (record.type == ProductInteractionType.tryOn) {
      final triedOn = _storage.getStringList(triedOnKey);
      triedOn.remove(record.productId);
      triedOn.insert(0, record.productId);
      await _storage.setStringList(
        triedOnKey,
        triedOn.take(30).toList(),
      );
    }
  }

  /// Returns product IDs the user has virtually tried on (most recent first).
  List<String> getTriedOnProductIds() {
    return _storage.getStringList(triedOnKey);
  }

  Future<List<AppAddress>> fetchAddresses() async {
    await _simulateNetworkDelay();
    if (!_networkService.isOnline) {
      return _loadOrSeedAddresses();
    }
    return _loadOrSeedAddresses();
  }

  Future<List<OrderDetail>> fetchOrders() async {
    await _simulateNetworkDelay();
    if (!_networkService.isOnline) {
      return _loadOrders();
    }
    return _loadOrders();
  }

  Future<OrderDetail> fetchOrder(String orderId) async {
    await _simulateNetworkDelay(milliseconds: 220);
    return _loadOrders().firstWhere((order) => order.id == orderId);
  }

  Future<List<AppNotification>> fetchNotifications() async {
    await _simulateNetworkDelay(milliseconds: 220);
    if (!_networkService.isOnline) {
      return _loadNotifications();
    }
    return _loadNotifications();
  }

  Future<void> markNotificationRead(String notificationId) async {
    final notifications = _loadNotifications();
    final updated = notifications
        .map(
          (item) =>
              item.id == notificationId ? item.copyWith(isRead: true) : item,
        )
        .toList();
    await _storage.setJsonList(
      remoteNotificationsKey,
      updated.map((item) => item.toJson()).toList(),
    );
  }

  Future<void> upsertAddress(AppAddress address) async {
    await _simulateNetworkDelay(milliseconds: 260);
    _assertOnline();
    final addresses = _loadOrSeedAddresses();
    final updated = [...addresses];
    final index = updated.indexWhere((item) => item.id == address.id);
    final normalized = address.isDefault
        ? updated.map((item) => item.copyWith(isDefault: false)).toList()
        : updated;

    if (index == -1) {
      normalized.add(address);
    } else {
      normalized[index] = address;
    }

    await _storage.setJsonList(
      remoteAddressesKey,
      normalized.map((item) => item.toJson()).toList(),
    );
  }

  Future<void> deleteAddress(String addressId) async {
    await _simulateNetworkDelay(milliseconds: 220);
    _assertOnline();
    final addresses = _loadOrSeedAddresses()
        .where((item) => item.id != addressId)
        .toList();
    final normalized =
        addresses.isNotEmpty && !addresses.any((e) => e.isDefault)
        ? [addresses.first.copyWith(isDefault: true), ...addresses.skip(1)]
        : addresses;
    await _storage.setJsonList(
      remoteAddressesKey,
      normalized.map((item) => item.toJson()).toList(),
    );
  }

  Future<void> setDefaultAddress(String addressId) async {
    await _simulateNetworkDelay(milliseconds: 220);
    _assertOnline();
    final addresses = _loadOrSeedAddresses()
        .map((item) => item.copyWith(isDefault: item.id == addressId))
        .toList();
    await _storage.setJsonList(
      remoteAddressesKey,
      addresses.map((item) => item.toJson()).toList(),
    );
  }

  Future<PaymentAttemptResult> placeOrder(PlaceOrderInput input) async {
    await _simulateNetworkDelay(milliseconds: 450);
    _assertOnline();

    final orderId = 'ord_${DateTime.now().millisecondsSinceEpoch}';
    final paymentAttempt = await _performPayment(
      orderId: orderId,
      paymentMethod: input.paymentMethod,
    );
    final now = DateTime.now();
    final order = OrderDetail(
      id: orderId,
      createdAt: now.toIso8601String(),
      status: paymentAttempt.paymentStatus == PaymentStatus.success
          ? OrderStatus.processing
          : OrderStatus.paymentPending,
      paymentStatus: paymentAttempt.paymentStatus,
      paymentMethod: input.paymentMethod,
      address: input.address,
      items: input.items,
      subtotal: input.subtotal,
      discount: input.discount,
      deliveryFee: input.deliveryFee,
      transactionId: paymentAttempt.transactionId,
      timeline: _buildTimeline(
        paymentAttempt.paymentStatus == PaymentStatus.success
            ? OrderStatus.processing
            : OrderStatus.paymentPending,
      ),
    );

    final orders = _loadOrders();
    orders.insert(0, order);
    await _storage.setJsonList(
      remoteOrdersKey,
      orders.map((item) => item.toJson()).toList(),
    );
    await _pushNotification(
      AppNotification(
        id: 'n_$orderId',
        title: paymentAttempt.paymentStatus == PaymentStatus.success
            ? 'Order confirmed'
            : 'Payment needs attention',
        body: paymentAttempt.paymentStatus == PaymentStatus.success
            ? 'Your order $orderId is now processing.'
            : 'Retry payment for order $orderId to complete checkout.',
        type: paymentAttempt.paymentStatus == PaymentStatus.success
            ? AppNotificationType.orderUpdate
            : AppNotificationType.payment,
        createdAt: now.toIso8601String(),
        referenceId: orderId,
        isRead: false,
      ),
    );
    return paymentAttempt.copyWith(order: order);
  }

  Future<PaymentAttemptResult> retryPayment(String orderId) async {
    await _simulateNetworkDelay(milliseconds: 350);
    _assertOnline();
    final orders = _loadOrders();
    final index = orders.indexWhere((item) => item.id == orderId);
    if (index == -1) {
      throw const AppFailure(message: 'Order not found');
    }

    final current = orders[index];
    final paymentAttempt = await _performPayment(
      orderId: orderId,
      paymentMethod: current.paymentMethod,
      retry: true,
    );
    final updated = current.copyWith(
      paymentStatus: paymentAttempt.paymentStatus,
      status: paymentAttempt.paymentStatus == PaymentStatus.success
          ? OrderStatus.processing
          : OrderStatus.paymentPending,
      transactionId: paymentAttempt.transactionId,
      timeline: _buildTimeline(
        paymentAttempt.paymentStatus == PaymentStatus.success
            ? OrderStatus.processing
            : OrderStatus.paymentPending,
      ),
    );
    orders[index] = updated;
    await _storage.setJsonList(
      remoteOrdersKey,
      orders.map((item) => item.toJson()).toList(),
    );
    await _pushNotification(
      AppNotification(
        id: 'n_retry_$orderId',
        title: paymentAttempt.paymentStatus == PaymentStatus.success
            ? 'Payment completed'
            : 'Payment retry failed',
        body: paymentAttempt.paymentStatus == PaymentStatus.success
            ? 'Your order is back on track.'
            : 'Retry again when you are ready.',
        type: AppNotificationType.payment,
        createdAt: DateTime.now().toIso8601String(),
        referenceId: orderId,
        isRead: false,
      ),
    );
    return paymentAttempt.copyWith(order: updated);
  }

  Future<void> simulateOrderProgress(String orderId) async {
    if (!_networkService.isOnline) {
      return;
    }
    final orders = _loadOrders();
    final index = orders.indexWhere((item) => item.id == orderId);
    if (index == -1) {
      return;
    }
    final current = orders[index];
    final nextStatus = switch (current.status) {
      OrderStatus.processing => OrderStatus.shipped,
      OrderStatus.shipped => OrderStatus.delivered,
      _ => current.status,
    };
    if (nextStatus == current.status) {
      return;
    }
    orders[index] = current.copyWith(
      status: nextStatus,
      timeline: _buildTimeline(nextStatus),
    );
    await _storage.setJsonList(
      remoteOrdersKey,
      orders.map((item) => item.toJson()).toList(),
    );
    await _pushNotification(
      AppNotification(
        id: 'n_progress_${orderId}_${nextStatus.name}',
        title: 'Order ${nextStatus.label}',
        body: 'Order $orderId is now ${nextStatus.label.toLowerCase()}.',
        type: AppNotificationType.orderUpdate,
        createdAt: DateTime.now().toIso8601String(),
        referenceId: orderId,
        isRead: false,
      ),
    );
  }

  Future<void> _pushNotification(AppNotification notification) async {
    final notifications = _loadNotifications();
    notifications.insert(0, notification);
    await _storage.setJsonList(
      remoteNotificationsKey,
      notifications.map((item) => item.toJson()).toList(),
    );
  }

  List<AppAddress> _loadOrSeedAddresses() {
    final cached = _storage.getJsonList(remoteAddressesKey);
    if (cached.isNotEmpty) {
      return cached.map(AppAddress.fromJson).toList();
    }
    final seed = _storage.getJsonList(
      LocalStorageService.profileSeedAddressesKey,
    );
    if (seed.isNotEmpty) {
      final addresses = seed.map(AppAddress.fromJson).toList();
      _storage.setJsonList(
        remoteAddressesKey,
        addresses.map((item) => item.toJson()).toList(),
      );
      return addresses;
    }
    return <AppAddress>[];
  }

  List<OrderDetail> _loadOrders() {
    final cached = _storage.getJsonList(remoteOrdersKey);
    if (cached.isNotEmpty) {
      return cached.map(OrderDetail.fromJson).toList();
    }
    final seed = _storage.getJsonList(LocalStorageService.profileSeedOrdersKey);
    if (seed.isNotEmpty) {
      final orders = seed
          .map(OrderSummary.fromJson)
          .map(_seedToOrderDetail)
          .toList();
      _storage.setJsonList(
        remoteOrdersKey,
        orders.map((item) => item.toJson()).toList(),
      );
      return orders;
    }
    return <OrderDetail>[];
  }

  List<AppNotification> _loadNotifications() {
    final cached = _storage.getJsonList(remoteNotificationsKey);
    if (cached.isNotEmpty) {
      return cached.map(AppNotification.fromJson).toList();
    }
    final seeded = [
      AppNotification(
        id: 'n_welcome',
        title: 'Welcome to SmartWear',
        body:
            'Cleaner fashion discovery, smarter recommendations, less clutter.',
        type: AppNotificationType.offer,
        createdAt: DateTime.now()
            .subtract(const Duration(hours: 2))
            .toIso8601String(),
        isRead: false,
      ),
    ];
    _storage.setJsonList(
      remoteNotificationsKey,
      seeded.map((item) => item.toJson()).toList(),
    );
    return seeded;
  }

  Future<PaymentAttemptResult> _performPayment({
    required String orderId,
    required PaymentMethod paymentMethod,
    bool retry = false,
  }) async {
    final attemptsMap = _storage.getJsonMap(paymentAttemptsKey) ?? {};
    final attempts = (attemptsMap[orderId] as int?) ?? 0;
    final updatedAttempts = attempts + 1;
    attemptsMap[orderId] = updatedAttempts;
    await _storage.setJsonMap(paymentAttemptsKey, attemptsMap);

    final failsFirstCardAttempt =
        paymentMethod == PaymentMethod.card && updatedAttempts == 1 && !retry;
    final failsOccasionallyUpi =
        paymentMethod == PaymentMethod.upi &&
        _random.nextInt(10) == 0 &&
        !retry;

    final failed = failsFirstCardAttempt || failsOccasionallyUpi;
    return PaymentAttemptResult(
      paymentStatus: failed ? PaymentStatus.failed : PaymentStatus.success,
      transactionId: failed
          ? null
          : 'txn_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  List<OrderTimelineStep> _buildTimeline(OrderStatus status) {
    return [
      OrderTimelineStep(
        title: 'Payment confirmed',
        isCompleted: status != OrderStatus.paymentPending,
      ),
      OrderTimelineStep(
        title: 'Processing',
        isCompleted: status.index >= OrderStatus.processing.index,
      ),
      OrderTimelineStep(
        title: 'Shipped',
        isCompleted: status.index >= OrderStatus.shipped.index,
      ),
      OrderTimelineStep(
        title: 'Delivered',
        isCompleted: status == OrderStatus.delivered,
      ),
    ];
  }

  Future<void> _simulateNetworkDelay({int milliseconds = 280}) async {
    await Future<void>.delayed(Duration(milliseconds: milliseconds));
  }

  void _assertOnline() {
    if (!_networkService.isOnline) {
      throw const AppFailure(
        message: 'You are offline. Local data is still available.',
        code: 'offline',
        isRetryable: true,
      );
    }
  }

  static const List<String> _fallbackTrendingQueries = [
    'linen shirts',
    'office sneakers',
    'minimal bags',
    'summer workwear',
    'overshirts',
  ];

  OrderDetail _seedToOrderDetail(OrderSummary summary) {
    final seedAddresses = _loadOrSeedAddresses();
    return OrderDetail(
      id: summary.id,
      createdAt: '${summary.placedOn}T10:30:00.000',
      status: summary.status.toLowerCase().contains('ship')
          ? OrderStatus.shipped
          : OrderStatus.delivered,
      paymentStatus: PaymentStatus.success,
      paymentMethod: PaymentMethod.upi,
      address: seedAddresses.isNotEmpty
          ? seedAddresses.first
          : const AppAddress(
              id: 'seed_address',
              title: 'Home',
              recipient: 'SmartWear Member',
              line1: 'Unknown address',
              line2: '',
              city: 'Bengaluru',
              state: 'Karnataka',
              pincode: '560001',
              phone: '9999999999',
              isDefault: true,
            ),
      items: [
        OrderItemSnapshot(
          productId: summary.productId,
          name: 'Saved item',
          brand: 'SmartWear',
          imageUrl: '',
          size: 'M',
          quantity: 1,
          unitPrice: summary.amount,
        ),
      ],
      subtotal: summary.amount,
      discount: 0,
      deliveryFee: 0,
      timeline: _buildTimeline(
        summary.status.toLowerCase().contains('ship')
            ? OrderStatus.shipped
            : OrderStatus.delivered,
      ),
      transactionId: 'seed_txn_${summary.id}',
    );
  }
}
