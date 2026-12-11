import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/shared/domain/gentle_streak.dart';

Set<DateTime> _days(List<int> daysOfDecember) => {
  for (final day in daysOfDecember) DateTime(2026, 12, day),
};

void main() {
  final now = DateTime(2026, 12, 20, 9);

  group('gentleCurrentStreak', () {
    test('counts straight runs through today', () {
      expect(gentleCurrentStreak(_days([18, 19, 20]), now), 3);
    });

    test('today still open counts back from yesterday', () {
      expect(gentleCurrentStreak(_days([18, 19]), now), 2);
    });

    test('one missed day is a rest day: kept, not counted', () {
      expect(gentleCurrentStreak(_days([16, 17, 19, 20]), now), 4);
    });

    test('yesterday can be the rest day while today is open', () {
      expect(gentleCurrentStreak(_days([17, 18]), now), 2);
    });

    test('two misses in a row end it', () {
      expect(gentleCurrentStreak(_days([15, 16, 17, 20]), now), 1);
    });

    test('only one rest day per week', () {
      // Rest on 19 and 17 — under a week apart, so the run stops at 18.
      expect(gentleCurrentStreak(_days([14, 15, 16, 18, 20]), now), 2);
      // Rest on 19 and 12 — a week apart, both forgiven.
      expect(
        gentleCurrentStreak(_days([10, 11, 13, 14, 15, 16, 17, 18, 20]), now),
        9,
      );
    });

    test('nothing done is 0', () {
      expect(gentleCurrentStreak(const {}, now), 0);
    });
  });

  test('gentleLongestStreak finds the best run anywhere', () {
    expect(gentleLongestStreak(_days([1, 2, 4, 5, 6, 10, 11])), 5);
    expect(gentleLongestStreak(const {}), 0);
  });
}
