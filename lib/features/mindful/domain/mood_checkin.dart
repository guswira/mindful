import '../../../shared/models/sync_status.dart';
import 'inner_weather.dart';

/// One inner-weather check-in. Hand-written rather than Freezed — see
/// SPEC.md Code generation. Serializes to the `mood_checkins` row shape.
class MoodCheckin {
  const MoodCheckin({
    required this.id,
    required this.userId,
    required this.weather,
    required this.checkedAt,
    required this.createdAt,
    this.tags = const [],
    this.note,
    this.syncStatus = SyncStatus.synced,
  });

  /// Reads a `mood_checkins` row (or its Hive copy). Throws on an unknown
  /// weather, so the caller can skip the row.
  factory MoodCheckin.fromJson(Map<String, dynamic> json) {
    final weather = InnerWeather.fromJson(json['weather'] as String?);
    if (weather == null) {
      throw FormatException('Unknown weather: ${json['weather']}');
    }
    final note = json['note'] as String?;
    return MoodCheckin(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      weather: weather,
      tags: [
        for (final value in (json['tags'] as List<dynamic>?) ?? const [])
          ?CheckinTag.fromJson('$value'),
      ],
      note: note == null || note.isEmpty ? null : note,
      checkedAt: DateTime.parse(json['checked_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      syncStatus: json['sync_status'] == SyncStatus.pending.name
          ? SyncStatus.pending
          : SyncStatus.synced,
    );
  }

  final String id;
  final String userId;
  final InnerWeather weather;
  final List<CheckinTag> tags;
  final String? note;

  /// UTC — convert with `toLocal()` before grouping by day.
  final DateTime checkedAt;
  final DateTime createdAt;
  final SyncStatus syncStatus;

  /// A copy with a different [syncStatus].
  MoodCheckin withSyncStatus(SyncStatus status) => MoodCheckin(
    id: id,
    userId: userId,
    weather: weather,
    tags: tags,
    note: note,
    checkedAt: checkedAt,
    createdAt: createdAt,
    syncStatus: status,
  );

  /// The `mood_checkins` row shape.
  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'weather': weather.json,
    'tags': [for (final tag in tags) tag.json],
    'note': note,
    'checked_at': checkedAt.toUtc().toIso8601String(),
    'created_at': createdAt.toUtc().toIso8601String(),
    'sync_status': syncStatus.name,
  };
}
