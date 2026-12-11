import 'package:flutter_test/flutter_test.dart';
import 'package:mindful/features/tasks/domain/task.dart';
import 'package:mindful/features/tasks/presentation/task_groups.dart';

Task _task(String id, {DateTime? due, bool done = false}) => Task(
  id: id,
  userId: 'u1',
  name: id,
  dueDate: due,
  isCompleted: done,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  final today = DateTime(2026, 11, 19, 15, 30);

  test('groups open tasks in display order, dropping empty groups', () {
    final groups = groupTasks([
      _task('later', due: DateTime(2026, 11, 20)),
      _task('none'),
      _task('overdue', due: DateTime(2026, 11, 1)),
      _task('today', due: DateTime(2026, 11, 19, 23)),
    ], today: today);

    expect(
      [for (final e in groups.open) e.group],
      [TaskGroup.today, TaskGroup.upcoming, TaskGroup.noDate],
    );
    expect(
      [for (final t in groups.open.first.tasks) t.id],
      ['overdue', 'today'],
    );
    expect(groups.completed, isEmpty);
    expect(groups.isEmpty, isFalse);
  });

  test('completed tasks go to completed whatever their due date', () {
    final groups = groupTasks([
      _task('a', due: DateTime(2026, 12), done: true),
      _task('b', done: true),
    ], today: today);

    expect(groups.open, isEmpty);
    expect([for (final t in groups.completed) t.id], ['a', 'b']);
  });

  test('no tasks is empty', () {
    expect(groupTasks(const [], today: today).isEmpty, isTrue);
  });
}
