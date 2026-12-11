import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/habits/presentation/habit_calendar.dart';

void main() {
  Widget row(int current, int longest) => MaterialApp(
    theme: ThemeData(extensions: [GlassTheme.dark()]),
    home: Scaffold(
      body: HabitStreakRow(current: current, longest: longest),
    ),
  );

  testWidgets('a broken streak reads "Fresh start", not 0', (tester) async {
    await tester.pumpWidget(row(0, 12));

    expect(find.text('Fresh start'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(
      find.text("One rest day a week won't break a streak."),
      findsOneWidget,
    );
  });

  testWidgets('a running streak shows its count', (tester) async {
    await tester.pumpWidget(row(5, 12));

    expect(find.text('5'), findsOneWidget);
    expect(find.text('Fresh start'), findsNothing);
  });
}
