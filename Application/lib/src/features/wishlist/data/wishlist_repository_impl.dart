import '../../../core/services/backend_simulator_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../domain/wishlist_repository.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  WishlistRepositoryImpl({
    required LocalStorageService storage,
    required BackendSimulatorService backend,
  }) : _storage = storage,
       _backend = backend;

  final LocalStorageService _storage;
  final BackendSimulatorService _backend;

  @override
  Future<Set<String>> loadWishlist() async {
    final local = _storage
        .getStringList(LocalStorageService.wishlistKey)
        .toSet();
    try {
      final remote = await _backend.fetchWishlist();
      await persistLocal(remote);
      return remote;
    } catch (_) {
      return local;
    }
  }

  @override
  Future<void> persistLocal(Set<String> ids) {
    return _storage.setStringList(
      LocalStorageService.wishlistKey,
      ids.toList(),
    );
  }

  @override
  Future<void> syncRemote(Set<String> ids) {
    return _backend.syncWishlist(ids);
  }
}
