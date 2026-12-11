import '../../habits/domain/habit.dart';
import '../../habits/domain/habit_log.dart';
import '../../mindful/domain/inner_weather.dart';
import '../../mindful/domain/mood_checkin.dart';
import '../../mindful/domain/weather_summary.dart';
import 'monthly_recap.dart';

/// Days on each side (done / not done) a routine needs before its link
/// with the weather is worth mentioning.
const int weatherInsightMinDays = 3;

/// How much brighter (0–5 scale) done days must be to call it out.
const double weatherInsightMinLift = 0.5;

/// A month of inner weather. The tone is about checking in, never about
/// how the weather was — feelings aren't scored. See SPEC.md Monthly recap.
class WeatherRecap {
  const WeatherRecap({
    required this.checkIns,
    required this.daysCheckedIn,
    required this.brightDays,
    this.mostCommon,
    this.brightestRoutine,
  });

  final int checkIns;
  final int daysCheckedIn;

  /// Days whose dominant weather was sunny or partly cloudy.
  final int brightDays;
  final InnerWeather? mostCommon;

  /// The routine whose done days had clearly brighter weather, if any.
  final String? brightestRoutine;

  RecapTone get tone => switch (checkIns) {
    0 => RecapTone.empty,
    >= 20 => RecapTone.great,
    >= 8 => RecapTone.good,
    _ => RecapTone.starting,
  };
}

/// [weather] on a 0 (stormy) – 5 (sunny) scale, for averaging days.
double brightness(InnerWeather weather) => switch (weather) {
  InnerWeather.sunny => 5,
  InnerWeather.partlyCloudy => 4,
  InnerWeather.cloudy => 3,
  InnerWeather.foggy => 2,
  InnerWeather.rainy => 1,
  InnerWeather.stormy => 0,
};

/// The weather of [checkins] from [start] to [lastDay] (local dates), and
/// which of [habits] lined up with brighter days.
WeatherRecap buildWeatherRecap({
  required DateTime start,
  required DateTime lastDay,
  required List<MoodCheckin> checkins,
  required List<Habit> habits,
  required List<HabitLog> habitLogs,
}) {
  final byDay = <DateTime, List<MoodCheckin>>{};
  for (var day = start; !day.isAfter(lastDay); day = _next(day)) {
    final onDay = checkinsOn(checkins, day);
    if (onDay.isNotEmpty) byDay[day] = onDay;
  }
  final inMonth = [for (final list in byDay.values) ...list];
  final dayScore = {
    for (final MapEntry(:key, :value) in byDay.entries)
      key:
          value.map((c) => brightness(c.weather)).reduce((a, b) => a + b) /
          value.length,
  };
  return WeatherRecap(
    checkIns: inMonth.length,
    daysCheckedIn: byDay.length,
    brightDays: byDay.values.where((list) {
      final weather = dominantWeather(list);
      return weather == InnerWeather.sunny ||
          weather == InnerWeather.partlyCloudy;
    }).length,
    mostCommon: dominantWeather(inMonth),
    brightestRoutine: _brightestRoutine(dayScore, habits, habitLogs),
  );
}

String? _brightestRoutine(
  Map<DateTime, double> dayScore,
  List<Habit> habits,
  List<HabitLog> logs,
) {
  String? best;
  var bestLift = weatherInsightMinLift;
  for (final habit in habits.where((h) => !h.archived)) {
    final done = {
      for (final log in logs)
        if (log.habitId == habit.id) _date(log.date),
    };
    final onDone = [
      for (final MapEntry(:key, :value) in dayScore.entries)
        if (done.contains(key)) value,
    ];
    final onOther = [
      for (final MapEntry(:key, :value) in dayScore.entries)
        if (!done.contains(key)) value,
    ];
    if (onDone.length < weatherInsightMinDays ||
        onOther.length < weatherInsightMinDays) {
      continue;
    }
    final lift = _mean(onDone) - _mean(onOther);
    if (lift >= bestLift) {
      best = habit.name;
      bestLift = lift;
    }
  }
  return best;
}

double _mean(List<double> values) =>
    values.reduce((a, b) => a + b) / values.length;

DateTime _date(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

DateTime _next(DateTime day) => DateTime(day.year, day.month, day.day + 1);
