import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/glass_theme.dart';

/// A small chip showing [dueDate], styled as overdue when it's before today —
/// unless the task is [completed], when a past date is just history.
class TaskDueDateChip extends StatelessWidget {
  const TaskDueDateChip({
    required this.dueDate,
    this.completed = false,
    super.key,
  });

  final DateTime dueDate;
  final bool completed;

  bool get _isOverdue {
    if (completed) return false;
    final today = DateTime.now();
    final day = DateTime(today.year, today.month, today.day);
    return dueDate.isBefore(day);
  }

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final (fill, text) = switch ((completed, _isOverdue)) {
      (true, _) => (glass.cardColor, glass.textMuted),
      (_, true) => (
        glass.moneySpending.withValues(alpha: 0.18),
        glass.moneySpending,
      ),
      _ => (glass.taskAccent.withValues(alpha: 0.14), glass.taskAccent),
    };
    return Chip(
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      side: BorderSide.none,
      backgroundColor: fill,
      label: Text(
        DateFormat.MMMd().format(dueDate),
        style: TextStyle(color: text),
      ),
    );
  }
}
