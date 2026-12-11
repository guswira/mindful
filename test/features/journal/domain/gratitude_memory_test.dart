import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/journal/domain/gratitude_memory.dart';
import 'package:mindful/features/journal/domain/journal_entry.dart';

JournalEntry _entry(
  String id,
  DateTime date, {
  JournalType type = JournalType.gratitude,
  String body = 'Warm tea',
}) => JournalEntry(
  id: id,
  userId: 'u1',
  date: date,
  body: body,
  type: type,
  createdAt: date,
  updatedAt: date,
);

void main() {
  final now = DateTime(2026, 12, 11, 9);

  test('none without a gratitude entry at least a week old', () {
    expect(
      pickGratitudeMemory([
        _entry('recent', DateTime(2026, 12, 8)),
        _entry('review', DateTime(2026, 1, 1), type: JournalType.review),
        _entry('blank', DateTime(2026, 1, 1), body: '  '),
      ], now),
      isNull,
    );
  });

  test('this day a year ago wins over everything', () {
    final memory = pickGratitudeMemory([
      _entry('month', DateTime(2026, 11, 11)),
      _entry('year', DateTime(2025, 12, 11)),
      _entry('old', DateTime(2026, 2, 1)),
    ], now);
    expect(memory?.entry.id, 'year');
    expect(memory?.kind, GratitudeMemoryKind.yearAgo);
  });

  test('then this day a month ago', () {
    final memory = pickGratitudeMemory([
      _entry('month', DateTime(2026, 11, 11)),
      _entry('old', DateTime(2026, 2, 1)),
    ], now);
    expect(memory?.entry.id, 'month');
    expect(memory?.kind, GratitudeMemoryKind.monthAgo);
  });

  test('else a random older one, the same all day', () {
    final entries = [
      for (var i = 1; i <= 9; i++) _entry('e$i', DateTime(2026, i, 3)),
    ];
    final morning = pickGratitudeMemory(entries, now);
    final evening = pickGratitudeMemory(entries, DateTime(2026, 12, 11, 22));
    expect(morning?.kind, GratitudeMemoryKind.random);
    expect(evening?.entry.id, morning?.entry.id);
  });
}
