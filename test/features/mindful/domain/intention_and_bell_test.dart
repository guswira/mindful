import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/mindful/domain/bell_schedule.dart';
import 'package:mindful/features/mindful/domain/daily_intention.dart';

DailyIntention _intention({IntentionReflection? reflection}) => DailyIntention(
  userId: 'u1',
  day: '2026-12-11',
  word: 'Patient',
  reflection: reflection,
  updatedAt: DateTime.utc(2026, 12, 11),
);

void main() {
  group('intentionPhase', () {
    final morning = DateTime(2026, 12, 11, 9);
    final evening = DateTime(2026, 12, 11, intentionEveningHour);

    test('no word invites one', () {
      expect(intentionPhase(null, morning), IntentionPhase.unset);
      expect(intentionPhase(null, evening), IntentionPhase.unset);
    });

    test('a word shows during the day, asks from the evening', () {
      expect(intentionPhase(_intention(), morning), IntentionPhase.set);
      expect(intentionPhase(_intention(), evening), IntentionPhase.reflect);
    });

    test('reflected is done whatever the time', () {
      final done = _intention(reflection: IntentionReflection.partly);
      expect(intentionPhase(done, morning), IntentionPhase.done);
      expect(intentionPhase(done, evening), IntentionPhase.done);
    });
  });

  test('dayKey pads to yyyy-MM-dd', () {
    expect(dayKey(DateTime(2026, 3, 7, 23, 59)), '2026-03-07');
  });

  test('DailyIntention json round-trips the reflection', () {
    final json = _intention(reflection: IntentionReflection.notToday).toJson();
    expect(json['reflection'], 'not_today');
    expect(
      DailyIntention.fromJson(json).reflection,
      IntentionReflection.notToday,
    );
  });

  group('bellsFor', () {
    final day = DateTime(2026, 12, 11);

    test('none when off', () {
      expect(bellsFor(day, 0), isEmpty);
    });

    test('one bell per equal slot inside 9:00–20:00', () {
      final bells = bellsFor(day, 5);
      expect(bells, hasLength(5));
      const slotMinutes = (bellEndHour - bellStartHour) * 60 ~/ 5;
      for (final (slot, bell) in bells.indexed) {
        final minutes = (bell.at.hour - bellStartHour) * 60 + bell.at.minute;
        expect(
          minutes,
          inInclusiveRange(slot * slotMinutes, (slot + 1) * slotMinutes - 1),
        );
        expect(bell.at.day, 11);
      }
    });

    test('the same day always gets the same bells', () {
      expect(
        bellsFor(day, 3).map((b) => b.at),
        bellsFor(DateTime(2026, 12, 11, 18), 3).map((b) => b.at),
      );
    });
  });

  test('upcomingBells covers 7 days and skips bells already past', () {
    final now = DateTime(2026, 12, 11, 23);
    final bells = upcomingBells(now, 3);
    // Today's bells are all before 20:00, so only the next 6 days remain.
    expect(bells, hasLength(6 * 3));
    expect(bells.every((b) => b.at.isAfter(now)), isTrue);
  });
}
