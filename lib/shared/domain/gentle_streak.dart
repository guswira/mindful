/// Streaks that forgive a single missed day — a rest day — once a week, so
/// one off day doesn't wipe out weeks of effort. A rest day doesn't add to
/// the count; two misses in a row, or two rest days within a week, end
/// the streak. See SPEC.md UI conventions.
library;

/// Minimum days between two rest days in one streak.
const int restDayGapDays = 7;

/// The streak running into [end] (inclusive), walking back through
/// [doneDays] (local dates, time zeroed). [openEnded] lets [end] itself be
/// the rest day — for "yesterday" while today is still to play for.
int gentleStreakEndingAt(
  Set<DateTime> doneDays,
  DateTime end, {
  bool openEnded = false,
}) {
  var day = _date(end);
  var streak = 0;
  DateTime? lastRest;
  var first = true;
  while (true) {
    final previous = DateTime(day.year, day.month, day.day - 1);
    if (doneDays.contains(day)) {
      streak++;
    } else {
      final restAllowed =
          (streak > 0 || (first && openEnded)) &&
          doneDays.contains(previous) &&
          (lastRest == null ||
              lastRest.difference(day).inDays >= restDayGapDays);
      if (!restAllowed) {
        break;
      }
      lastRest = day;
    }
    first = false;
    day = previous;
  }
  return streak;
}

/// The current streak at [now]: through today when it's done, else
/// through yesterday (today isn't over), either way allowing rest days.
int gentleCurrentStreak(Set<DateTime> doneDays, DateTime now) {
  final today = _date(now);
  return doneDays.contains(today)
      ? gentleStreakEndingAt(doneDays, today)
      : gentleStreakEndingAt(
          doneDays,
          DateTime(today.year, today.month, today.day - 1),
          openEnded: true,
        );
}

/// The longest streak anywhere in [doneDays].
int gentleLongestStreak(Set<DateTime> doneDays) {
  var longest = 0;
  for (final day in doneDays) {
    final run = gentleStreakEndingAt(doneDays, day);
    if (run > longest) {
      longest = run;
    }
  }
  return longest;
}

DateTime _date(DateTime value) => DateTime(value.year, value.month, value.day);
