import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/task.dart';
import 'task_tab.dart';

/// An open task's group on the Tasks & Routines tab, in display order.
enum TaskGroup { today, upcoming, noDate }

/// One non-empty open group and its tasks, in list order.
typedef TaskGroupEntry = ({TaskGroup group, List<Task> tasks});

/// The task list as the Tasks & Routines tab shows it.
class TaskGroups {
  /// Use [groupTasks] rather than building one by hand.
  const TaskGroups({required this.open, required this.completed});

  /// Non-empty open groups, in [TaskGroup] order.
  final List<TaskGroupEntry> open;

  /// Completed tasks, in list order.
  final List<Task> completed;

  /// No tasks at all — the tab shows its intro card instead.
  bool get isEmpty => open.isEmpty && completed.isEmpty;
}

/// Overdue tasks count as [TaskGroup.today]; only a due date after [today]
/// is upcoming.
TaskGroup taskGroupOf(Task task, DateTime today) {
  final dueDate = task.dueDate;
  if (dueDate == null) {
    return TaskGroup.noDate;
  }
  final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
  return due.isAfter(today) ? TaskGroup.upcoming : TaskGroup.today;
}

/// Splits [tasks] into the open groups (empty ones dropped) and the
/// completed ones, keeping each task's order. [today] is compared by date
/// only.
TaskGroups groupTasks(List<Task> tasks, {required DateTime today}) {
  final day = DateTime(today.year, today.month, today.day);
  final completed = <Task>[];
  final open = {for (final group in TaskGroup.values) group: <Task>[]};
  for (final task in tasks) {
    if (task.isCompleted) {
      completed.add(task);
    } else {
      open[taskGroupOf(task, day)]!.add(task);
    }
  }
  return TaskGroups(
    open: [
      for (final MapEntry(key: group, value: groupTasks) in open.entries)
        if (groupTasks.isNotEmpty) (group: group, tasks: groupTasks),
    ],
    completed: completed,
  );
}

/// [taskTabControllerProvider]'s list, grouped once per change rather than
/// on every rebuild of the tab. "Today" is read when the list changes —
/// every task write reloads it.
final taskGroupsProvider = Provider<AsyncValue<TaskGroups>>(
  (ref) => ref
      .watch(taskTabControllerProvider)
      .whenData((tasks) => groupTasks(tasks, today: DateTime.now())),
);
