import '../../exercise/domain/breathing_session.dart';
import '../../habits/domain/habit.dart';
import '../../habits/domain/habit_log.dart';
import '../../journal/domain/journal_entry.dart';
import 'daily_intention.dart';
import 'mood_checkin.dart';

/// Gemini's gentle look back at one week. Transient — never stored.
/// Hand-written (SPEC.md Code generation).
class WeeklyReflection {
  const WeeklyReflection({
    required this.summary,
    required this.highlights,
    required this.suggestion,
    required this.question,
  });

  /// Reads the model's JSON reply; missing lists read as empty.
  factory WeeklyReflection.fromJson(Map<String, dynamic> json) =>
      WeeklyReflection(
        summary: json['summary'] as String? ?? '',
        highlights: [
          for (final item in json['highlights'] as List<dynamic>? ?? const [])
            '$item',
        ],
        suggestion: json['suggestion'] as String? ?? '',
        question: json['question'] as String? ?? '',
      );

  final String summary;

  /// 2–3 good moments or patterns.
  final List<String> highlights;

  /// One small, kind thing to try next week.
  final String suggestion;

  /// A question to sit with.
  final String question;

  /// The reply's shape, for the AI history.
  Map<String, dynamic> toJson() => {
    'summary': summary,
    'highlights': highlights,
    'suggestion': suggestion,
    'question': question,
  };
}

/// Characters of each journal entry sent along — enough for its gist.
const int reflectionEntryChars = 400;

/// Journal entries at most, newest first.
const int reflectionMaxEntries = 20;

/// The 7 days up to [now] as plain lines for the reflection prompt: journal
/// entries (type, mood, text cut to [reflectionEntryChars]), check-ins,
/// words of the day, routines done and breathing. No names or emails.
/// Fixed English labels and ISO dates, like the money advice summary.
/// Empty when there's no journal entry and no check-in to reflect on.
String buildWeekSummary({
  required DateTime now,
  required List<JournalEntry> entries,
  required List<MoodCheckin> checkins,
  required List<DailyIntention> intentions,
  required List<Habit> habits,
  required List<HabitLog> habitLogs,
  required List<BreathingSession> sessions,
}) {
  final start = DateTime(now.year, now.month, now.day - 6);
  bool inWeek(DateTime date) => !date.toLocal().isBefore(start);
  String day(DateTime date) => dayKey(date.toLocal());

  final weekEntries = [
    for (final entry in entries)
      if (inWeek(entry.date)) entry,
  ]..sort((a, b) => b.date.compareTo(a.date));
  final weekCheckins = [
    for (final checkin in checkins)
      if (inWeek(checkin.checkedAt)) checkin,
  ]..sort((a, b) => a.checkedAt.compareTo(b.checkedAt));
  if (weekEntries.isEmpty && weekCheckins.isEmpty) {
    return '';
  }

  final lines = <String>['Week: ${dayKey(start)} to ${dayKey(now)}', ''];
  lines.add('Journal entries (newest first):');
  for (final entry in weekEntries.take(reflectionMaxEntries)) {
    final text = entry.body.trim().replaceAll(RegExp(r'\s+'), ' ');
    final cut = text.length > reflectionEntryChars
        ? '${text.substring(0, reflectionEntryChars)}…'
        : text;
    lines.add(
      '- ${day(entry.date)} ${entry.type.name}'
      '${entry.mood == null ? '' : ', mood ${entry.mood!.name}'}: $cut',
    );
  }
  lines
    ..add('')
    ..add('Inner weather check-ins (sunny brightest … stormy heaviest):');
  for (final checkin in weekCheckins) {
    final tags = checkin.tags.map((t) => t.json).join(', ');
    lines.add(
      '- ${day(checkin.checkedAt)} ${checkin.weather.json}'
      '${tags.isEmpty ? '' : ' (about: $tags)'}',
    );
  }
  lines
    ..add('')
    ..add('Words of the day:');
  for (final intention in intentions) {
    if (intention.day.compareTo(dayKey(start)) < 0 ||
        intention.day.compareTo(dayKey(now)) > 0) {
      continue;
    }
    lines.add(
      '- ${intention.day} "${intention.word}"'
      '${intention.reflection == null ? '' : ', lived it: ${intention.reflection!.json}'}',
    );
  }
  lines
    ..add('')
    ..add('Routines (days done of 7):');
  for (final habit in habits.where((h) => !h.archived)) {
    final done = {
      for (final log in habitLogs)
        if (log.habitId == habit.id && inWeek(log.date)) day(log.date),
    };
    lines.add('- ${habit.name}: ${done.length}');
  }
  final weekSessions = sessions.where((s) => inWeek(s.startedAt)).toList();
  final minutes =
      weekSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds) ~/ 60;
  lines
    ..add('')
    ..add('Breathing: ${weekSessions.length} sessions, $minutes minutes');
  return lines.join('\n');
}

/// What a journal prompt suggestion is based on: the entry's type, today's
/// latest weather and word, and the last few entries' openings.
String buildPromptContext({
  required JournalType type,
  required List<JournalEntry> recentEntries,
  MoodCheckin? latestCheckin,
  DailyIntention? todayIntention,
}) {
  final lines = <String>['Entry type: ${type.name}'];
  if (latestCheckin != null) {
    lines.add('Inner weather now: ${latestCheckin.weather.json}');
  }
  if (todayIntention != null) {
    lines.add('Word of the day: "${todayIntention.word}"');
  }
  final recent = [...recentEntries]..sort((a, b) => b.date.compareTo(a.date));
  if (recent.isNotEmpty) {
    lines.add('Recent entries (newest first):');
    for (final entry in recent.take(3)) {
      final text = entry.body.trim().replaceAll(RegExp(r'\s+'), ' ');
      lines.add(
        '- ${entry.type.name}: '
        '${text.length > 200 ? '${text.substring(0, 200)}…' : text}',
      );
    }
  }
  return lines.join('\n');
}
