import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/utils/app_logger.dart';
import '../data/supabase/supabase_address_repository.dart';
import '../domain/models/address_model.dart';
import '../domain/repositories/address_repository.dart';

part 'address_provider.g.dart';

final addressRepositoryProvider =
    Provider<AddressRepository>((ref) => SupabaseAddressRepository());

@Riverpod(keepAlive: true)
Stream<List<AddressModel>> addressList(Ref ref, String userId) {
  return ref.watch(addressRepositoryProvider).watchAddresses(userId);
}

/// Address mutations.
@Riverpod(keepAlive: true)
class AddressNotifier extends _$AddressNotifier {
  static const _tag = 'address';

  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  AddressRepository get _repo => ref.read(addressRepositoryProvider);

  Future<void> addAddress({
    required String userId,
    required String label,
    required String fullAddress,
    String? landmark,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) =>
      _guard('addAddress', () async {
        final insertedId = await _repo.addAddress(
          userId: userId,
          label: label,
          fullAddress: fullAddress,
          landmark: landmark,
          latitude: latitude,
          longitude: longitude,
          isDefault: isDefault,
        );
        if (isDefault) {
          await _repo.unsetOtherDefaults(userId, insertedId);
        }
      });

  Future<void> updateAddress({
    required String addressId,
    required String userId,
    required String label,
    required String fullAddress,
    String? landmark,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) =>
      _guard('updateAddress', () async {
        final updated = await _repo.updateAddress(
          addressId: addressId,
          label: label,
          fullAddress: fullAddress,
          landmark: landmark,
          latitude: latitude,
          longitude: longitude,
          isDefault: isDefault,
        );
        if (!updated) {
          throw StateError('address not updated (missing or not owned)');
        }
        if (isDefault) await _repo.unsetOtherDefaults(userId, addressId);
      });

  Future<void> setDefault({
    required String addressId,
    required String userId,
  }) =>
      _guard('setDefault', () async {
        final updated = await _repo.markDefault(addressId);
        if (!updated) {
          throw StateError('address not updated (missing or not owned)');
        }
        await _repo.unsetOtherDefaults(userId, addressId);
      });

  Future<void> deleteAddress(String addressId, String userId) =>
      _guard('deleteAddress', () async {
        final wasDefault = await _repo.deleteAddress(addressId);
        if (wasDefault == null) {
          throw StateError('address not deleted (missing or not owned)');
        }
        if (wasDefault) {
          final remainingId = await _repo.latestAddressId(userId);
          if (remainingId != null) {
            await _repo.markDefaultUnchecked(remainingId);
          }
        }
      });

  Future<void> _guard(String action, Future<void> Function() body) async {
    state = const AsyncValue.loading();
    try {
      await body();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      AppLogger.warning(_tag, '$action failed: $e');
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}
