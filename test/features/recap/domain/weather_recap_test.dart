import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/habits/domain/habit.dart';
import 'package:mindful/features/habits/domain/habit_log.dart';
import 'package:mindful/features/mindful/domain/inner_weather.dart';
import 'package:mindful/features/recap/domain/monthly_recap.dart';
import 'package:mindful/features/recap/domain/weather_recap.dart';

import '../../mindful/mindful_fakes.dart';

Habit _habit(String id) => Habit(
  id: id,
  userId: 'u',
  name: 'Habit $id',
  icon: '🔥',
  color: '#A78BFA',
  createdAt: DateTime(2026, 8, 1),
);

HabitLog _log(String habitId, int day) => HabitLog(
  id: '$habitId-$day',
  userId: 'u',
  habitId: habitId,
  date: DateTime(2026, 9, day),
);

WeatherRecap _build(
  List<({int day, InnerWeather weather})> checkins, {
  List<HabitLog> logs = const [],
}) => buildWeatherRecap(
  start: DateTime(2026, 9),
  lastDay: DateTime(2026, 9, 30),
  checkins: [
    for (final (index, c) in checkins.indexed)
      testCheckin(
        id: 'c$index',
        at: DateTime(2026, 9, c.day, 9 + index % 8),
        weather: c.weather,
      ),
  ],
  habits: [_habit('gym'), _habit('read')],
  habitLogs: logs,
);

void main() {
  test('nothing checked in is an empty month', () {
    final recap = _build(const []);
    expect(recap.checkIns, 0);
    expect(recap.mostCommon, isNull);
    expect(recap.tone, RecapTone.empty);
  });

  test('counts check-ins, days, bright days and the most common weather', () {
    final recap = _build(const [
      (day: 1, weather: InnerWeather.sunny),
      (day: 1, weather: InnerWeather.sunny),
      (day: 2, weather: InnerWeather.rainy),
      (day: 3, weather: InnerWeather.partlyCloudy),
    ]);
    expect(recap.checkIns, 4);
    expect(recap.daysCheckedIn, 3);
    expect(recap.brightDays, 2);
    expect(recap.mostCommon, InnerWeather.sunny);
    expect(recap.tone, RecapTone.starting);
  });

  test('names the routine whose days were clearly brighter', () {
    final recap = _build(
      const [
        (day: 1, weather: InnerWeather.sunny),
        (day: 2, weather: InnerWeather.sunny),
        (day: 3, weather: InnerWeather.partlyCloudy),
        (day: 4, weather: InnerWeather.rainy),
        (day: 5, weather: InnerWeather.cloudy),
        (day: 6, weather: InnerWeather.stormy),
      ],
      logs: [_log('gym', 1), _log('gym', 2), _log('gym', 3), _log('read', 4)],
    );
    expect(recap.brightestRoutine, 'Habit gym');
  });

  test('no insight without enough days on both sides', () {
    final recap = _build(
      const [
        (day: 1, weather: InnerWeather.sunny),
        (day: 2, weather: InnerWeather.rainy),
      ],
      logs: [_log('gym', 1)],
    );
    expect(recap.brightestRoutine, isNull);
  });
}
