import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import '../../../shared/models/sync_status.dart';
import '../domain/daily_intention.dart';
import '../domain/mood_checkin.dart';
import 'supabase_mindful_datasource.dart';

/// Mood check-ins, cached in Hive and synced to Supabase. Writes go to the
/// cache first; one that fails to reach Supabase stays cached as
/// [SyncStatus.pending] and is retried by `SyncService`.
class MoodCheckinRepository {
  MoodCheckinRepository({
    required Box<dynamic> box,
    SupabaseMindfulDatasource? datasource,
  }) : _box = box,
       _datasource = datasource ?? SupabaseMindfulDatasource();

  /// Account box — cleared on sign-out.
  static const String boxName = 'mood_checkins';

  final Box<dynamic> _box;
  final SupabaseMindfulDatasource _datasource;

  /// Every cached check-in, newest first. Skips unreadable rows instead
  /// of letting one hide the rest.
  List<MoodCheckin> getAll() {
    final checkins = <MoodCheckin>[];
    for (final value in _box.values) {
      try {
        checkins.add(MoodCheckin.fromJson(_asJsonMap(value)));
      } catch (error) {
        debugPrint('Skipping unreadable cached check-in: $error');
      }
    }
    checkins.sort((a, b) => b.checkedAt.compareTo(a.checkedAt));
    return checkins;
  }

  /// Caches [checkin], then saves it to Supabase.
  Future<void> save(MoodCheckin checkin) async {
    await _box.put(checkin.id, checkin.toJson());
    try {
      await _datasource.saveCheckin(checkin);
    } catch (error) {
      debugPrint('Check-in sync failed, will retry: $error');
      await _box.put(
        checkin.id,
        checkin.withSyncStatus(SyncStatus.pending).toJson(),
      );
    }
  }

  /// Deletes from Supabase first, then the cache — a failure throws and
  /// changes nothing.
  Future<void> delete(String id) async {
    await _datasource.deleteCheckin(id);
    await _box.delete(id);
  }

  /// Retries every check-in still marked [SyncStatus.pending].
  Future<void> retryPending() async {
    for (final checkin in getAll()) {
      if (checkin.syncStatus == SyncStatus.pending) {
        await save(checkin.withSyncStatus(SyncStatus.synced));
      }
    }
  }

  /// Replaces the cache with Supabase's copy, keeping unsynced check-ins
  /// and any saved while the fetch was in flight (not in its snapshot).
  Future<void> refresh() async {
    final fetchStarted = DateTime.now().toUtc();
    final remote = await _datasource.getCheckins();
    final pending = [
      for (final checkin in getAll())
        if (checkin.syncStatus == SyncStatus.pending ||
            !checkin.createdAt.isBefore(fetchStarted))
          checkin,
    ];
    await _box.clear();
    for (final checkin in [...remote, ...pending]) {
      await _box.put(checkin.id, checkin.toJson());
    }
  }
}

/// Daily intentions (today's word), cached in Hive keyed by day and synced
/// to Supabase the same way as [MoodCheckinRepository].
class DailyIntentionRepository {
  DailyIntentionRepository({
    required Box<dynamic> box,
    SupabaseMindfulDatasource? datasource,
  }) : _box = box,
       _datasource = datasource ?? SupabaseMindfulDatasource();

  /// Account box — cleared on sign-out.
  static const String boxName = 'daily_intentions';

  final Box<dynamic> _box;
  final SupabaseMindfulDatasource _datasource;

  /// The intention for [day] (`yyyy-MM-dd`), or null.
  DailyIntention? get(String day) {
    final value = _box.get(day);
    if (value == null) {
      return null;
    }
    try {
      return DailyIntention.fromJson(_asJsonMap(value));
    } catch (error) {
      debugPrint('Skipping unreadable cached intention: $error');
      return null;
    }
  }

  /// Caches [intention] (replacing that day's), then saves it to Supabase.
  Future<void> save(DailyIntention intention) async {
    await _box.put(intention.day, intention.toJson());
    try {
      await _datasource.saveIntention(intention);
    } catch (error) {
      debugPrint('Intention sync failed, will retry: $error');
      await _box.put(
        intention.day,
        intention.copyWith(syncStatus: SyncStatus.pending).toJson(),
      );
    }
  }

  /// Retries every intention still marked [SyncStatus.pending].
  Future<void> retryPending() async {
    for (final intention in _all()) {
      if (intention.syncStatus == SyncStatus.pending) {
        await save(intention.copyWith(syncStatus: SyncStatus.synced));
      }
    }
  }

  /// Replaces the cache with Supabase's copy; an unsynced local day, or one
  /// saved while the fetch was in flight, wins over the remote one.
  Future<void> refresh() async {
    final fetchStarted = DateTime.now().toUtc();
    final remote = await _datasource.getIntentions();
    final pending = [
      for (final intention in _all())
        if (intention.syncStatus == SyncStatus.pending ||
            !intention.updatedAt.isBefore(fetchStarted))
          intention,
    ];
    await _box.clear();
    for (final intention in [...remote, ...pending]) {
      await _box.put(intention.day, intention.toJson());
    }
  }

  List<DailyIntention> _all() => [for (final key in _box.keys) ?get('$key')];
}

// Hive hands back loosely typed maps; a JSON round trip restores
// Map<String, dynamic>.
Map<String, dynamic> _asJsonMap(Object value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

// Hand-written providers — see SPEC.md Code generation.

/// The Hive box caching mood check-ins, keyed by id.
final moodCheckinsBoxProvider = FutureProvider<Box<dynamic>>(
  (ref) => Hive.openBox<dynamic>(MoodCheckinRepository.boxName),
);

/// The Hive box caching daily intentions, keyed by day.
final dailyIntentionsBoxProvider = FutureProvider<Box<dynamic>>(
  (ref) => Hive.openBox<dynamic>(DailyIntentionRepository.boxName),
);

/// The app-wide [MoodCheckinRepository].
final moodCheckinRepositoryProvider = FutureProvider<MoodCheckinRepository>(
  (ref) async => MoodCheckinRepository(
    box: await ref.watch(moodCheckinsBoxProvider.future),
  ),
);

/// The app-wide [DailyIntentionRepository].
final dailyIntentionRepositoryProvider =
    FutureProvider<DailyIntentionRepository>(
      (ref) async => DailyIntentionRepository(
        box: await ref.watch(dailyIntentionsBoxProvider.future),
      ),
    );
