import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/journal/domain/journal_entry.dart';
import 'package:mindful/features/mindful/domain/daily_intention.dart';
import 'package:mindful/features/mindful/domain/inner_weather.dart';
import 'package:mindful/features/mindful/domain/weekly_reflection.dart';

import '../mindful_fakes.dart';

JournalEntry _entry(String id, DateTime date, String body) => JournalEntry(
  id: id,
  userId: 'u1',
  date: date,
  body: body,
  mood: Mood.happy,
  createdAt: date,
  updatedAt: date,
);

void main() {
  final now = DateTime(2026, 12, 11, 20);

  String build({
    List<JournalEntry> entries = const [],
    bool withCheckin = false,
    List<DailyIntention> intentions = const [],
  }) => buildWeekSummary(
    now: now,
    entries: entries,
    checkins: [
      if (withCheckin)
        testCheckin(
          id: 'c',
          at: DateTime(2026, 12, 10, 9),
          weather: InnerWeather.rainy,
        ),
    ],
    intentions: intentions,
    habits: const [],
    habitLogs: const [],
    sessions: const [],
  );

  test('nothing to reflect on is empty', () {
    expect(build(entries: [_entry('old', DateTime(2026, 12, 1), 'x')]), '');
  });

  test('carries the week\'s entries, weather and words, cut short', () {
    final summary = build(
      entries: [_entry('a', DateTime(2026, 12, 9), 'Long day. ' * 100)],
      withCheckin: true,
      intentions: [
        DailyIntention(
          userId: 'u1',
          day: '2026-12-10',
          word: 'Patient',
          reflection: IntentionReflection.partly,
          updatedAt: DateTime.utc(2026, 12, 10),
        ),
      ],
    );
    expect(summary, contains('Week: 2026-12-05 to 2026-12-11'));
    expect(summary, contains('2026-12-09 review, mood happy: Long day.'));
    expect(summary, contains('…'));
    expect(summary, contains('2026-12-10 rainy'));
    expect(summary, contains('"Patient", lived it: partly'));
    expect(summary.length, lessThan(1500));
  });

  test('WeeklyReflection reads the reply, tolerating missing lists', () {
    final reflection = WeeklyReflection.fromJson({
      'summary': 'A steady week.',
      'suggestion': 'Walk after lunch.',
      'question': 'What felt easy?',
    });
    expect(reflection.highlights, isEmpty);
    expect(reflection.question, 'What felt easy?');
  });

  test('prompt context names type, weather, word and recent entries', () {
    final context = buildPromptContext(
      type: JournalType.gratitude,
      recentEntries: [_entry('a', DateTime(2026, 12, 10), 'Tea with mum')],
      latestCheckin: testCheckin(id: 'c', at: now),
      todayIntention: DailyIntention(
        userId: 'u1',
        day: '2026-12-11',
        word: 'Kind',
        updatedAt: DateTime.utc(2026, 12, 11),
      ),
    );
    expect(context, contains('Entry type: gratitude'));
    expect(context, contains('Inner weather now: sunny'));
    expect(context, contains('"Kind"'));
    expect(context, contains('Tea with mum'));
  });
}
