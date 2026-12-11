import 'package:flutter/material.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../mindful/presentation/widgets/checkin_tag_chip.dart';
import '../../domain/meal_hunger.dart';

/// [hunger]'s label ("Hungry", "Not really").
String mealHungerLabel(AppLocalizations l10n, MealHunger hunger) =>
    switch (hunger) {
      MealHunger.starving => l10n.aiHungerStarving,
      MealHunger.hungry => l10n.aiHungerHungry,
      MealHunger.peckish => l10n.aiHungerPeckish,
      MealHunger.notHungry => l10n.aiHungerNotHungry,
    };

/// "How hungry were you?" — optional chips above Save; tap again to clear.
class HungerPicker extends StatelessWidget {
  const HungerPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final MealHunger? selected;
  final ValueChanged<MealHunger?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aiHungerHeading,
          style: TextStyle(color: glass.textHint, fontSize: 12),
        ),
        const SizedBox(height: Spacing.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final hunger in MealHunger.values)
              CheckinTagChip(
                label: mealHungerLabel(l10n, hunger),
                selected: hunger == selected,
                color: glass.aiAccent,
                onTap: () => onChanged(hunger == selected ? null : hunger),
              ),
          ],
        ),
      ],
    );
  }
}
