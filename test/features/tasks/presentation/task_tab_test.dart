import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/habits/presentation/habit_tab.dart';
import 'package:mindful/features/plan/presentation/plan_tab.dart';
import 'package:mindful/features/tasks/domain/task.dart';
import 'package:mindful/features/tasks/presentation/task_tab.dart';

final _now = DateTime.now();
final _today = DateTime(_now.year, _now.month, _now.day);

final _todayTask = Task(
  id: 't1',
  userId: 'u1',
  name: 'Buy groceries',
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 1),
  dueDate: _today,
);

final _upcomingTask = Task(
  id: 't2',
  userId: 'u1',
  name: 'Renew passport',
  createdAt: DateTime(2026, 1, 2),
  updatedAt: DateTime(2026, 1, 2),
  dueDate: _today.add(const Duration(days: 5)),
);

final _noDateTask = Task(
  id: 't3',
  userId: 'u1',
  name: 'Read a book',
  createdAt: DateTime(2026, 1, 3),
  updatedAt: DateTime(2026, 1, 3),
);

final _completedTask = Task(
  id: 't4',
  userId: 'u1',
  name: 'Old task',
  createdAt: DateTime(2026, 1, 4),
  updatedAt: DateTime(2026, 1, 4),
  isCompleted: true,
);

class _FakeTaskTabController extends TaskTabController {
  @override
  Future<List<Task>> build() async => [
    _todayTask,
    _upcomingTask,
    _noDateTask,
    _completedTask,
  ];

  @override
  Future<void> complete(String taskId) async {
    final current = state.value ?? const <Task>[];
    state = AsyncData([
      for (final task in current)
        if (task.id == taskId) task.copyWith(isCompleted: true) else task,
    ]);
  }
}

class _NoHabitsController extends HabitTabController {
  @override
  Future<List<HabitTabItem>> build() async => const [];
}

Widget _buildTab() => ProviderScope(
  overrides: [
    archivedHabitsProvider.overrideWith((ref) async => const []),
    taskTabControllerProvider.overrideWith(_FakeTaskTabController.new),
    habitTabControllerProvider.overrideWith(_NoHabitsController.new),
  ],
  child: MaterialApp(
    theme: ThemeData(extensions: [GlassTheme.dark()]),
    home: const PlanTab(),
  ),
);

void main() {
  testWidgets(
    'groups tasks into Today, Upcoming, No date and a collapsed Completed '
    'section',
    (tester) async {
      await tester.pumpWidget(_buildTab());
      await tester.pumpAndSettle();

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Buy groceries'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Renew passport'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('No date'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('No date'), findsOneWidget);
      expect(find.text('Read a book'), findsOneWidget);
      // The list builds lazily, so scroll the Completed card into view.
      await tester.scrollUntilVisible(
        find.text('Completed (1)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Completed (1)'), findsOneWidget);
      expect(find.text('Old task'), findsNothing);
    },
  );

  testWidgets('tapping a checkbox marks the task complete', (tester) async {
    await tester.pumpWidget(_buildTab());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Completed (2)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Completed (2)'), findsOneWidget);
  });
}
