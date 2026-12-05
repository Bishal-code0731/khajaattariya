import '../../../../core/backend/supabase/supabase_client.dart';
import '../../domain/models/rider_earning_model.dart';
import '../../domain/models/rider_model.dart';
import '../../domain/repositories/rider_repository.dart';

class SupabaseRiderRepository implements RiderRepository {
  const SupabaseRiderRepository();

  @override
  Future<RiderModel?> fetchProfile(String riderId) async {
    final data = await supabase
        .from('riders')
        .select('*, profiles(full_name, phone)')
        .eq('id', riderId)
        .maybeSingle();
    if (data == null) return null;
    return RiderModel.fromMap(data);
  }

  @override
  Future<bool> fetchOnlineStatus(String riderId) async {
    final data = await supabase
        .from('riders')
        .select('is_online')
        .eq('id', riderId)
        .maybeSingle();
    return data?['is_online'] as bool? ?? false;
  }

  @override
  Future<void> setOnline(String riderId, bool isOnline) async {
    final updated = await supabase
        .from('riders')
        .update({'is_online': isOnline})
        .eq('id', riderId)
        .select('id');
    if (updated.isEmpty) {
      throw Exception('Could not update your status. Please try again.');
    }
  }

  @override
  Future<List<RiderEarningModel>> fetchEarnings(String riderId) async {
    final data = await supabase
        .from('rider_earnings')
        .select()
        .eq('rider_id', riderId)
        .order('created_at', ascending: false);
    return (data as List)
        .map((m) => RiderEarningModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Map<String, double>> fetchEarningsSummary(String riderId) async {
    final data = await supabase
        .from('riders')
        .select('total_deliveries, total_earnings')
        .eq('id', riderId)
        .maybeSingle();
    return {
      'total_deliveries': (data?['total_deliveries'] as num?)?.toDouble() ?? 0,
      'total_earnings': (data?['total_earnings'] as num?)?.toDouble() ?? 0,
    };
  }

  @override
  Future<List<RiderModel>> fetchAllRiders() async {
    final data = await supabase
        .from('riders')
        .select('*, profiles(full_name, phone)')
        .order('created_at', ascending: false);
    return (data as List)
        .map((m) => RiderModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> approve(String riderId) async {
    final updated = await supabase
        .from('riders')
        .update({'is_approved': true, 'approval_note': null})
        .eq('id', riderId)
        .select('id');
    if (updated.isEmpty) {
      throw Exception('Could not approve rider. Please try again.');
    }
  }

  @override
  Future<void> reject(String riderId, String note) async {
    final updated = await supabase
        .from('riders')
        .update({'is_approved': false, 'approval_note': note})
        .eq('id', riderId)
        .select('id');
    if (updated.isEmpty) {
      throw Exception('Could not reject rider. Please try again.');
    }
  }

  @override
  Future<void> register({
    required String riderId,
    required String vehicleType,
    String? vehicleNumber,
  }) async {
    await supabase.from('riders').upsert({
      'id': riderId,
      'vehicle_type': vehicleType,
      'vehicle_number': vehicleNumber,
      'is_online': false,
      'is_approved': false,
    });
  }
}
