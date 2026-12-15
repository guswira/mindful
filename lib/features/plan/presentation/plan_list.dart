import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/split_tab_layout.dart';
import '../../../shared/widgets/tab_title.dart';
import '../../habits/presentation/habit_tab.dart';
import '../../habits/presentation/habit_tab_list.dart';
import '../../tasks/presentation/task_groups.dart';
import '../../tasks/presentation/task_tab_list.dart';

/// Today's routines, then the grouped task list — the scrolling body of
/// [PlanTab], on its own or beside the task detail pane.
///
/// Each half watches only its own provider, so logging a routine doesn't
/// rebuild the task cards and vice versa.
class PlanList extends StatelessWidget {
  const PlanList({required this.padding, this.showTitle = true, super.key});

  final EdgeInsets padding;

  /// False on a two-pane screen, where the title spans both columns.
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: padding,
          sliver: SliverMainAxisGroup(
            slivers: [
              if (showTitle)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      bottom: SplitTabLayout.headerGap,
                    ),
                    child: TabTitle(context.l10n.planTabTitle),
                  ),
                ),
              const _RoutineSlivers(),
              const SliverToBoxAdapter(child: SizedBox(height: Spacing.lg)),
              const _TaskSlivers(),
            ],
          ),
        ),
      ],
    );
  }
}

/// The routines half — rebuilt only by [habitTabControllerProvider].
class _RoutineSlivers extends ConsumerWidget {
  const _RoutineSlivers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _AsyncSliver(
      value: ref.watch(habitTabControllerProvider),
      errorText: context.l10n.habitLoadListError,
      builder: (items) =>
          SliverToBoxAdapter(child: RoutineSection(items: items)),
    );
  }
}

/// The tasks half — rebuilt only by [taskGroupsProvider].
class _TaskSlivers extends ConsumerWidget {
  const _TaskSlivers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _AsyncSliver(
      value: ref.watch(taskGroupsProvider),
      errorText: context.l10n.taskLoadListError,
      builder: (groups) => TaskSlivers(groups: groups),
    );
  }
}

/// [builder]'s sliver once [value] has loaded; a spinner or [errorText]
/// otherwise, so one half failing doesn't hide the other.
class _AsyncSliver<T> extends StatelessWidget {
  const _AsyncSliver({
    required this.value,
    required this.errorText,
    required this.builder,
  });

  final AsyncValue<T> value;
  final String Function(String error) errorText;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) => builder(value),
      AsyncError(:final error) => SliverToBoxAdapter(
        child: Text(
          errorText('$error'),
          style: TextStyle(
            color: Theme.of(context).extension<GlassTheme>()!.textSecondary,
          ),
        ),
      ),
      _ => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(Spacing.lg),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    };
  }
}
