abstract class WishlistRepository {
  Future<Set<String>> loadWishlist();

  Future<void> persistLocal(Set<String> ids);

  Future<void> syncRemote(Set<String> ids);
}
