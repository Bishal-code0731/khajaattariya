import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/s.dart';
import '../../../core/backend/supabase/supabase_client.dart';
import '../domain/models/delivery_position_model.dart';

part 'tracking_provider.g.dart';

/// Latest known rider position for one order.
@riverpod
Stream<DeliveryPositionModel?> orderPosition(Ref ref, String orderId) {
  return supabase
      .from('delivery_tracking')
      .stream(primaryKey: ['id'])
      .eq('order_id', orderId)
      .order('recorded_at', ascending: false)
      .limit(1)
      .map((rows) =>
          rows.isEmpty ? null : DeliveryPositionModel.fromMap(rows.first));
}

const riderLocationMinGap = Duration(seconds: 20);

bool shouldSendRiderLocation(DateTime? lastSent, DateTime now) =>
    lastSent == null || now.difference(lastSent) >= riderLocationMinGap;

LocationSettings riderLocationSettings(
    {required TargetPlatform platform,
    required bool isWeb,
    required S strings}) {
  if (!isWeb && platform == TargetPlatform.android) {
    return AndroidSettings(
      accuracy: LocationAccuracy.high,
      intervalDuration: riderLocationMinGap,
      foregroundNotificationConfig: ForegroundNotificationConfig(
        notificationTitle: strings.rider.sharingLocationTitle,
        notificationText: strings.rider.sharingLocationText,
        notificationChannelName: strings.rider.sharingLocationChannel,
        enableWakeLock: true,
        setOngoing: true,
      ),
    );
  }
  return const LocationSettings(
      accuracy: LocationAccuracy.high, distanceFilter: 10);
}

@Riverpod(keepAlive: true)
class RiderLocationBroadcaster extends _$RiderLocationBroadcaster {
  StreamSubscription<Position>? _sub;
  DateTime? _lastSent;

  @override
  bool build() {
    ref.onDispose(() => _sub?.cancel());
    return false;
  }

  Future<void> start({required String orderId, required String riderId}) async {
    if (state) return;
    final hasPermission = await _ensurePermission();
    if (!hasPermission) return;

    state = true;
    _lastSent = null;
    final language = ref.read(languageNotifierProvider);
    _sub = Geolocator.getPositionStream(
      locationSettings: riderLocationSettings(
        platform: defaultTargetPlatform,
        isWeb: kIsWeb,
        strings: language == AppLanguage.ne ? S.ne : S.en,
      ),
    ).listen(
      (position) =>
          _send(orderId: orderId, riderId: riderId, position: position),
      onError: (_) {},
    );
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    state = false;
  }

  Future<bool> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<void> _send(
      {required String orderId,
      required String riderId,
      required Position position}) async {
    final now = DateTime.now();
    if (!shouldSendRiderLocation(_lastSent, now)) return;
    _lastSent = now;
    try {
      await supabase.from('delivery_tracking').insert({
        'order_id': orderId,
        'rider_id': riderId,
        'lat': position.latitude,
        'lng': position.longitude,
      });
    } catch (_) {}
  }
}
