import 'package:flutter/material.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/group_label.dart';
import '../../../shared/widgets/tinted_pill.dart';
import 'add_task_sheet.dart';

/// Stands in for the open groups once every task is done, so the Todo
/// section keeps its header and a way to add the next one (the Completed
/// card alone read as part of Routines).
class AllTasksDone extends StatelessWidget {
  const AllTasksDone({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GroupLabel(l10n.taskTabTitle),
          const SizedBox(height: Spacing.sm),
          GlassCard(
            child: Row(
              children: [
                Icon(Icons.task_alt_rounded, color: glass.taskAccent),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(
                    l10n.taskAllDone,
                    style: TextStyle(color: glass.textSecondary, fontSize: 14),
                  ),
                ),
                TintedPill(
                  label: l10n.taskIntroAction,
                  color: glass.taskAccent,
                  icon: Icons.add_rounded,
                  onTap: () => showGlassBottomSheet(
                    context: context,
                    builder: (_) => const AddTaskSheet(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
