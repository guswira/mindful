import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/sync_status.dart';
import '../domain/spending_mood.dart';

/// Reads and writes `spending_moods` in Supabase (RLS-scoped; rows go when
/// their money entry is deleted — on delete cascade).
class SupabaseSpendingMoodDatasource {
  SupabaseSpendingMoodDatasource({SupabaseClient? client})
    : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  static const String table = 'spending_moods';

  Future<List<SpendingMood>> getAll() async => [
    for (final row in await _client.from(table).select())
      SpendingMood.fromJson(row),
  ];

  Future<void> save(SpendingMood mood) async =>
      _client.from(table).upsert(mood.toJson());

  Future<void> delete(String entryId) async =>
      _client.from(table).delete().eq('entry_id', entryId);
}

/// Spending moods cached in Hive (keyed by entry id) and synced to
/// Supabase — optimistic like money entries: a failed save stays
/// [SyncStatus.pending] for `SyncService` to retry.
class SpendingMoodRepository {
  SpendingMoodRepository({
    required Box<dynamic> box,
    SupabaseSpendingMoodDatasource? datasource,
  }) : _box = box,
       _datasource = datasource ?? SupabaseSpendingMoodDatasource();

  /// Account box — cleared on sign-out.
  static const String boxName = 'spending_moods';

  final Box<dynamic> _box;
  final SupabaseSpendingMoodDatasource _datasource;

  /// Every cached mood by entry id.
  Map<String, SpendingMood> getAll() {
    final moods = <String, SpendingMood>{};
    for (final value in _box.values) {
      try {
        final mood = SpendingMood.fromJson(
          jsonDecode(jsonEncode(value)) as Map<String, dynamic>,
        );
        moods[mood.entryId] = mood;
      } catch (error) {
        debugPrint('Skipping unreadable spending mood: $error');
      }
    }
    return moods;
  }

  /// Saves [mood], or deletes the entry's mood when nothing is tagged.
  Future<void> save(SpendingMood mood) async {
    if (mood.isEmpty) {
      await _box.delete(mood.entryId);
      try {
        await _datasource.delete(mood.entryId);
      } catch (error) {
        debugPrint('Spending mood delete failed: $error');
      }
      return;
    }
    await _box.put(mood.entryId, mood.toJson());
    try {
      await _datasource.save(mood);
    } catch (error) {
      // Also lands here while its money entry hasn't reached Supabase yet
      // (foreign key) — the retry runs after money entries sync.
      debugPrint('Spending mood sync failed, will retry: $error');
      await _box.put(
        mood.entryId,
        mood.withSyncStatus(SyncStatus.pending).toJson(),
      );
    }
  }

  /// Retries every mood still marked [SyncStatus.pending].
  Future<void> retryPending() async {
    for (final mood in getAll().values) {
      if (mood.syncStatus == SyncStatus.pending) {
        await save(mood.withSyncStatus(SyncStatus.synced));
      }
    }
  }

  /// Replaces the cache with Supabase's copy, keeping unsynced moods and
  /// any saved while the fetch was in flight.
  Future<void> refresh() async {
    final fetchStarted = DateTime.now().toUtc();
    final remote = await _datasource.getAll();
    final keep = [
      for (final mood in getAll().values)
        if (mood.syncStatus == SyncStatus.pending ||
            !mood.updatedAt.isBefore(fetchStarted))
          mood,
    ];
    await _box.clear();
    for (final mood in [...remote, ...keep]) {
      await _box.put(mood.entryId, mood.toJson());
    }
  }
}

// Hand-written providers — see SPEC.md Code generation.

/// The Hive box caching spending moods.
final spendingMoodsBoxProvider = FutureProvider<Box<dynamic>>(
  (ref) => Hive.openBox<dynamic>(SpendingMoodRepository.boxName),
);

/// The app-wide [SpendingMoodRepository].
final spendingMoodRepositoryProvider = FutureProvider<SpendingMoodRepository>(
  (ref) async => SpendingMoodRepository(
    box: await ref.watch(spendingMoodsBoxProvider.future),
  ),
);

/// Every spending mood by entry id; invalidate after a save.
final spendingMoodsProvider = FutureProvider<Map<String, SpendingMood>>(
  (ref) async =>
      (await ref.watch(spendingMoodRepositoryProvider.future)).getAll(),
);
