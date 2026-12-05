import '../models/address_model.dart';

abstract interface class AddressRepository {
  Stream<List<AddressModel>> watchAddresses(String userId);

  Future<String> addAddress({
    required String userId,
    required String label,
    required String fullAddress,
    String? landmark,
    double? latitude,
    double? longitude,
    required bool isDefault,
  });

  Future<bool> updateAddress({
    required String addressId,
    required String label,
    required String fullAddress,
    String? landmark,
    double? latitude,
    double? longitude,
    required bool isDefault,
  });

  Future<bool> markDefault(String addressId);

  Future<bool?> deleteAddress(String addressId);

  Future<String?> latestAddressId(String userId);

  Future<void> markDefaultUnchecked(String addressId);

  Future<void> unsetOtherDefaults(String userId, String keepId);
}
