import 'profile_models.dart';

abstract class ProfileRepository {
  Future<ProfileSnapshot> getProfile();

  Future<ProfileSnapshot> refreshProfile();

  Future<void> upsertAddress(AppAddress address);

  Future<void> deleteAddress(String addressId);

  Future<void> setDefaultAddress(String addressId);
}
