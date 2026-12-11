import 'dart:math';

import 'journal_entry.dart';

/// Why a gratitude entry was picked to resurface.
enum GratitudeMemoryKind { yearAgo, monthAgo, random }

/// A past gratitude entry to show again.
typedef GratitudeMemory = ({JournalEntry entry, GratitudeMemoryKind kind});

/// Entries this recent aren't "memories" yet.
const int gratitudeMemoryMinAgeDays = 7;

/// Today's gratitude memory: an entry from this day a year ago (any year),
/// else a month ago, else a random one at least a week old. The pick is
/// seeded by the date, so it stays the same all day. Null when there's
/// none old enough.
GratitudeMemory? pickGratitudeMemory(List<JournalEntry> entries, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final past = [
    for (final entry in entries)
      if (entry.type == JournalType.gratitude &&
          entry.body.trim().isNotEmpty &&
          _day(entry.date).isBefore(today))
        entry,
  ]..sort((a, b) => b.date.compareTo(a.date));

  for (final entry in past) {
    final date = entry.date.toLocal();
    if (date.year < today.year &&
        date.month == today.month &&
        date.day == today.day) {
      return (entry: entry, kind: GratitudeMemoryKind.yearAgo);
    }
  }
  final monthAgo = DateTime(today.year, today.month - 1, today.day);
  for (final entry in past) {
    // DateTime normalizes 31 Mar - 1 month to 3 Mar; only a real match counts.
    if (monthAgo.day == today.day && _day(entry.date) == monthAgo) {
      return (entry: entry, kind: GratitudeMemoryKind.monthAgo);
    }
  }
  final cutoff = today.subtract(
    const Duration(days: gratitudeMemoryMinAgeDays),
  );
  final older = [
    for (final entry in past)
      if (!_day(entry.date).isAfter(cutoff)) entry,
  ];
  if (older.isEmpty) {
    return null;
  }
  final seed = today.year * 10000 + today.month * 100 + today.day;
  return (
    entry: older[Random(seed).nextInt(older.length)],
    kind: GratitudeMemoryKind.random,
  );
}

DateTime _day(DateTime date) {
  final local = date.toLocal();
  return DateTime(local.year, local.month, local.day);
}
