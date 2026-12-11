import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/mindful/domain/inner_weather.dart';
import 'package:mindful/features/mindful/domain/mood_checkin.dart';
import 'package:mindful/features/mindful/domain/weather_summary.dart';

import '../mindful_fakes.dart';

void main() {
  group('dominantWeather', () {
    test('is null with no check-ins', () {
      expect(dominantWeather(const []), isNull);
    });

    test('picks the most frequent weather', () {
      final checkins = [
        testCheckin(id: 'a', at: DateTime(2026, 12, 7, 9)),
        testCheckin(
          id: 'b',
          at: DateTime(2026, 12, 7, 12),
          weather: InnerWeather.rainy,
        ),
        testCheckin(id: 'c', at: DateTime(2026, 12, 7, 18)),
      ];
      expect(dominantWeather(checkins), InnerWeather.sunny);
    });

    test('a tie goes to the latest — how the day ended', () {
      final checkins = [
        testCheckin(id: 'a', at: DateTime(2026, 12, 7, 9)),
        testCheckin(
          id: 'b',
          at: DateTime(2026, 12, 7, 20),
          weather: InnerWeather.stormy,
        ),
      ];
      expect(dominantWeather(checkins), InnerWeather.stormy);
    });
  });

  test('checkinsOn keeps that local day, oldest first', () {
    final checkins = [
      testCheckin(id: 'late', at: DateTime(2026, 12, 7, 21)),
      testCheckin(id: 'early', at: DateTime(2026, 12, 7, 7)),
      testCheckin(id: 'other', at: DateTime(2026, 12, 8, 7)),
    ];
    expect(checkinsOn(checkins, DateTime(2026, 12, 7)).map((c) => c.id), [
      'early',
      'late',
    ]);
  });

  test('weekWeather is Monday to Sunday with each day summed up', () {
    // Thursday 10 Dec 2026; the week starts Monday 7 Dec.
    final now = DateTime(2026, 12, 10, 15);
    final checkins = <MoodCheckin>[
      testCheckin(
        id: 'mon',
        at: DateTime(2026, 12, 7, 9),
        weather: InnerWeather.cloudy,
      ),
      testCheckin(id: 'thu', at: DateTime(2026, 12, 10, 9)),
      testCheckin(id: 'last-week', at: DateTime(2026, 12, 6, 9)),
    ];

    final week = weekWeather(checkins, now);

    expect(week, hasLength(7));
    expect(week.first.day, DateTime(2026, 12, 7));
    expect(week.last.day, DateTime(2026, 12, 13));
    expect(week.map((d) => d.weather), [
      InnerWeather.cloudy,
      null,
      null,
      InnerWeather.sunny,
      null,
      null,
      null,
    ]);
  });

  group('MoodCheckin json', () {
    test('round-trips and drops unknown tags', () {
      final json = {
        ...testCheckin(id: 'a', at: DateTime(2026, 12, 7, 9)).toJson(),
        'tags': ['sleep', 'telepathy', 'me_time'],
        'note': 'tired but ok',
      };
      final checkin = MoodCheckin.fromJson(json);
      expect(checkin.tags, [CheckinTag.sleep, CheckinTag.meTime]);
      expect(checkin.note, 'tired but ok');
      expect(
        MoodCheckin.fromJson(checkin.toJson()).weather,
        InnerWeather.sunny,
      );
    });

    test('throws on an unknown weather so the row is skipped', () {
      final json = {
        ...testCheckin(id: 'a', at: DateTime(2026, 12, 7)).toJson(),
        'weather': 'hail',
      };
      expect(() => MoodCheckin.fromJson(json), throwsFormatException);
    });
  });
}
