import '../../../shared/models/sync_status.dart';

/// How the day went against its word, answered in the evening.
enum IntentionReflection {
  lived('lived'),
  partly('partly'),
  notToday('not_today');

  const IntentionReflection(this.json);

  /// The value stored in `daily_intentions.reflection`.
  final String json;

  /// Null for null or an unknown value.
  static IntentionReflection? fromJson(String? value) {
    for (final reflection in values) {
      if (reflection.json == value) {
        return reflection;
      }
    }
    return null;
  }
}

/// Today's word — one per local day. Hand-written rather than Freezed — see
/// SPEC.md Code generation. Serializes to the `daily_intentions` row shape.
class DailyIntention {
  const DailyIntention({
    required this.userId,
    required this.day,
    required this.word,
    required this.updatedAt,
    this.reflection,
    this.syncStatus = SyncStatus.synced,
  });

  /// Reads a `daily_intentions` row (or its Hive copy).
  factory DailyIntention.fromJson(Map<String, dynamic> json) => DailyIntention(
    userId: json['user_id'] as String,
    day: json['day'] as String,
    word: json['word'] as String,
    reflection: IntentionReflection.fromJson(json['reflection'] as String?),
    updatedAt: DateTime.parse(json['updated_at'] as String),
    syncStatus: json['sync_status'] == SyncStatus.pending.name
        ? SyncStatus.pending
        : SyncStatus.synced,
  );

  /// Longest word or phrase the sheet accepts.
  static const int maxLength = 24;

  final String userId;

  /// The local date, `yyyy-MM-dd` (see [dayKey]) — also the Hive key.
  final String day;
  final String word;
  final IntentionReflection? reflection;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  /// A copy with the given fields replaced.
  DailyIntention copyWith({
    String? word,
    IntentionReflection? reflection,
    bool clearReflection = false,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) => DailyIntention(
    userId: userId,
    day: day,
    word: word ?? this.word,
    reflection: clearReflection ? null : reflection ?? this.reflection,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );

  /// The `daily_intentions` row shape.
  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'day': day,
    'word': word,
    'reflection': reflection?.json,
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'sync_status': syncStatus.name,
  };
}

/// [date]'s local day as `yyyy-MM-dd` — the key of its [DailyIntention].
String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// What the Home pill shows for today's word.
enum IntentionPhase {
  /// No word yet — invite one.
  unset,

  /// Word picked; the day is still going.
  set,

  /// Evening and not yet reflected — ask "Did you live it?".
  reflect,

  /// Reflected on; nothing left to do today.
  done,
}

/// When the pill starts asking about the day.
const int intentionEveningHour = 17;

/// The pill's phase for [intention] (today's, or null) at [now].
IntentionPhase intentionPhase(DailyIntention? intention, DateTime now) =>
    switch (intention) {
      null => IntentionPhase.unset,
      DailyIntention(reflection: _?) => IntentionPhase.done,
      _ when now.hour >= intentionEveningHour => IntentionPhase.reflect,
      _ => IntentionPhase.set,
    };
