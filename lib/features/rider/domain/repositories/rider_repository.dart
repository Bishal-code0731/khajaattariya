import '../models/rider_earning_model.dart';
import '../models/rider_model.dart';

abstract class RiderRepository {
  Future<RiderModel?> fetchProfile(String riderId);

  Future<bool> fetchOnlineStatus(String riderId);

  Future<void> setOnline(String riderId, bool isOnline);

  Future<List<RiderEarningModel>> fetchEarnings(String riderId);

  Future<Map<String, double>> fetchEarningsSummary(String riderId);

  Future<List<RiderModel>> fetchAllRiders();

  Future<void> approve(String riderId);

  Future<void> reject(String riderId, String note);

  Future<void> register({
    required String riderId,
    required String vehicleType,
    String? vehicleNumber,
  });
}
