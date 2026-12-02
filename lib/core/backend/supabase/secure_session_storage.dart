import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage({
    required this.sessionKey,
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  final String sessionKey;
  final FlutterSecureStorage _storage;

  static String keyFor(String supabaseUrl) =>
      'sb-${Uri.parse(supabaseUrl).host.split('.').first}-auth-token';

  @override
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(sessionKey);
    if (legacy == null) return;
    if (!await _storage.containsKey(key: sessionKey)) {
      await _storage.write(key: sessionKey, value: legacy);
    }
    await prefs.remove(sessionKey);
  }

  @override
  Future<bool> hasAccessToken() => _storage.containsKey(key: sessionKey);

  @override
  Future<String?> accessToken() => _storage.read(key: sessionKey);

  @override
  Future<void> removePersistedSession() => _storage.delete(key: sessionKey);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: sessionKey, value: persistSessionString);
}
