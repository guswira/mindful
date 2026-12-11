import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../domain/daily_intention.dart';
import '../domain/mood_checkin.dart';

/// Reads and writes mood check-ins and daily intentions in Supabase. See
/// supabase/schema.sql.
class SupabaseMindfulDatasource {
  SupabaseMindfulDatasource({SupabaseClient? client})
    : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  // Resolved lazily so constructing this doesn't need Supabase.initialize()
  // (widget tests).
  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  /// Every check-in of the signed-in user (RLS-scoped).
  Future<List<MoodCheckin>> getCheckins() async {
    final rows = await _client
        .from(SupabaseConstants.moodCheckinsTable)
        .select()
        .order('checked_at', ascending: false);
    return [for (final row in rows) MoodCheckin.fromJson(row)];
  }

  /// Upserts, so a retried write whose response was lost can't fail on a
  /// duplicate id.
  Future<void> saveCheckin(MoodCheckin checkin) async {
    await _client
        .from(SupabaseConstants.moodCheckinsTable)
        .upsert(checkin.toJson());
  }

  Future<void> deleteCheckin(String id) async {
    await _client
        .from(SupabaseConstants.moodCheckinsTable)
        .delete()
        .eq('id', id);
  }

  /// Every intention of the signed-in user (RLS-scoped).
  Future<List<DailyIntention>> getIntentions() async {
    final rows = await _client
        .from(SupabaseConstants.dailyIntentionsTable)
        .select();
    return [for (final row in rows) DailyIntention.fromJson(row)];
  }

  /// Upserts on (user_id, day) — one word per day.
  Future<void> saveIntention(DailyIntention intention) async {
    await _client
        .from(SupabaseConstants.dailyIntentionsTable)
        .upsert(intention.toJson(), onConflict: 'user_id,day');
  }
}
