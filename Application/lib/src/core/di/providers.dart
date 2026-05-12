import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/data/demo_auth_repository.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/cart/data/cart_repository_impl.dart';
import '../../features/cart/domain/cart_models.dart';
import '../../features/cart/domain/cart_repository.dart';
import '../../features/cart/presentation/cart_controller.dart';
import '../../features/catalog/data/catalog_repository_impl.dart';
import '../../features/catalog/domain/catalog_repository.dart';
import '../../features/catalog/domain/catalog_state_models.dart';
import '../../features/catalog/presentation/controllers/home_controller.dart';
import '../../features/notifications/data/notification_repository_impl.dart';
import '../../features/notifications/domain/app_notification.dart';
import '../../features/notifications/domain/notification_repository.dart';
import '../../features/notifications/presentation/notification_controller.dart';
import '../../features/orders/data/order_repository_impl.dart';
import '../../features/orders/domain/order_models.dart';
import '../../features/orders/domain/order_repository.dart';
import '../../features/orders/presentation/checkout_flow_controller.dart';
import '../../features/orders/presentation/order_controller.dart';
import '../../features/profile/data/profile_repository_impl.dart';
import '../../features/profile/domain/profile_models.dart';
import '../../features/profile/domain/profile_repository.dart';
import '../../features/profile/presentation/profile_controller.dart';
import '../../features/wishlist/data/wishlist_repository_impl.dart';
import '../../features/wishlist/domain/wishlist_repository.dart';
import '../../features/wishlist/presentation/wishlist_controller.dart';
import '../models/sync_status.dart';
import '../services/app_network_service.dart';
import '../services/backend_simulator_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/local_storage_service.dart';
import '../services/mock_api_client.dart';
import '../services/secure_storage_service.dart';
import '../utils/network_status_controller.dart';
import '../utils/sync_status_controller.dart';
import '../utils/theme_mode_controller.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main().');
});

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: 'https://mock.api.smartwear.local',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
});

final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService(ref.watch(sharedPreferencesProvider));
});

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService();
});

final networkServiceProvider = Provider<AppNetworkService>((ref) {
  return AppNetworkService();
});

final mockApiClientProvider = Provider<MockApiClient>((ref) {
  return MockApiClient(ref.watch(dioProvider));
});

final backendSimulatorProvider = Provider<BackendSimulatorService>((ref) {
  return BackendSimulatorService(
    storage: ref.watch(localStorageProvider),
    networkService: ref.watch(networkServiceProvider),
  );
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepositoryImpl(
    apiClient: ref.watch(mockApiClientProvider),
    storage: ref.watch(localStorageProvider),
    backend: ref.watch(backendSimulatorProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // Auto-detect if Firebase has real credentials
  // If the API key is a placeholder, use demo auth so the app is fully runnable
  if (_isFirebasePlaceholder()) {
    return DemoAuthRepository(
      storage: ref.watch(localStorageProvider),
      secureStorage: ref.watch(secureStorageProvider),
    );
  }
  return AuthRepositoryImpl(
    storage: ref.watch(localStorageProvider),
    secureStorage: ref.watch(secureStorageProvider),
    firebaseAuthService: ref.watch(firebaseAuthServiceProvider),
  );
});

/// Returns true if the Firebase API key is a placeholder (contains 'xxx' or default template)
bool _isFirebasePlaceholder() {
  try {
    final options = Firebase.app().options;
    final key = options.apiKey;
    return key.contains('xxx') || key.contains('XXX') || key.isEmpty;
  } catch (_) {
    return true; // If Firebase not initialized, use demo mode
  }
}

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepositoryImpl(
    storage: ref.watch(localStorageProvider),
    backend: ref.watch(backendSimulatorProvider),
  );
});

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return WishlistRepositoryImpl(
    storage: ref.watch(localStorageProvider),
    backend: ref.watch(backendSimulatorProvider),
  );
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(
    apiClient: ref.watch(mockApiClientProvider),
    storage: ref.watch(localStorageProvider),
    backend: ref.watch(backendSimulatorProvider),
  );
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepositoryImpl(backend: ref.watch(backendSimulatorProvider));
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepositoryImpl(
    backend: ref.watch(backendSimulatorProvider),
  );
});

final interactionTickProvider = StateProvider<int>((ref) => 0);

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

final networkStatusProvider = NotifierProvider<NetworkStatusController, bool>(
  NetworkStatusController.new,
);

final syncStatusProvider =
    NotifierProvider<SyncStatusController, Map<String, ResourceSyncStatus>>(
      SyncStatusController.new,
    );

final authControllerProvider = AsyncNotifierProvider<AuthController, AppUser?>(
  AuthController.new,
);

final cartControllerProvider =
    AsyncNotifierProvider<CartController, List<CartItem>>(CartController.new);

final wishlistControllerProvider =
    AsyncNotifierProvider<WishlistController, Set<String>>(
      WishlistController.new,
    );

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, ProfileSnapshot>(
      ProfileController.new,
    );

final homeControllerProvider = AsyncNotifierProvider<HomeController, HomeFeed>(
  HomeController.new,
);

final orderControllerProvider =
    AsyncNotifierProvider<OrderController, List<OrderDetail>>(
      OrderController.new,
    );

final notificationControllerProvider =
    AsyncNotifierProvider<NotificationController, List<AppNotification>>(
      NotificationController.new,
    );

final checkoutFlowControllerProvider =
    NotifierProvider.autoDispose<CheckoutFlowController, CheckoutFlowState>(
      CheckoutFlowController.new,
    );
