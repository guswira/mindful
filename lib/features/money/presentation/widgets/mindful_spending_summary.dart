import 'package:flutter/material.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../mindful/presentation/mindful_labels.dart';
import '../../domain/spending_mood.dart';
import '../spending_mood_picker.dart';
import 'money_recap_parts.dart';

/// "Mindful spending" in a month's recap: what tagged spending added up to
/// as need / want / impulse, and the weather impulse buys came with most.
class MindfulSpendingSummary extends StatelessWidget {
  const MindfulSpendingSummary({required this.mindful, super.key});

  final MindfulSpending mindful;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final impulseWeather = mindful.impulseWeather;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.moneyMindfulTitle,
          style: TextStyle(
            color: glass.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: Spacing.xs),
        for (final need in SpendingNeed.values)
          if (mindful.byNeed[need] case final amount?)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: SummaryRow(
                label: spendingNeedLabel(l10n, need),
                value: amount,
                color: need == SpendingNeed.impulse
                    ? glass.moneySpending
                    : glass.textSecondary,
              ),
            ),
        if (impulseWeather != null) ...[
          const SizedBox(height: Spacing.sm),
          Row(
            children: [
              Icon(
                weatherIcon(impulseWeather),
                size: 16,
                color: weatherColor(impulseWeather, glass),
              ),
              const SizedBox(width: Spacing.xs),
              Expanded(
                child: Text(
                  l10n.moneyMindfulImpulseWeather(
                    weatherLabel(l10n, impulseWeather),
                  ),
                  style: TextStyle(color: glass.textMuted, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
