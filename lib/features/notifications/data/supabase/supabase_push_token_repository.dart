import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/push_token_repository.dart';

class SupabasePushTokenRepository implements PushTokenRepository {
  const SupabasePushTokenRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> saveToken(String userId, String token) =>
      _client.from('profiles').update({'fcm_token': token}).eq('id', userId);

  @override
  Future<void> clearToken(String userId, String token) => _client
      .from('profiles')
      .update({'fcm_token': null})
      .eq('id', userId)
      .eq('fcm_token', token);
}
