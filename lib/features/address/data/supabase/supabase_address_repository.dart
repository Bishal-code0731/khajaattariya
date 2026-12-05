import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/address_model.dart';
import '../../domain/repositories/address_repository.dart';

class SupabaseAddressRepository implements AddressRepository {
  @override
  Stream<List<AddressModel>> watchAddresses(String userId) {
    return supabase
        .from('addresses')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('is_default', ascending: false)
        .map((data) => data.map((m) => AddressModel.fromMap(m)).toList());
  }

  @override
  Future<String> addAddress({
    required String userId,
    required String label,
    required String fullAddress,
    String? landmark,
    double? latitude,
    double? longitude,
    required bool isDefault,
  }) async {
    final inserted = await supabase
        .from('addresses')
        .insert({
          'user_id': userId,
          'label': label,
          'full_address': fullAddress,
          'landmark': landmark,
          'latitude': latitude,
          'longitude': longitude,
          'is_default': isDefault,
        })
        .select('id')
        .single();
    return inserted['id'] as String;
  }

  @override
  Future<bool> updateAddress({
    required String addressId,
    required String label,
    required String fullAddress,
    String? landmark,
    double? latitude,
    double? longitude,
    required bool isDefault,
  }) async {
    final updated = await supabase
        .from('addresses')
        .update({
          'label': label,
          'full_address': fullAddress,
          'landmark': landmark,
          'latitude': latitude,
          'longitude': longitude,
          'is_default': isDefault,
        })
        .eq('id', addressId)
        .select('id');
    return updated.isNotEmpty;
  }

  @override
  Future<bool> markDefault(String addressId) async {
    final updated = await supabase
        .from('addresses')
        .update({'is_default': true})
        .eq('id', addressId)
        .select('id');
    return updated.isNotEmpty;
  }

  @override
  Future<bool?> deleteAddress(String addressId) async {
    final deleted = await supabase
        .from('addresses')
        .delete()
        .eq('id', addressId)
        .select('is_default');
    if (deleted.isEmpty) return null;
    return deleted.first['is_default'] as bool? ?? false;
  }

  @override
  Future<String?> latestAddressId(String userId) async {
    final remaining = await supabase
        .from('addresses')
        .select('id')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(1);
    if (remaining.isEmpty) return null;
    return remaining.first['id'] as String;
  }

  @override
  Future<void> markDefaultUnchecked(String addressId) async {
    await supabase
        .from('addresses')
        .update({'is_default': true}).eq('id', addressId);
  }

  @override
  Future<void> unsetOtherDefaults(String userId, String keepId) async {
    await supabase
        .from('addresses')
        .update({'is_default': false})
        .eq('user_id', userId)
        .neq('id', keepId);
  }
}
