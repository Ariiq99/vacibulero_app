import 'package:supabase_flutter/supabase_flutter.dart';

/// Saves each account's words and progress to the Supabase table `user_data`
/// (see supabase_schema.sql). Every call fails soft, so the app keeps working
/// offline and syncs the next time a save succeeds.
class CloudStore {
  SupabaseClient get _client => Supabase.instance.client;

  Future<Map<String, dynamic>?> fetch(String userId) async {
    try {
      final row = await _client
          .from('user_data')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      return row;
    } catch (_) {
      return null;
    }
  }

  Future<void> push(String userId, Map<String, dynamic> columns) async {
    try {
      await _client.from('user_data').upsert({
        'user_id': userId,
        ...columns,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {
      // ignore: sync again on the next save
    }
  }
}
