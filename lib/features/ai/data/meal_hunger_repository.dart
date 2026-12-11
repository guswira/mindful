import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/meal_hunger.dart';

/// Reads and writes `meal_hunger` — one row per saved scan that was asked
/// about (on delete cascade with the scan). Supabase-only, like scans.
class MealHungerRepository {
  MealHungerRepository({SupabaseClient? client}) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  static const String table = 'meal_hunger';

  /// Every answer by scan id.
  Future<Map<String, MealHunger>> getAll() async => {
    for (final row in await _client.from(table).select())
      if (MealHunger.fromJson(row['hunger'] as String?) case final hunger?)
        row['scan_id'] as String: hunger,
  };

  Future<void> save({
    required String scanId,
    required String userId,
    required MealHunger hunger,
  }) async => _client.from(table).upsert({
    'scan_id': scanId,
    'user_id': userId,
    'hunger': hunger.json,
  });
}

// Hand-written providers — see SPEC.md Code generation.

/// The app-wide [MealHungerRepository].
final mealHungerRepositoryProvider = Provider<MealHungerRepository>(
  (ref) => MealHungerRepository(),
);

/// Hunger answers by scan id; empty when Supabase can't be reached.
final mealHungerProvider = FutureProvider<Map<String, MealHunger>>((ref) async {
  try {
    return await ref
        .watch(mealHungerRepositoryProvider)
        .getAll()
        .timeout(const Duration(seconds: 10));
  } catch (error) {
    debugPrint('Meal hunger unavailable: $error');
    return const {};
  }
});
