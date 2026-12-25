import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:khaja_attariya/core/backend/supabase/secure_session_storage.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/features/tracking/application/tracking_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SecureSessionStorage', () {
    const key = 'sb-abcd-auth-token';

    test('builds the same key Supabase uses', () {
      expect(SecureSessionStorage.keyFor('https://abcd.supabase.co'), key);
    });

    test('moves an existing plain session into secure storage', () async {
      SharedPreferences.setMockInitialValues({key: '{"session":1}'});
      FlutterSecureStorage.setMockInitialValues({});
      final storage = SecureSessionStorage(sessionKey: key);
      await storage.initialize();

      expect(await storage.accessToken(), '{"session":1}');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(key), isFalse);
    });

    test('stores, reads and removes the session', () async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final storage = SecureSessionStorage(sessionKey: key);
      await storage.initialize();

      expect(await storage.hasAccessToken(), isFalse);
      await storage.persistSession('s');
      expect(await storage.hasAccessToken(), isTrue);
      await storage.removePersistedSession();
      expect(await storage.accessToken(), isNull);
    });
  });

  group('rider location', () {
    test('sends at most once every 20 seconds', () {
      final t = DateTime(2026, 12, 3, 12);
      expect(shouldSendRiderLocation(null, t), isTrue);
      expect(shouldSendRiderLocation(t, t.add(const Duration(seconds: 5))),
          isFalse);
      expect(shouldSendRiderLocation(t, t.add(const Duration(seconds: 20))),
          isTrue);
    });

    test('Android keeps sharing in the background with a notification', () {
      final settings = riderLocationSettings(
          platform: TargetPlatform.android, isWeb: false, strings: S.ne);
      expect(settings, isA<AndroidSettings>());
      final config = (settings as AndroidSettings).foregroundNotificationConfig;
      expect(config, isNotNull);
      expect(config!.notificationTitle, S.ne.rider.sharingLocationTitle);
      expect(config.setOngoing, isTrue);
    });

    test('other platforms use plain foreground location', () {
      final settings = riderLocationSettings(
          platform: TargetPlatform.iOS, isWeb: false, strings: S.en);
      expect(settings, isNot(isA<AndroidSettings>()));
    });
  });
}
