import '../../../core/services/backend_simulator_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/mock_api_client.dart';
import '../../orders/domain/order_models.dart';
import '../domain/profile_models.dart';
import '../domain/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required MockApiClient apiClient,
    required LocalStorageService storage,
    required BackendSimulatorService backend,
  }) : _apiClient = apiClient,
       _storage = storage,
       _backend = backend;

  final MockApiClient _apiClient;
  final LocalStorageService _storage;
  final BackendSimulatorService _backend;

  @override
  Future<ProfileSnapshot> getProfile() async {
    await _ensureSeedData();
    final local = ProfileSnapshot(
      addresses: _storage
          .getJsonList(BackendSimulatorService.remoteAddressesKey)
          .map(AppAddress.fromJson)
          .toList(),
      orders: _storage
          .getJsonList(LocalStorageService.profileCachedOrdersKey)
          .map(OrderSummary.fromJson)
          .toList(),
    );
    try {
      return await refreshProfile();
    } catch (_) {
      if (local.addresses.isNotEmpty || local.orders.isNotEmpty) {
        return local;
      }
      rethrow;
    }
  }

  @override
  Future<ProfileSnapshot> refreshProfile() async {
    await _ensureSeedData();
    final addresses = await _backend.fetchAddresses();
    final orders = (await _backend.fetchOrders())
        .map((item) => item.toSummary())
        .toList();
    await _storage.setJsonList(
      BackendSimulatorService.remoteAddressesKey,
      addresses.map((item) => item.toJson()).toList(),
    );
    await _storage.setJsonList(
      LocalStorageService.profileCachedOrdersKey,
      orders.map((item) => item.toJson()).toList(),
    );
    return ProfileSnapshot(addresses: addresses, orders: orders);
  }

  @override
  Future<void> deleteAddress(String addressId) {
    return _backend.deleteAddress(addressId);
  }

  @override
  Future<void> setDefaultAddress(String addressId) {
    return _backend.setDefaultAddress(addressId);
  }

  @override
  Future<void> upsertAddress(AppAddress address) {
    return _backend.upsertAddress(address);
  }

  Future<void> _ensureSeedData() async {
    if (_storage
        .getJsonList(LocalStorageService.profileSeedAddressesKey)
        .isNotEmpty) {
      return;
    }
    final json = await _apiClient.get('/profile');
    final addresses = (json['addresses'] as List<dynamic>)
        .map(
          (item) => AppAddress.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
    final orders = (json['orders'] as List<dynamic>)
        .map(
          (item) =>
              OrderSummary.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
    await _storage.setJsonList(
      LocalStorageService.profileSeedAddressesKey,
      addresses.map((item) => item.toJson()).toList(),
    );
    await _storage.setJsonList(
      LocalStorageService.profileSeedOrdersKey,
      orders.map((item) => item.toJson()).toList(),
    );
  }
}
