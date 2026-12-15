import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/exercise/data/breathing_preferences_repository.dart';
import 'package:mindful/features/exercise/presentation/widgets/breathing_section.dart';
import 'package:mindful/features/journal/data/journal_entries_controller.dart';
import 'package:mindful/features/journal/domain/journal_entry.dart';
import 'package:mindful/features/journal/presentation/journal_prompt_rows.dart';
import 'package:mindful/features/journal/presentation/journal_tab.dart';
import 'package:mindful/features/journal/presentation/journal_history_view.dart';
import 'package:mindful/features/journal/presentation/journal_tab_list.dart';

import '../../exercise/exercise_fakes.dart';

class _FakeJournalEntries extends JournalEntries {
  _FakeJournalEntries(this._entries);

  final List<JournalEntry> _entries;

  @override
  Future<List<JournalEntry>> build() async => _entries;
}

JournalEntry _entry(String id, DateTime date, String body, JournalType type) =>
    JournalEntry(
      id: id,
      userId: 'u1',
      date: date,
      body: body,
      type: type,
      createdAt: date,
      updatedAt: date,
    );

void main() {
  Widget buildTab(List<JournalEntry> entries) => ProviderScope(
    overrides: [
      journalEntriesProvider.overrideWith(() => _FakeJournalEntries(entries)),
      breathingPreferencesRepositoryProvider.overrideWithValue(
        FakePreferencesRepository(),
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: [GlassTheme.dark()]),
      home: const JournalTab(),
    ),
  );

  /// Pumps [tab] in a [size] window — a phone in portrait (one column)
  /// unless a test asks for a wide one.
  Future<void> pumpTab(
    WidgetTester tester,
    Widget tab, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(tab);
  }

  testWidgets("shows only today's entries, then the breathing section", (
    tester,
  ) async {
    final now = DateTime.now();
    await pumpTab(
      tester,
      buildTab([
        _entry('1', now, 'Grateful for coffee', JournalType.gratitude),
        _entry(
          '2',
          now.subtract(const Duration(days: 2)),
          'An older review',
          JournalType.review,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mindfulness'), findsOneWidget);
    expect(find.text("Today's journal"), findsOneWidget);
    expect(find.text('view all'), findsOneWidget);
    expect(find.byType(JournalTodayCard), findsOneWidget);
    expect(find.text('Grateful for coffee'), findsOneWidget);
    expect(find.text('Gratitude'), findsOneWidget);
    expect(find.text('An older review'), findsNothing);
    expect(find.byType(JournalPromptRows), findsNothing);
    // Below the fold on a phone; the tab list builds it lazily.
    await tester.scrollUntilVisible(
      find.byType(BreathingSection),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(BreathingSection), findsOneWidget);
  });

  testWidgets(
    'shows the plan / review prompts when nothing was written today',
    (tester) async {
      await pumpTab(tester, buildTab(const []));
      await tester.pumpAndSettle();

      expect(find.byType(JournalPromptRows), findsOneWidget);
      expect(find.text("Write today's plan"), findsOneWidget);
      expect(find.text('Review today'), findsOneWidget);
      expect(find.byType(JournalTodayCard), findsNothing);
    },
  );

  testWidgets('a wide window puts the journal history beside today', (
    tester,
  ) async {
    final now = DateTime.now();
    await pumpTab(
      tester,
      buildTab([
        _entry('1', now, 'Grateful for coffee', JournalType.gratitude),
      ]),
      size: const Size(1280, 800),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mindfulness'), findsOneWidget);
    // The history is beside it, so no link to it.
    expect(find.text('view all'), findsNothing);
    expect(find.byType(JournalHistoryView), findsOneWidget);
    // Every journal type gets the same kind of prompt row.
    expect(find.text("Write today's plan"), findsOneWidget);
    expect(find.text('Review today'), findsOneWidget);
    expect(find.text('Gratitude journal'), findsOneWidget);
    // Every exercise listed, no "Show all".
    expect(find.textContaining('Show all'), findsNothing);
    final today = tester.getTopLeft(find.text("Today's journal"));
    final history = tester.getTopLeft(find.byType(JournalSearchField));
    expect(history.dx, greaterThan(today.dx + 300));
  });
}
