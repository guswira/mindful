import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../mindful/domain/bell_schedule.dart';
import '../../mindful/presentation/mindful_bell_controller.dart';

/// Settings row for the mindful bell: a switch, and while on, how many
/// bells a day. See SPEC.md Mindful moments.
class MindfulBellSection extends ConsumerWidget {
  const MindfulBellSection({super.key});

  /// Turning it on starts at 3 a day — enough to notice, not to nag.
  static const int defaultCount = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final count = ref.watch(mindfulBellProvider).valueOrNull ?? 0;
    final controller = ref.read(mindfulBellProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_outlined),
          title: Text(l10n.settingsMindfulBellTitle),
          subtitle: Text(
            count == 0
                ? l10n.settingsMindfulBellOff
                : l10n.settingsMindfulBellOn(count),
          ),
          value: count > 0,
          onChanged: (on) => controller.select(on ? defaultCount : 0),
        ),
        if (count > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Wrap(
              spacing: 8,
              children: [
                for (final choice in bellCountChoices)
                  ChoiceChip(
                    label: Text(l10n.settingsMindfulBellCount(choice)),
                    selected: choice == count,
                    onSelected: (_) => controller.select(choice),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
