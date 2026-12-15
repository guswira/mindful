import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/group_label.dart';
import '../../../shared/widgets/detail_selection.dart';
import '../../../shared/widgets/intro_card.dart';
import '../../habits/presentation/add_habit_sheet.dart';
import '../domain/task.dart';
import 'add_task_sheet.dart';
import 'all_tasks_done.dart';
import 'open_task_detail.dart';
import 'task_complete_checkbox.dart';
import 'task_due_date_chip.dart';
import 'task_groups.dart';
import 'task_tab.dart';

/// The Tasks & Routines tab's task sections as slivers: [groups] in glass
/// cards — Today, Upcoming, No date, and a collapsed Completed card. Each
/// group (label + card) is built lazily as it scrolls into view; a group's
/// rows share one card, so they're built with it. See SPEC.md Tasks &
/// Routines.
class TaskSlivers extends StatelessWidget {
  const TaskSlivers({required this.groups, super.key});

  final TaskGroups groups;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return const SliverToBoxAdapter(child: _EmptyTasks());
    }
    return SliverMainAxisGroup(
      slivers: [
        if (groups.open.isEmpty)
          const SliverToBoxAdapter(child: AllTasksDone()),
        SliverList.builder(
          itemCount: groups.open.length,
          itemBuilder: (context, index) =>
              _TaskGroupBlock(entry: groups.open[index]),
        ),
        // Its own sliver, outside the lazy list, so its expanded state
        // survives scrolling it out of view.
        if (groups.completed.isNotEmpty)
          SliverToBoxAdapter(child: _CompletedSection(tasks: groups.completed)),
      ],
    );
  }
}

/// One open group: its label, then its tasks in one glass card.
class _TaskGroupBlock extends StatelessWidget {
  const _TaskGroupBlock({required this.entry});

  final TaskGroupEntry entry;

  static String _label(AppLocalizations l10n, TaskGroup group) =>
      switch (group) {
        TaskGroup.today => l10n.commonToday,
        TaskGroup.upcoming => l10n.taskGroupUpcoming,
        TaskGroup.noDate => l10n.taskGroupNoDate,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GroupLabel(_label(context.l10n, entry.group)),
          const SizedBox(height: Spacing.sm),
          _TaskGroupCard(tasks: entry.tasks),
        ],
      ),
    );
  }
}

/// Shown instead of the task groups until the first task exists.
class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks();

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GroupLabel(l10n.taskTabTitle),
        const SizedBox(height: Spacing.sm),
        IntroCard(
          icon: Icons.checklist_rounded,
          color: glass.taskAccent,
          title: l10n.taskIntroTitle,
          body: l10n.taskIntroBody,
          actionLabel: l10n.taskIntroAction,
          onAction: () => showGlassBottomSheet(
            context: context,
            builder: (_) => const AddTaskSheet(),
          ),
        ),
      ],
    );
  }
}

class _TaskGroupCard extends StatelessWidget {
  const _TaskGroupCard({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < tasks.length; i++) ...[
            if (i > 0) const _RowDivider(),
            _TaskRow(task: tasks[i]),
          ],
        ],
      ),
    );
  }
}

class _CompletedSection extends StatefulWidget {
  const _CompletedSection({required this.tasks});

  final List<Task> tasks;

  @override
  State<_CompletedSection> createState() => _CompletedSectionState();
}

class _CompletedSectionState extends State<_CompletedSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.taskCompletedSection(widget.tasks.length),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: glass.textMuted,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.expand_more,
                        color: glass.textMuted,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _expanded
                ? Column(
                    children: [
                      for (var i = 0; i < widget.tasks.length; i++) ...[
                        const _RowDivider(),
                        _TaskRow(task: widget.tasks[i]),
                      ],
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.5,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.white.withValues(alpha: 0.07),
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.task});

  final Task task;

  Future<void> _complete(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(taskTabControllerProvider.notifier).complete(task.id);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.taskSyncFailed(task.name, '$error')),
        ),
      );
    }
  }

  Future<void> _showActions(BuildContext context, WidgetRef ref) async {
    final action = await showModalBottomSheet<_TaskRowAction>(
      context: context,
      useRootNavigator: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(context.l10n.commonEdit),
              onTap: () => Navigator.pop(context, _TaskRowAction.edit),
            ),
            ListTile(
              leading: const Icon(Icons.repeat),
              title: Text(context.l10n.taskConvertToRoutine),
              onTap: () =>
                  Navigator.pop(context, _TaskRowAction.convertToRoutine),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(context.l10n.commonDelete),
              onTap: () => Navigator.pop(context, _TaskRowAction.delete),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) {
      return;
    }

    switch (action) {
      case _TaskRowAction.edit:
        showGlassBottomSheet(
          context: context,
          builder: (_) => AddTaskSheet(task: task),
        );
      case _TaskRowAction.convertToRoutine:
        showGlassBottomSheet(
          context: context,
          builder: (_) => AddHabitSheet(fromTask: task),
        );
      case _TaskRowAction.delete:
        await _delete(context, ref);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(taskTabControllerProvider.notifier).delete(task.id);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.taskSyncFailed(task.name, '$error')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final selected = DetailSelectionScope.isSelected(
      context,
      TaskDetailSelection(task.id),
    );
    return Material(
      // Marks the task shown in the wide-screen detail pane.
      color: selected
          ? glass.taskAccent.withValues(alpha: 0.12)
          : Colors.transparent,
      child: InkWell(
        onTap: () => openTaskDetail(context, task.id),
        onLongPress: () => _showActions(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              TaskCompleteCheckbox(
                value: task.isCompleted,
                activeColor: glass.taskAccent,
                onChanged: task.isCompleted
                    ? null
                    : (_) => _complete(context, ref),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  task.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
              ),
              if (task.dueDate case final dueDate?)
                TaskDueDateChip(dueDate: dueDate, completed: task.isCompleted),
              // Completing a task cancels its reminder.
              if (task.reminderAt != null && !task.isCompleted)
                Padding(
                  padding: const EdgeInsets.only(left: Spacing.xs),
                  child: Icon(
                    Icons.notifications_active_outlined,
                    size: 18,
                    color: glass.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _TaskRowAction { edit, convertToRoutine, delete }
