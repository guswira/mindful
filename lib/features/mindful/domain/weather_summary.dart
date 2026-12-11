import 'inner_weather.dart';
import 'mood_checkin.dart';

/// [checkins] made on [day]'s local date, oldest first — the order of
/// "Today's forecast".
List<MoodCheckin> checkinsOn(List<MoodCheckin> checkins, DateTime day) {
  final onDay = [
    for (final checkin in checkins)
      if (_sameDay(checkin.checkedAt.toLocal(), day)) checkin,
  ];
  onDay.sort((a, b) => a.checkedAt.compareTo(b.checkedAt));
  return onDay;
}

/// The weather felt most often in [checkins]; a tie goes to the latest
/// one, since that's how the day ended. Null when there are none.
InnerWeather? dominantWeather(List<MoodCheckin> checkins) {
  if (checkins.isEmpty) {
    return null;
  }
  final counts = <InnerWeather, int>{};
  final latest = <InnerWeather, DateTime>{};
  for (final checkin in checkins) {
    counts.update(checkin.weather, (n) => n + 1, ifAbsent: () => 1);
    final seen = latest[checkin.weather];
    if (seen == null || checkin.checkedAt.isAfter(seen)) {
      latest[checkin.weather] = checkin.checkedAt;
    }
  }
  return counts.keys.reduce((best, weather) {
    final byCount = counts[weather]!.compareTo(counts[best]!);
    if (byCount != 0) {
      return byCount > 0 ? weather : best;
    }
    return latest[weather]!.isAfter(latest[best]!) ? weather : best;
  });
}

/// One day of the "This week" row.
typedef DayWeather = ({DateTime day, InnerWeather? weather});

/// Monday → Sunday of [now]'s week, each with its [dominantWeather]
/// (null = no check-in, or a day still ahead).
List<DayWeather> weekWeather(List<MoodCheckin> checkins, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final monday = today.subtract(Duration(days: today.weekday - 1));
  return [
    for (var i = 0; i < 7; i++)
      (
        day: DateTime(monday.year, monday.month, monday.day + i),
        weather: dominantWeather(
          checkinsOn(
            checkins,
            DateTime(monday.year, monday.month, monday.day + i),
          ),
        ),
      ),
  ];
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
