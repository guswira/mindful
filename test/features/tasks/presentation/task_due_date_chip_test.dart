import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/tasks/presentation/task_due_date_chip.dart';

Widget _chip({required bool completed}) => MaterialApp(
  theme: ThemeData(extensions: [GlassTheme.dark()]),
  home: Scaffold(
    body: TaskDueDateChip(dueDate: DateTime(2020, 1, 8), completed: completed),
  ),
);

Color? _textColor(WidgetTester tester) =>
    tester.widget<Text>(find.text('Jan 8')).style?.color;

void main() {
  testWidgets('a past due date on an open task reads as overdue', (
    tester,
  ) async {
    await tester.pumpWidget(_chip(completed: false));

    expect(_textColor(tester), GlassTheme.dark().moneySpending);
  });

  testWidgets('a past due date on a completed task is not overdue', (
    tester,
  ) async {
    await tester.pumpWidget(_chip(completed: true));

    expect(_textColor(tester), GlassTheme.dark().textMuted);
  });
}
