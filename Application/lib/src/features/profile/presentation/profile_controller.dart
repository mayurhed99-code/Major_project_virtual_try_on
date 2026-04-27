import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/errors/app_failure.dart';
import '../domain/profile_models.dart';

class ProfileController extends AsyncNotifier<ProfileSnapshot> {
  @override
  Future<ProfileSnapshot> build() {
    return ref.read(profileRepositoryProvider).getProfile();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(profileRepositoryProvider).refreshProfile(),
    );
  }

  Future<void> saveAddress(AppAddress address) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final normalized = address.isDefault
        ? current.addresses
              .map((item) => item.copyWith(isDefault: false))
              .toList()
        : [...current.addresses];
    final index = normalized.indexWhere((item) => item.id == address.id);
    if (index == -1) {
      normalized.add(address);
    } else {
      normalized[index] = address;
    }
    state = AsyncData(current.copyWith(addresses: normalized));
    try {
      await ref.read(profileRepositoryProvider).upsertAddress(address);
      ref.read(syncStatusProvider.notifier).markSynced('profile');
      await refresh();
    } on AppFailure catch (error) {
      ref
          .read(syncStatusProvider.notifier)
          .markQueued('profile', error.message);
    }
  }

  Future<void> deleteAddress(String addressId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        addresses: current.addresses
            .where((item) => item.id != addressId)
            .toList(),
      ),
    );
    try {
      await ref.read(profileRepositoryProvider).deleteAddress(addressId);
      ref.read(syncStatusProvider.notifier).markSynced('profile');
      await refresh();
    } on AppFailure catch (error) {
      ref
          .read(syncStatusProvider.notifier)
          .markQueued('profile', error.message);
    }
  }

  Future<void> setDefaultAddress(String addressId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        addresses: current.addresses
            .map((item) => item.copyWith(isDefault: item.id == addressId))
            .toList(),
      ),
    );
    try {
      await ref.read(profileRepositoryProvider).setDefaultAddress(addressId);
      ref.read(syncStatusProvider.notifier).markSynced('profile');
      await refresh();
    } on AppFailure catch (error) {
      ref
          .read(syncStatusProvider.notifier)
          .markQueued('profile', error.message);
    }
  }
}
