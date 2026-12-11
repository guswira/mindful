import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../auth/domain/auth_state.dart';
import '../data/mindful_repositories.dart';
import '../domain/daily_intention.dart';
import '../domain/inner_weather.dart';
import '../domain/mood_checkin.dart';
import '../domain/weather_summary.dart';

// Hand-written providers — see SPEC.md Code generation.

/// Every mood check-in, newest first. All writes go through here.
class MoodCheckinsController extends AsyncNotifier<List<MoodCheckin>> {
  @override
  Future<List<MoodCheckin>> build() async {
    final repository = await ref.watch(moodCheckinRepositoryProvider.future);
    unawaited(_refreshFromSupabase(repository));
    return repository.getAll();
  }

  bool _refreshed = false;

  /// Pulls check-ins made on another device once per app run.
  Future<void> _refreshFromSupabase(MoodCheckinRepository repository) async {
    if (_refreshed) {
      return;
    }
    _refreshed = true;
    try {
      await repository.refresh();
      ref.invalidateSelf();
    } catch (error) {
      // Best-effort: the cache is still shown when Supabase is unreachable.
      debugPrint('Check-in refresh failed: $error');
    }
  }

  /// Records a check-in now.
  Future<void> checkIn({
    required InnerWeather weather,
    List<CheckinTag> tags = const [],
    String? note,
  }) async {
    // Invalidating mid-first-load would leave `future` hanging.
    await future;
    final repository = await ref.read(moodCheckinRepositoryProvider.future);
    final now = DateTime.now().toUtc();
    final trimmed = note?.trim();
    await repository.save(
      MoodCheckin(
        id: const Uuid().v4(),
        userId: ref.read(currentUserIdProvider),
        weather: weather,
        tags: tags,
        note: trimmed == null || trimmed.isEmpty ? null : trimmed,
        checkedAt: now,
        createdAt: now,
      ),
    );
    ref.invalidateSelf();
    await future;
  }

  /// Deletes [checkin]; throws when Supabase can't be reached.
  Future<void> delete(MoodCheckin checkin) async {
    await future;
    final repository = await ref.read(moodCheckinRepositoryProvider.future);
    await repository.delete(checkin.id);
    ref.invalidateSelf();
    await future;
  }
}

/// Every check-in, newest first.
final moodCheckinsProvider =
    AsyncNotifierProvider<MoodCheckinsController, List<MoodCheckin>>(
      MoodCheckinsController.new,
    );

/// Today's check-ins, oldest first — "Today's forecast". Empty while
/// loading.
final todayCheckinsProvider = Provider<List<MoodCheckin>>(
  (ref) => checkinsOn(
    ref.watch(moodCheckinsProvider).valueOrNull ?? const [],
    DateTime.now(),
  ),
);

/// Mon–Sun of this week with each day's dominant weather.
final weekWeatherProvider = Provider<List<DayWeather>>(
  (ref) => weekWeather(
    ref.watch(moodCheckinsProvider).valueOrNull ?? const [],
    DateTime.now(),
  ),
);

/// Today's word (null = not picked yet). All writes go through here.
class DailyIntentionController extends AsyncNotifier<DailyIntention?> {
  @override
  Future<DailyIntention?> build() async {
    final repository = await ref.watch(dailyIntentionRepositoryProvider.future);
    unawaited(_refreshFromSupabase(repository));
    return repository.get(dayKey(DateTime.now()));
  }

  bool _refreshed = false;

  Future<void> _refreshFromSupabase(DailyIntentionRepository repository) async {
    if (_refreshed) {
      return;
    }
    _refreshed = true;
    try {
      await repository.refresh();
      ref.invalidateSelf();
    } catch (error) {
      debugPrint('Intention refresh failed: $error');
    }
  }

  /// Sets (or changes) today's word; a new word clears the reflection.
  Future<void> setWord(String word) async {
    final repository = await ref.read(dailyIntentionRepositoryProvider.future);
    final current = await future;
    final now = DateTime.now();
    await repository.save(
      current?.copyWith(
            word: word,
            clearReflection: current.word != word,
            updatedAt: now.toUtc(),
          ) ??
          DailyIntention(
            userId: ref.read(currentUserIdProvider),
            day: dayKey(now),
            word: word,
            updatedAt: now.toUtc(),
          ),
    );
    ref.invalidateSelf();
    await future;
  }

  /// Sets tomorrow's word ahead of time (wind-down) — it becomes today's
  /// word at midnight.
  Future<void> setTomorrowWord(String word) async {
    await future;
    final repository = await ref.read(dailyIntentionRepositoryProvider.future);
    final now = DateTime.now();
    final day = dayKey(DateTime(now.year, now.month, now.day + 1));
    final existing = repository.get(day);
    await repository.save(
      existing?.copyWith(word: word, updatedAt: now.toUtc()) ??
          DailyIntention(
            userId: ref.read(currentUserIdProvider),
            day: day,
            word: word,
            updatedAt: now.toUtc(),
          ),
    );
    ref.invalidate(tomorrowIntentionProvider);
  }

  /// Answers "Did you live it?" for today's word. No-op without one.
  Future<void> reflect(IntentionReflection reflection) async {
    final current = await future;
    if (current == null) {
      return;
    }
    final repository = await ref.read(dailyIntentionRepositoryProvider.future);
    await repository.save(
      current.copyWith(
        reflection: reflection,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    ref.invalidateSelf();
    await future;
  }
}

/// Today's word.
final todayIntentionProvider =
    AsyncNotifierProvider<DailyIntentionController, DailyIntention?>(
      DailyIntentionController.new,
    );

/// Tomorrow's word if already picked (wind-down), else null.
final tomorrowIntentionProvider = FutureProvider<DailyIntention?>((ref) async {
  final repository = await ref.watch(dailyIntentionRepositoryProvider.future);
  final now = DateTime.now();
  return repository.get(dayKey(DateTime(now.year, now.month, now.day + 1)));
});
