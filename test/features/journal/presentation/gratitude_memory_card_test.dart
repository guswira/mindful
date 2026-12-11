import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/journal/domain/gratitude_memory.dart';
import 'package:mindful/features/journal/domain/journal_entry.dart';
import 'package:mindful/features/journal/presentation/gratitude_memory_card.dart';

void main() {
  Widget app(GratitudeMemory? memory) => ProviderScope(
    overrides: [gratitudeMemoryProvider.overrideWithValue(memory)],
    child: MaterialApp(
      theme: ThemeData(extensions: [GlassTheme.dark()]),
      home: const Scaffold(body: GratitudeMemoryCard()),
    ),
  );

  testWidgets('shows the memory and when it was', (tester) async {
    final date = DateTime(2025, 12, 11);
    await tester.pumpWidget(
      app((
        entry: JournalEntry(
          id: 'a',
          userId: 'u1',
          date: date,
          body: 'Sunset with my sister',
          type: JournalType.gratitude,
          createdAt: date,
          updatedAt: date,
        ),
        kind: GratitudeMemoryKind.yearAgo,
      )),
    );

    expect(find.text('A good memory'), findsOneWidget);
    expect(find.text('A year ago today'), findsOneWidget);
    expect(find.text('Sunset with my sister'), findsOneWidget);
  });

  testWidgets('draws nothing without a memory', (tester) async {
    await tester.pumpWidget(app(null));
    expect(find.text('A good memory'), findsNothing);
  });
}
