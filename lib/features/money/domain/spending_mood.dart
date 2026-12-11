import '../../../shared/models/sync_status.dart';
import '../../mindful/domain/inner_weather.dart';
import 'entry_type.dart';
import 'money_entry.dart';

/// Was it needed? Optional, on spending only.
enum SpendingNeed {
  need('need'),
  want('want'),
  impulse('impulse');

  const SpendingNeed(this.json);

  /// The value stored in `spending_moods.need`.
  final String json;

  /// Null for null or an unknown value.
  static SpendingNeed? fromJson(String? value) {
    for (final need in values) {
      if (need.json == value) return need;
    }
    return null;
  }
}

/// How a spending entry felt — need / want / impulse and the inner weather
/// at the time. Kept beside [MoneyEntry] (keyed by its id) rather than on
/// it, since the Freezed model can't be regenerated (SPEC.md Code
/// generation). Hand-written.
class SpendingMood {
  const SpendingMood({
    required this.entryId,
    required this.userId,
    required this.updatedAt,
    this.need,
    this.weather,
    this.syncStatus = SyncStatus.synced,
  });

  /// Reads a `spending_moods` row (or its Hive copy).
  factory SpendingMood.fromJson(Map<String, dynamic> json) => SpendingMood(
    entryId: json['entry_id'] as String,
    userId: json['user_id'] as String,
    need: SpendingNeed.fromJson(json['need'] as String?),
    weather: InnerWeather.fromJson(json['weather'] as String?),
    updatedAt: DateTime.parse(json['updated_at'] as String),
    syncStatus: json['sync_status'] == SyncStatus.pending.name
        ? SyncStatus.pending
        : SyncStatus.synced,
  );

  final String entryId;
  final String userId;
  final SpendingNeed? need;
  final InnerWeather? weather;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  /// Whether nothing is tagged — then the row is deleted instead.
  bool get isEmpty => need == null && weather == null;

  /// A copy with a different [syncStatus].
  SpendingMood withSyncStatus(SyncStatus status) => SpendingMood(
    entryId: entryId,
    userId: userId,
    need: need,
    weather: weather,
    updatedAt: updatedAt,
    syncStatus: status,
  );

  /// The `spending_moods` row shape.
  Map<String, dynamic> toJson() => {
    'entry_id': entryId,
    'user_id': userId,
    'need': need?.json,
    'weather': weather?.json,
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'sync_status': syncStatus.name,
  };
}

/// One month of tagged spending: totals per [SpendingNeed], and the
/// weather impulse buys came with most (≥ 2 tagged), if any.
typedef MindfulSpending = ({
  Map<SpendingNeed, double> byNeed,
  InnerWeather? impulseWeather,
});

/// [entries]' tagged spending — null when none of it is tagged.
MindfulSpending? mindfulSpending(
  List<MoneyEntry> entries,
  Map<String, SpendingMood> moods,
) {
  final byNeed = <SpendingNeed, double>{};
  final impulseWeather = <InnerWeather, int>{};
  for (final entry in entries) {
    final mood = moods[entry.id];
    if (entry.type != EntryType.spending || mood == null) continue;
    if (mood.need case final need?) {
      byNeed.update(
        need,
        (sum) => sum + entry.amount,
        ifAbsent: () => entry.amount,
      );
      if (need == SpendingNeed.impulse && mood.weather != null) {
        impulseWeather.update(mood.weather!, (n) => n + 1, ifAbsent: () => 1);
      }
    }
  }
  if (byNeed.isEmpty) return null;
  final top = impulseWeather.entries.fold<MapEntry<InnerWeather, int>?>(
    null,
    (best, e) => best == null || e.value > best.value ? e : best,
  );
  return (
    byNeed: byNeed,
    impulseWeather: top != null && top.value >= 2 ? top.key : null,
  );
}
